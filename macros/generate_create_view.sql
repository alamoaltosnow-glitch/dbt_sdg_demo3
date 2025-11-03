{% macro generate_create_view(source_db, source_schema, source_table, target_schema, target_view) %}
    {# 1. Query INFORMATION_SCHEMA for column names in Snowflake #}
    {% set query %}
        SELECT column_name
        FROM {{ source_db }}.INFORMATION_SCHEMA.COLUMNS
        WHERE table_schema = UPPER('{{ source_schema }}')
          AND table_name = UPPER('{{ source_table }}')
        ORDER BY ordinal_position
    {% endset %}

    {% set results = run_query(query) %}

    {# 2️. Extract column names into a list #}
    {% if execute %}
        {% set columns = results.columns[0].values() %}
    {% else %}
        {% set columns = [] %}
    {% endif %}

    {# 3️. Build the SELECT statement dynamically #}
    {% set select_statement %}
        SELECT
        {{ columns | join(',\n    ') }}
        FROM {{ source_db }}.{{ source_schema }}.{{ source_table }}
    {% endset %}

    {# 4️. Return a CREATE OR REPLACE VIEW statement #}
    {% set create_view %}
        CREATE OR REPLACE VIEW {{ target_schema }}.{{ target_view }} AS
        {{ select_statement }}
    {% endset %}

    {{ return(create_view) }}
{% endmacro %}
