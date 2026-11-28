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

--dodanie tabel sales oraz products
create table products as select * from hr.products;
create table sales as select * from hr.sales;
alter table products add constraint pk_products primary key (product_id);
alter table sales add constraint pk_sales primary key (sale_id);
alter table sales add constraint fk_sales_products foreign key (product_id) references products (product_id);
alter table sales add constraint fk_sales_employees foreign key (employee_id) references employees (employee_id);


--Zad3
select
    e.last_name as nazwisko,
    p.product_name as nazwa_produktu,
    s.quantity * s.price as wartosc_sprzedazy,
    sum(s.quantity * s.price) over (partition by s.employee_id order by s.sale_date, s.sale_id rows unbounded preceding ) as skumulowana_wartosc_pracownika,
    rank() over (order by s.quantity * s.price desc) as ranking_wartosci
from sales s
join employees e on e.employee_id = s.employee_id
join products p on p.product_id = s.product_id
order by e.last_name, s.sale_date, s.sale_id;

--Zad4
select
    e.last_name,
    p.product_name,
    s.price,
    count(*) over (partition by product_id, sale_date) as liczba_transakcji_dnia,
    sum(quantity * price) over (partition by product_id, sale_date) as suma_dnia,
    lag(price) over (partition by product_id order by sale_date, sale_id) as poprzednia_cena,
    lead(price) over (partition by product_id order by sale_date, sale_id) as kolejna_cena
from sales s
join employees e using (employee_id)
join products p using (product_id)
order by product_id, sale_date, sale_id;

--Zad5
select
    p.product_name,
    s.price,
    sum(s.quantity * s.price) over (
        partition by trunc(sale_date, 'mm')
    ) as suma_miesiaca,
    sum(s.quantity * s.price) over (
        partition by product_id, trunc(s.sale_date, 'mm')
        order by s.sale_date, s.sale_id
    ) as suma_rosnaca_produktu
from sales s
join products p using (product_id)
order by trunc(sale_date, 'mm'), product_id, sale_date, sale_id;

--Zad6
select
    t.product_name,
    t.product_category,
    t.sale_date as data_2022,
    t.price as cena_2022,
    t.cena_2023,
    t.cena_2023 - t.price as roznica
from (
    select
        p.product_name,
        p.product_category,
        s.sale_date,
        s.price,
        lead(s.price) over (partition by s.product_id, to_char(s.sale_date, 'mm-dd') order by s.sale_date) as cena_2023
    from sales s
    join products p on p.product_id = s.product_id
    where extract(year from s.sale_date) in (2022, 2023)
) t
where extract(year from t.sale_date) = 2022
  and t.cena_2023 is not null
order by t.product_name, t.sale_date;

--Zad7
select
    p.product_category,
    p.product_name,
    s.price,
    min(s.price) over (partition by p.product_category) as min_cena_kategorii,
    max(s.price) over (partition by p.product_category) as max_cena_kategorii,
    max(s.price) over (partition by p.product_category)
      - min(s.price) over (partition by p.product_category) as roznica
from sales s
join products p on p.product_id = s.product_id
order by p.product_category, p.product_name, s.sale_date;

--Zad8
select
    p.product_name,
    s.sale_date,
    s.price,
    avg(s.price) over (
        partition by s.product_id
        order by s.sale_date, s.sale_id
        rows between 1 preceding and 1 following
    ) as srednia_kroczaca
from sales s
join products p on p.product_id = s.product_id
order by s.product_id, s.sale_date, s.sale_id;

--Zad9
select
    p.product_name,
    p.product_category,
    s.price,
    rank() over (
        partition by p.product_category
        order by s.price desc
    ) as ranking,
    row_number() over (
        partition by p.product_category
        order by s.price desc, s.sale_id
    ) as numer_wiersza,
    dense_rank() over (
        partition by p.product_category
        order by s.price desc
    ) as ranking_gesty
from sales s
join products p on p.product_id = s.product_id
order by p.product_category, s.price desc, s.sale_id;

--Zad10
select
    e.last_name as nazwisko,
    p.product_name as nazwa_produktu,
    s.sale_date,
    s.quantity * s.price as wartosc_sprzedazy,
    sum(s.quantity * s.price) over (
        partition by s.employee_id
        order by s.sale_date, s.sale_id
    ) as suma_rosnaca_pracownika,
    rank() over (
        order by s.quantity * s.price desc
    ) as ranking_globalny
from sales s
join employees e on e.employee_id = s.employee_id
join products p on p.product_id = s.product_id
order by s.sale_date, s.sale_id;

--Zad11
select
    e.first_name,
    e.last_name,
    j.job_title
from employees e
join jobs j on j.job_id = e.job_id
where e.employee_id in (
    select s.employee_id
    from sales s
)
order by e.last_name, e.first_name;