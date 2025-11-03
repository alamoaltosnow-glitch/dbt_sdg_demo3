{% macro auto_create_select_snowflake(
    source_db,
    source_schema,
    source_table,
    exclude_columns = ['_LOAD_TIMESTAMP', '_ETL_BATCH_ID', '_INGESTION_TIME', '_LOAD_DATE']
) %}
    {# Consulta columnas en Snowflake excluyendo las técnicas #}
    {% set query %}
        SELECT column_name
        FROM {{ source_db }}.INFORMATION_SCHEMA.COLUMNS
        WHERE table_schema = UPPER('{{ source_schema }}')
          AND table_name = UPPER('{{ source_table }}')
          AND column_name NOT IN (
              {% for col in exclude_columns %}
                  UPPER('{{ col }}'){% if not loop.last %}, {% endif %}
              {% endfor %}
          )
        ORDER BY ordinal_position
    {% endset %}

    {% set results = run_query(query) %}

    {% if execute %}
        {% set columns = results.columns[0].values() %}
    {% else %}
        {% set columns = [] %}
    {% endif %}

    {# Construye el SELECT dinámico #}
    SELECT
    {{ columns | join(',\n    ') }}
    FROM {{ source_db }}.{{ source_schema }}.{{ source_table }}
{% endmacro %}