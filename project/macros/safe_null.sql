{% macro safe_null(column_name) %}
    case 
        when {{ column_name }} is null 
          or trim({{ column_name }}::text) in ('', 'N/A', 'NULL', 'NA', 'null', 'n/a') 
        then null
        else {{ column_name }}
    end
{% endmacro %}