--Zad1
/*
create function nazwa_pracy (
    p_id jobs.job_id%type
) return jobs.job_title%type is
    v_nazwa jobs.job_title%type;
begin
    select job_title
    into v_nazwa
    from jobs
    where job_id = p_id;

    return v_nazwa;
exception
    when no_data_found then
        return 'Brak takiej pracy';
end;
/

select nazwa_pracy('IT_PROG') from dual;
select nazwa_pracy('Jaki_zawod') from dual;

--Zad2
create function roczne_zarobki (
    p_id employees.employee_id%type
) return number is
    v_wynik number;
begin
    select salary * 12 + salary * nvl(commission_pct, 0)
    into v_wynik
    from employees
    where employee_id = p_id;

    return v_wynik;
end;
/

select roczne_zarobki(100) from dual;


--Zad3
create or replace function nawias_kierunkowy (
    p_tel varchar2
) return varchar2 is
begin
    return '(' || substr(p_tel, 1, instr(p_tel, '.') - 1) || ')' || substr(p_tel, instr(p_tel, '.'));
end;
/
select nawias_kierunkowy('515.123.4567') from dual;
select nawias_kierunkowy(phone_number) from employees;

*/