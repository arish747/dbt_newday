{% macro prefix_id(prefix, id_column, pad_length=3) %}
(
    '{{ prefix }}' || 
    LPAD(
        CAST(
            COALESCE(CAST({{ id_column }} AS INT64), ROW_NUMBER() OVER())
        AS STRING),
        {{ pad_length }},
        '0'
    )
)
{% endmacro %}
