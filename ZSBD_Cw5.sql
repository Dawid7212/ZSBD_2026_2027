/*
--Zad1
set serveroutput on;

declare
    numer_max departments.department_id%type;
    nazwa departments.department_name%type := 'EDUCATION';
begin
    select max(department_id)
    into numer_max
    from departments;

    dbms_output.put_line('numer_max = ' || numer_max);

    insert into departments (department_id, department_name)
    values (numer_max + 10, nazwa);

    commit;
end;
/
select * from departments;

--Zad2
set serveroutput on;

declare
    numer_max departments.department_id%type;
    nazwa departments.department_name%type := 'EDUCATION';
begin
    select max(department_id)
    into numer_max
    from departments;

    dbms_output.put_line('numer_max = ' || numer_max);

    insert into departments (department_id, department_name)
    values (numer_max + 10, nazwa);

    update departments
    set location_id = 3000
    where department_id = numer_max + 10;

    commit;
end;
/
select * from departments;

--Zad3
create table nowa (liczba varchar2(10));
begin
    for i in 1..10 loop
        if i not in (4, 6) then
            insert into nowa (liczba)
            values (to_char(i));
        end if;
    end loop;

    commit;
end;
/
select * from nowa;  


--Zad4
set serveroutput on;

declare
    kraj countries%rowtype;
begin
    select *
    into kraj
    from countries
    where country_id = 'CA';

    dbms_output.put_line(kraj.country_name || ', region_id = ' || kraj.region_id);
end;
/
select * from countries where country_id = 'CA';

--Zad5
set serveroutput on;

declare
    cursor c is
        select * from jobs where job_title like '%Manager%';
    v_job jobs%rowtype;
    licznik number := 0;
begin
    open c;
    loop
        fetch c into v_job;
        exit when c%notfound;

        update jobs
        set min_salary = v_job.min_salary * 1.05
        where job_id = v_job.job_id;

        licznik := licznik + 1;
    end loop;
    close c;

    dbms_output.put_line('Zaktualizowano rekordow: ' || licznik);
end;
/
select job_title, min_salary from jobs where job_title like '%Manager%';
rollback;


--Zad6
set serveroutput on;

declare
    v_job jobs%rowtype;
begin
    select *
    into v_job
    from jobs
    order by max_salary desc
    fetch first 1 row only;

    dbms_output.put_line(
        v_job.job_title || '
        max_salary = ' ||
        v_job.max_salary
    );
end;
/
select * from jobs order by MAX_SALARY desc;

--Zad7
set serveroutput on;

declare
    cursor c (p_region number) is
        select k.country_name,
               (select count(*)
                from employees e
                join departments d on d.department_id = e.department_id
                join locations l on l.location_id = d.location_id
                where l.country_id = k.country_id) as liczba
        from countries k
        where k.region_id = p_region;
begin
    for r in c(1) loop
        dbms_output.put_line(r.country_name || ': ' || r.liczba);
    end loop;
end;
/


--Zad8
set serveroutput on;

declare
    cursor c is
        select salary, last_name
        from employees
        where department_id = 50;
begin
    for r in c loop
        if r.salary > 3100 then
            dbms_output.put_line(r.last_name || ' nie dawać podwyżki');
        else
            dbms_output.put_line(r.last_name || ' dać podwyżkę');
        end if;
    end loop;
end;
/

--Zad9
set serveroutput on;

declare
    cursor c (p_min number, p_max number, p_imie varchar2) is
        select salary, first_name, last_name
        from employees
        where salary between p_min and p_max
          and lower(first_name) like '%' || lower(p_imie) || '%';
begin
    dbms_output.put_line('Zarobki 1000-5000, imię zawiera "a":');
    for r in c(1000, 5000, 'a') loop
        dbms_output.put_line(r.first_name || ' ' || r.last_name || ' - ' || r.salary);
    end loop;

    dbms_output.put_line('Zarobki 5000-20000, imię zawiera "u":');
    for r in c(5000, 20000, 'u') loop
        dbms_output.put_line(r.first_name || ' ' || r.last_name || ' - ' || r.salary);
    end loop;
end;
/
*/

create table statystyki_menedzerow (manager_id number, liczba_podwladnych number,roznica_pensji number);
begin
    for r in (
        select manager_id,
               count(*) as liczba,
               max(salary) - min(salary) as roznica
        from employees
        where manager_id is not null
        group by manager_id
    ) loop
        insert into statystyki_menedzerow (manager_id, liczba_podwladnych, roznica_pensji)
        values (r.manager_id, r.liczba, r.roznica);
    end loop;

    commit;
end;
/
select * from statystyki_menedzerow order by manager_id;