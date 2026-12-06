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
*/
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
