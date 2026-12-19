ACRESCENTE ao fim de docs/decisions.md:

  17. Faixas de atraso: no prazo (0 ou menos dias), 1 a 3, 4 a 7 e 8 ou mais, medidas pelo maior
      atraso entre os pedidos do primeiro dia. Os cortes sao uma escolha minha: separam atrasos
      leves de graves. O intervalo de confianca das taxas e o de Wilson, que se comporta melhor
      que o intervalo normal quando a taxa e pequena (menos de 3%).
