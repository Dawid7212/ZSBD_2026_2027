--Zad1
/*
create or replace procedure dodaj_job (
    p_id jobs.job_id%type,
    p_title jobs.job_title%type
) is
begin
    insert into jobs (job_id, job_title)
    values (p_id, p_title);

    dbms_output.put_line('Dodano stanowisko ' || p_id);
exception
    when dup_val_on_index then
        dbms_output.put_line('Stanowisko ' || p_id || ' już istnieje');
    when others then
        dbms_output.put_line('Błąd: ' || sqlcode || ' ' || sqlerrm);
end;
/

set serveroutput on;

begin
    dodaj_job('TEST_JOB', 'Testowe stanowisko');
    dodaj_job('TEST_JOB', 'Testowe stanowisko');
    dodaj_job('ZA_DLUGIE_ID_STANOWISKA', 'Test');
end;
/

--Zad2
set serveroutput on;

declare
    wyjatek exception;
begin
    raise wyjatek;
exception
    when others then
        dbms_output.put_line(sqlcode || ' ' || sqlerrm);
end;
/

create or replace procedure zmien_job_title (
    p_id jobs.job_id%type,
    p_title jobs.job_title%type
) is
    brak_jobs exception;
begin
    update jobs
    set job_title = p_title
    where job_id = p_id;

    if sql%rowcount = 0 then
        raise brak_jobs;
    end if;

    dbms_output.put_line('Zmieniono stanowisko ' || p_id);
exception
    when brak_jobs then
        dbms_output.put_line('No Jobs updated: brak stanowiska ' || p_id);
    when others then
        dbms_output.put_line('Błąd: ' || sqlcode || ' ' || sqlerrm);
end;
/

set serveroutput on;

begin
    zmien_job_title('TEST_JOB', 'Nowa nazwa');
    zmien_job_title('NIE_MA', 'Nowa nazwa');
end;
/

select * from jobs where job_id = 'TEST_JOB';

set serveroutput on;

begin
    zmien_job_title('TEST_JOB', 'Nowa nazwa');
    zmien_job_title('NIE_MA', 'Nowa nazwa');
end;
/

select * from jobs where job_id = 'TEST_JOB';

--Zad3
create procedure usun_job (
    p_id jobs.job_id%type
) is
    brak_jobs exception;
begin
    delete from jobs
    where job_id = p_id;

    if sql%rowcount = 0 then
        raise brak_jobs;
    end if;

    dbms_output.put_line('Usunięto stanowisko ' || p_id);
exception
    when brak_jobs then
        dbms_output.put_line('No Jobs deleted: brak stanowiska ' || p_id);
end;
/

set serveroutput on;

begin
    usun_job('TEST_JOB');
    usun_job('jakiesStanowisko');
end;
/

--Zad4
create procedure pobierz_pracownika (
    p_id in employees.employee_id%type,
    p_salary out employees.salary%type,
    p_nazwisko out employees.last_name%type
) is
begin
    select salary, last_name
    into p_salary, p_nazwisko
    from employees
    where employee_id = p_id;
end;
/

set serveroutput on;

declare
    v_salary employees.salary%type;
    v_nazwisko employees.last_name%type;
begin
    pobierz_pracownika(100, v_salary, v_nazwisko);
    dbms_output.put_line(v_nazwisko || ' zarabia ' || v_salary);
end;
/


--Zad5
--select max(employee_id) from employees;
--create sequence employees_seq start with 6000;
create procedure dodaj_pracownika (
    p_imie employees.first_name%type,
    p_nazwisko employees.last_name%type,
    p_salary employees.salary%type
) is
    za_wysoka_pensja exception;
begin
    if p_salary > 20000 then
        raise za_wysoka_pensja;
    end if;

    insert into employees (employee_id, first_name, last_name, email, hire_date, job_id, salary)
    values (employees_seq.nextval, p_imie, p_nazwisko, upper(p_nazwisko), sysdate, 'IT_PROG', p_salary);

    dbms_output.put_line('Dodano pracownika ' || p_nazwisko);
exception
    when za_wysoka_pensja then
        dbms_output.put_line('Pensja zaa wysokA!');
    when others then
        dbms_output.put_line('Błąd: ' || sqlerrm);
end;
/

set serveroutput on;

begin
    dodaj_pracownika('Janusz', 'Testowy', 5000);
    dodaj_pracownika('Annaa', 'Bogata', 25000);
end;
/

select * from employees where last_name in ('Testowy', 'Bogata');


--Zad6
create procedure srednia_podwladnych (
    p_manager in employees.manager_id%type,
    p_srednia out number
) is
begin
    select avg(salary)
    into p_srednia
    from employees
    where manager_id = p_manager;
end;
/

set serveroutput on;

declare
    v_srednia number;
begin
    srednia_podwladnych(100, v_srednia);
    dbms_output.put_line('Średnia: ' || round(v_srednia, 2));
end;
/



--Zad7
create procedure podwyzka_dept (
    p_dept employees.department_id%type,
    p_procent number
) is
    brak_dept exception;
    v_ile number;
    v_nowa employees.salary%type;
begin
    select count(*)
    into v_ile
    from departments
    where department_id = p_dept;

    if v_ile = 0 then
        raise brak_dept;
    end if;

    for r in (
        select e.employee_id, e.salary, j.min_salary, j.max_salary
        from employees e
        join jobs j on j.job_id = e.job_id
        where e.department_id = p_dept
    ) loop
        v_nowa := r.salary * (1 + p_procent / 100);

        if v_nowa between r.min_salary and r.max_salary then
            update employees
            set salary = v_nowa
            where employee_id = r.employee_id;
        else
            dbms_output.put_line('Pominięto pracownika ' || r.employee_id || ': pensja poza widełkami');
        end if;
    end loop;
    exception
    when brak_dept then
        dbms_output.put_line('Departament ' || p_dept || ' nie istnieje');
end;
/

update employees set department_id = 999 where employee_id = 100;
set serveroutput on;

begin
    podwyzka_dept(50, 10);
    podwyzka_dept(999, 10);
end;
/
rollback;


--Zad8
create procedure przenies_pracownika (
    p_id employees.employee_id%type,
    p_nowy_dept employees.department_id%type
) is
    brak_pracownika exception;
    brak_dept exception;
    v_ile number;
begin
    select count(*)
    into v_ile
    from departments
    where department_id = p_nowy_dept;

    if v_ile = 0 then
        raise brak_dept;
    end if;

    update employees
    set department_id = p_nowy_dept
    where employee_id = p_id;

    if sql%rowcount = 0 then
        raise brak_pracownika;
    end if;

    dbms_output.put_line('Przeniesiono owego pracownika ' || p_id);
exception
    when brak_dept then
        dbms_output.put_line('Departament ' || p_nowy_dept || ' nie istnieje :)');
    when brak_pracownika then
        dbms_output.put_line('Pracownik ' || p_id || ' nie istnieje :)');
end;
/

set serveroutput on;

begin
    przenies_pracownika(100, 90);
    przenies_pracownika(100, 999);
    przenies_pracownika(9999, 90);
end;
/

rollback;



--Zad9
create procedure usun_dept (
    p_id departments.department_id%type
) is
    v_ile number;
begin
    select count(*)
    into v_ile
    from employees e
    where e.department_id = p_id;

    if v_ile > 0 then
        dbms_output.put_line('Nie usunięto: w departamencie ' || p_id || ' jest pracowników: ' || v_ile);
    else
        delete from departments d
        where d.department_id = p_id;

        if sql%rowcount = 0 then
            dbms_output.put_line('Departament ' || p_id || ' nie istnieje');
        else
            dbms_output.put_line('Usunięto departament ' || p_id);
        end if;
    end if;
exception
    when others then
        dbms_output.put_line('Błąd: ' || sqlcode || ' ' || sqlerrm);
end;
/
*/
set serveroutput on;

begin
    usun_dept(50);
    usun_dept(999);
end;
/

rollback;