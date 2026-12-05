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
*/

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
        v_job.job_id || ', ' ||
        v_job.job_title || ', min_salary = ' ||
        v_job.min_salary || ', max_salary = ' ||
        v_job.max_salary
    );
end;
/