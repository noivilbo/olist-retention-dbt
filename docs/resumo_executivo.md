# Resumo executivo: entrega atrasada e recompra no Olist

## Pergunta
Quando a entrega atrasa, o cliente volta a comprar?

## Dados e método
Primeiro pedido entregue de cerca de 93 mil clientes do marketplace brasileiro Olist (2017-2018); a comparação de recompra usa os 56.192 com 180 dias completos de observação. Cliente = `customer_unique_id`. Recompra = nova compra em dia diferente, em até 180 dias. As diferenças têm intervalo de confiança (IC) de 95%.

## Achados
1. **A nota despenca com o atraso.** 62,4% dos pedidos atrasados recebem nota 1 ou 2, contra 9,3% dos pontuais (+53,2 p.p., IC 95% [52,0; 54,4]). A nota média é 2,3 contra 4,3.
2. **A recompra cai pouco, e a evidência é marginal.** 1,57% dos clientes com 1º pedido atrasado recompram em 180 dias, contra 2,01% dos pontuais (−0,44 p.p., IC 95% [−0,83; −0,01]). O IC mal exclui o zero, o teste z dá p = 0,053 e só 62 clientes do grupo atrasado recompraram. Com janelas de 90 e 120 dias a diferença tem o mesmo sinal (−0,31 e −0,39 p.p.).
3. **A queda não aumenta de forma clara com o tamanho do atraso.** Nas curvas de Kaplan-Meier, os grupos com atraso de 1 a 3, 4 a 7 e 8 ou mais dias ficam abaixo do grupo no prazo (cerca de 1,5% a 1,6% contra 1,9% em 180 dias), mas as faixas de erro se sobrepõem e não há gradiente nítido entre as faixas.
4. **O resultado quase não muda com controles.** Razão de chances de recompra (atrasado contra no prazo): 0,78 (IC 95% 0,60 a 1,00) no modelo bruto e 0,77 (0,59 a 1,00) depois de controlar valor, frete, estado e categoria. O limite superior encosta em 1.

## Recomendação
Reduzir atrasos melhora a satisfação do cliente (efeito grande e claro), mas não deve ser justificado só pela recompra: o efeito sobre a volta do cliente é pequeno e incerto. A baixa recompra geral (cerca de 2%) pede investigação de outras causas, como produto, frete e aquisição.

## Impacto estimado
Receita de recompra em jogo em 180 dias: de R$ 63 (melhor caso) a R$ 5.250 (pior caso), com estimativa central de R$ 2.783 (3.958 clientes com 1º pedido atrasado × queda de recompra × ticket médio de R$ 159,81). O valor é pequeno em relação ao tamanho da base, e o limite do intervalo está perto de zero.

## Limitações
- Dados observacionais: atrasos podem diferir por região, produto e vendedor, então os resultados mostram associação, não causa.
- Recompra baixa em geral (cerca de 2%), então a diferença entre grupos tem incerteza alta.
- Dados de 2016 a 2018; um cliente pode ter comprado em outra plataforma.
- Sem informação de canal de marketing nem de preço dos concorrentes.

## Próximos passos
- Comparar a recompra por categoria de produto e por estado, para achar onde o atraso pesa mais.
- Investigar o que explica a baixa recompra geral (frete, produto, aquisição).
- Publicar o dashboard em Tableau para explorar os cortes.

Dashboard: em desenvolvimento. Código: https://github.com/noivilbo/olist-retention-dbt
