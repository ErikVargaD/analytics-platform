{% macro get_date_range_from_facts() %}   
    {% set query %}
        SELECT 
            DATEADD(year, -1, MIN(order_date)) AS min_date,  -- 1 year before first order
            DATEADD(year, 1, MAX(order_date)) AS max_date    -- 1 years after last order
        FROM {{ ref('fct_order_items') }}
    {% endset %}
    
    {% set results = run_query(query) %}
    
    {% if execute %}
        {% set min_date = results.columns[0].values()[0] %}
        {% set max_date = results.columns[1].values()[0] %}
        {{ return({'min_date': min_date, 'max_date': max_date}) }}
    {% else %}
        {#- Fallback for compilation -#}
        {{ return({'min_date': '2020-01-01', 'max_date': '2025-12-31'}) }}
    {% endif %}
{% endmacro %}