{% test product_equals(model, column_name, factor_a, factor_b, tolerance=0) %}

select *
from {{ model }}
where {{ column_name }} is not null
  and {{ factor_a }} is not null
  and {{ factor_b }} is not null
  and abs(({{ factor_a }} * {{ factor_b }}) - {{ column_name }}) > {{ tolerance }}

{% endtest %}