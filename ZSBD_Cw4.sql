--Zad1
select 
    rank() over ( order by e.salary desc) as pozycja_w_rankingu,
    e.first_name,
    e.last_name,
    e.salary
from employees e order by pozycja_w_rankingu;

--Zad2
select 
    rank() over ( order by e.salary desc) as pozycja_w_rankingu,
    e.first_name,
    e.last_name,
    e.salary,
    sum(salary) over () as suma_pensji
from employees e order by pozycja_w_rankingu;

--Zad3
