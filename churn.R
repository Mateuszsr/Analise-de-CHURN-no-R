# Execute na raiz do projeto com Rscript churn.R
d <- read.csv("BankChurners.csv", stringsAsFactors = FALSE)
stopifnot(nrow(d) > 0, !anyNA(d$CLIENTNUM), !anyDuplicated(d$CLIENTNUM),
          all(d$Attrition_Flag %in% c("Existing Customer", "Attrited Customer")))
d$churn <- as.integer(d$Attrition_Flag == "Attrited Customer")

# Lista explícita para excluir o identificador e as saídas do Naive Bayes.
formula_churn <- churn ~ Total_Trans_Ct + Total_Ct_Chng_Q4_Q1 +
  Total_Relationship_Count + Months_Inactive_12_mon + Contacts_Count_12_mon +
  log1p(Total_Revolving_Bal) + log1p(Total_Trans_Amt) + Total_Amt_Chng_Q4_Q1
stopifnot(all(is.finite(model.matrix(formula_churn, d))), 
          all(complete.cases(d[all.vars(formula_churn)])), length(unique(d$churn)) == 2)

# Ordenação estável e divisão estratificada por classe.
d <- d[order(d$CLIENTNUM), ]
set.seed(42)
indices <- unlist(lapply(split(seq_len(nrow(d)), d$churn),
                         function(i) sample(i, floor(0.8 * length(i)))))
treino <- d[indices, ]
teste <- d[-indices, ]
stopifnot(!any(treino$CLIENTNUM %in% teste$CLIENTNUM))

# Exploração restrita ao treino.
perfil <- aggregate(cbind(Total_Trans_Ct, Months_Inactive_12_mon,
                          Total_Relationship_Count) ~ churn, treino, median)
print(perfil)
modelo <- glm(formula_churn, data = treino, family = binomial())
stopifnot(modelo$converged)
risco <- predict(modelo, newdata = teste, type = "response")
stopifnot(all(is.finite(risco)))
n <- nrow(teste)
eventos <- sum(teste$churn)
cat("Treino, teste, cancelamentos no teste:", nrow(treino), n, eventos, "\n")
# AUC por postos médios, incluindo empates.
auc <- function(score) {
  postos <- rank(score)[teste$churn == 1]
  (sum(postos) - eventos * (eventos + 1) / 2) / (eventos * (n - eventos))
}
avaliar <- function(score, metodo, fracao) {
  k <- floor(n * fracao)
  # Desempate determinístico, sem consultar o desfecho.
  fila <- order(-score, teste$CLIENTNUM)[seq_len(k)]
  acertos <- sum(teste$churn[fila])
  data.frame(metodo, k, acertos, precisao = acertos / k,
             cobertura = acertos / eventos, lift = (acertos / k) / (eventos / n),
             auc = auc(score))
}
resultados <- do.call(rbind, lapply(c(.05, .10, .20), function(p)
  rbind(avaliar(-teste$Total_Trans_Ct, "Menos transacoes", p),
        avaliar(risco, "Logistica", p))))
print(resultados, digits = 5)
