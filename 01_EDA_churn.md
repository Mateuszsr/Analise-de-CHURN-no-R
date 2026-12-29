# Como priorizar clientes para uma campanha de retenção?

## 1. O que conta como cancelamento?

Cada linha representa um cliente. A variável `Attrition_Flag` identifica quem cancelou (`Attrited Customer`, código 1) e quem permaneceu (`Existing Customer`, código 0). A divisão aleatória estratificada reserva cerca de 20% de cada classe para teste. Ordenar os registros por identificador antes do sorteio torna a divisão independente da ordem do CSV.

## 2. Por que comparar com uma regra simples?

| Mediana no treino | Permaneceram | Cancelaram |
| --- | ---: | ---: |
| Transações em 12 meses | 71 | 43 |
| Meses de inatividade em 12 meses | 2 | 3 |
| Produtos contratados | 4 | 3 |

O grupo que cancelou fez menos transações. Isso sugere uma regra que a equipe poderia aplicar em uma planilha, ordenando os clientes do menor para o maior número de transações. A diferença entre medianas não garante que os clientes com os menores valores sejam os que cancelaram.

## 3. O que o modelo acrescenta?

A regressão logística combina a quantidade e o valor das transações, as razões entre o quarto e o primeiro trimestre para essas duas medidas, o número de produtos, os meses inativos, os contatos e o saldo rotativo. A transformação `log1p(x)` reduz a influência da escala de valores monetários altos e aceita zero.

A fila é ordenada da maior para a menor probabilidade estimada. A capacidade define quantos nomes entram na lista. Empates são resolvidos pelo identificador em ordem crescente. Essa escolha pode mudar o resultado da regra simples quando muitos clientes têm a mesma contagem.

## 4. O que aconteceu com os 202 primeiros?

| Resultado no teste | Menos transações | Regressão logística |
| --- | ---: | ---: |
| Cancelaram e entraram na lista | 57 | 169 |
| Permaneceram e entraram na lista | 145 | 33 |
| Cancelaram e ficaram de fora | 269 | 157 |
| Permaneceram e ficaram de fora | 1.555 | 1.667 |

- **Precisão** responde quantos dos selecionados cancelaram. Para o modelo, 169 de 202, ou 83,7%.
- **Cobertura (recall)** responde quantos dos cancelamentos entraram na lista. Foram 169 de 326, ou 51,8%.
- **Lift** compara a concentração de cancelamentos na lista com a taxa geral de 326 em 2.026. A lista do modelo concentrou 5,2 vezes a taxa geral.
- **AUC** resume a ordenação da carteira inteira. Em um par formado por um cliente de cada classe, o modelo atribuiu risco maior ao que cancelou em cerca de 94% das comparações, contando empates pela metade.

## 5. Como testar a decisão na prática?

Primeiro, fixar uma data de corte, calcular os indicadores com o histórico disponível nessa data e observar os cancelamentos no período seguinte. Depois, sortear clientes de alto risco entre oferta e controle. A diferença de cancelamento entre esses grupos ajudaria a estimar o efeito da campanha. A base atual não permite medir esse efeito.

[Dados, referência em Python e instruções de execução](README.md)
