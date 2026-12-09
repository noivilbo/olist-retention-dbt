{#
  Grava o resultado do modelo em exports/<nome_do_modelo>.csv logo depois de criá-lo.
  Esses arquivos alimentam o dashboard no Tableau (que não conecta ao DuckDB).

  Para desligar: dbt build --vars '{export_csv: false}'
  Para mudar a pasta: dbt build --vars '{export_dir: minha_pasta}'
  A pasta precisa existir (o repositório já traz exports/).
#}
{% macro export_csv() %}
    {% if var('export_csv', true) %}
        copy (select * from {{ this }})
        to '{{ var("export_dir", "exports") }}/{{ this.name }}.csv'
        (header, delimiter ',')
    {% else %}
        select 1
    {% endif %}
{% endmacro %}
