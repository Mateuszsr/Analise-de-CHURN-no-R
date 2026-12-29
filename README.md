# Churn de cartão de crédito em R

**Se a equipe puder contatar 10% da carteira, por quem começar?**

Em um teste com 2.026 clientes, a regressão logística colocou **169 dos 326 clientes que cancelaram** nas primeiras 202 posições. Ordenar a carteira apenas pelo menor número de transações colocou 57 nessa mesma faixa. Para a mesma quantidade de contatos, o modelo identificou 112 cancelamentos históricos a mais.

[Análise detalhada](01_EDA_churn.md) · [Código em R](churn.R) · [Relatório reproduzível](01_EDA_churn.Rmd)

## O efeito de ampliar a lista

| Capacidade simulada | Clientes na lista | Cancelamentos na lista | Precisão | Cobertura dos cancelamentos |
| --- | ---: | ---: | ---: | ---: |
| 5% | 101 | 92 | 91,1% | 28,2% |
| 10% | 202 | 169 | 83,7% | 51,8% |
| 20% | 405 | 259 | 64,0% | 79,4% |

Ao passar de 202 para 405 contatos, a equipe alcançaria mais 90 clientes com registro de cancelamento. Para decidir se esses 203 contatos adicionais compensam, seria preciso conhecer o custo da abordagem e medir o efeito da oferta de retenção.

## Como a análise foi feita

- Separei 8.101 clientes para treino e 2.026 para teste, preservando a proporção de cancelamentos em cada grupo.
- Usei oito indicadores de comportamento e relacionamento. Excluí o identificador como preditor e as duas colunas com saídas de outro classificador, que poderiam revelar o alvo.
- Comparei duas ordenações da carteira no mesmo teste. A área sob a curva ROC foi 0,940 para a regressão logística e 0,806 para a regra de menor volume de transações.

A base não informa quando o cancelamento ocorreu em relação à medição de cada indicador. O teste avalia a classificação de registros históricos. Antes de usar o modelo em uma campanha, seria preciso validar os indicadores em uma data anterior ao cancelamento e testar a oferta com um grupo de controle.

## Reprodução

Baixe [Credit Card Customers, de Sakshi Goyal](https://www.kaggle.com/datasets/sakshigoyal7/credit-card-customers), extraia `BankChurners.csv` e coloque o arquivo na raiz do projeto. Execute no terminal dessa pasta com R 4.x.

```sh
Rscript churn.R
```

O script usa apenas pacotes padrão do R. Para gerar o relatório no RStudio, instale `rmarkdown` e use **Knit** em `01_EDA_churn.Rmd`.

## Referências

O [projeto em Python de allmeidaapedro](https://github.com/allmeidaapedro/Churn-Prediction-Credit-Card) serviu de referência para o problema e forneceu a [cópia do CSV usada no teste](https://github.com/allmeidaapedro/Churn-Prediction-Credit-Card/blob/main/input/BankChurners.csv). Esta implementação em R usa regressão logística e compara listas de contato com capacidade limitada. Os resultados foram calculados nesta versão.
