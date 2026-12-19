# Decisões do projeto

## Dados e chaves
1. **Cliente = customer_unique_id.** O customer_id muda a cada pedido:
   99.441 customer_id contra 96.096 clientes reais.
2. **Agregar itens e pagamentos antes de juntar.** Juntar as duas
   tabelas direto infla a soma de preços em ~4,5% (14,21 mi contra
   13,59 mi).
3. **Tabelas usadas:** orders, customers, order_items, order_payments
   e order_reviews. Fora: geolocation (mais de 1 milhão de linhas, com
   várias por CEP, sem uso na pergunta). Products, sellers e a tradução das categorias entram só
   como controles da análise (decisão 17).

## Pedidos válidos
4. **Pedido entregue:** order_status = delivered. São 96.478 dos
   99.441 pedidos (97%). Excluídos: shipped (1.107), canceled (625),
   unavailable (609), invoiced (314), processing (301), created (5) e
   approved (2).
5. **Atraso só com data de entrega.** 8 pedidos delivered não têm
   order_delivered_customer_date e foram excluídos.
6. **Avaliações:** 547 pedidos têm mais de uma avaliação; usar a mais
   recente. 768 pedidos (0,8%) do dataset não têm avaliação; dentro da
   base analisada (96.203 pedidos) são 643 (0,7%) e ficam fora da H1.

## Janela de observação
7. **2016 fica de fora:** 329 pedidos no ano, sem nenhum em novembro.
8. **Fim da janela:** 2018-08-31 (último pedido antes de setembro,
   às 16h13; setembro tem 16 pedidos e outubro, 4, contra mais de
   6.000 por mês até agosto).
9. **Data-limite do primeiro pedido:** 2018-03-04 (fim da janela
   menos 180 dias). Quem comprou depois não teve 180 dias de
   observação.

## Recompra e atraso
10. **Mesmo dia = mesma compra.** 30,9% dos segundos pedidos ocorrem
    no mesmo dia do primeiro (provável pedido dividido). Recompra
    exige pedido em data posterior à do primeiro. Isso reduz os
    clientes com mais de um pedido de 2.997 (3,12%) para 2.149
    (2,24%).
11. **Janela de 180 dias:** 83% dos segundos pedidos ocorrem em até
    180 dias (mediana de 27 dias, terceiro quartil de 123). Teste de
    sensibilidade (`scripts/sensitivity.py`): com 90, 120 e 180 dias
    a diferença de recompra entre atrasados e pontuais é de −0,31,
    −0,39 e −0,44 p.p., sempre com IC 95% abaixo de zero. O sinal se
    mantém nas três janelas, mas a evidência é marginal: com 180 dias
    o limite do intervalo é −0,01 p.p. e o teste z dá p = 0,053. A
    janela menor tem mais clientes, porque exige menos tempo de
    observação (a data-limite do primeiro pedido, decisão 9, muda
    com a janela).
12. **Atraso no primeiro dia de compra:** se o primeiro dia tem mais
    de um pedido, o cliente é "atrasado" se qualquer um deles atrasou.
13. **Atraso por data, não por hora.** A data estimada vem sempre às
    00:00 (100%), enquanto as entregas têm horas variadas. Atraso =
    data da entrega maior que a data estimada. 6,8% dos pedidos da
    base chegam atrasados.
14. **Primeiro pedido = primeiro pedido entregue.** Cliente cujo
    primeiro pedido foi cancelado conta a partir do primeiro entregue.
15. **Limitação de 2016.** Clientes com pedido em 2016 (excluído) podem
    aparecer como novos em 2017. Afeta poucos casos (~270 pedidos
    entregues de 2016).
16. **Faixas de atraso:** no prazo (0 ou menos dias), 1 a 3, 4 a 7 e
    8 ou mais dias, medidas pelo maior atraso entre os pedidos do
    primeiro dia. Os cortes são uma escolha do projeto: separam
    atrasos leves de graves. O intervalo de confiança das taxas por
    faixa é o de Wilson, que se comporta melhor que o intervalo normal
    quando a taxa é pequena (menos de 3%).
17. **Controles da regressão logística:** valor e frete do primeiro
    pedido (em log, por causa da cauda longa), estado do cliente e
    categoria do produto de maior preço do pedido. Estados e
    categorias menos comuns entram juntos como "outros" (padrão: 4
    estados e 5 categorias), para o modelo convergir com poucos casos
    de recompra.
