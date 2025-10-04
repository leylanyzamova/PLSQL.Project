--Problem:Fetch and display the email of the guest with National ID 123.
--Log this access action into the audit table, and update the guest's address.
--Handle the case when the guest is not found.

SET SERVEROUTPUT ON;
DECLARE
    v_email GUESTS_BLACKHOTEL.Email%TYPE;
BEGIN
   
    INSERT INTO BLACKHOTEL_AUDIT_LOG (ACTION_TYPE, USER_NAME, TABLE_NAME)
    VALUES ('CHECK_EMAIL', USER, 'GUESTS_BLACKHOTEL');

 
    SELECT Email INTO v_email FROM GUESTS_BLACKHOTEL
    WHERE National_Id = 123;

    DBMS_OUTPUT.PUT_LINE('Guest Email: ' || v_email);
    

    UPDATE GUESTS_BLACKHOTEL
    SET Address = 'Updated Address, Ashgabat'
    WHERE National_Id = 123;

    DBMS_OUTPUT.PUT_LINE('Guest address updated successfully.');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Guest not found.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/
    
  

   --Problem:--Insert an audit log when a user creates a new room.
   BEGIN
    INSERT INTO BLACKHOTEL_AUDIT_LOG (ACTION_TYPE, USER_NAME, TABLE_NAME)
    VALUES ('ROOM CREATED', USER, 'ROOMS_BLACKHOTEL');
    DBMS_OUTPUT.PUT_LINE('Inserted log entry.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Insert failed: ' || SQLERRM);
END;
/



--Problem: Fetch and display the first name of the employee with ID 1000.
DECLARE
    v_name EMPLOYEES_BLACKHOTEL.First_Name%TYPE;
BEGIN
    SELECT First_Name INTO v_name
    FROM EMPLOYEES_BLACKHOTEL
    WHERE Emp_Id = 1000;

    DBMS_OUTPUT.PUT_LINE('Employee Name: ' || v_name);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE(' No employee found.');
END;
/

-- Problem: Count how many reservations exist in the hotel system.
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM RESERVATIONS_BLACKHOTEL;

    DBMS_OUTPUT.PUT_LINE('Total Reservations: ' || v_count);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(' Count failed: ' || SQLERRM);
END;
/

--B PART
--Determine discount rate based on the number of nights booked.
DECLARE
    v_nights NUMBER := 4;
    v_discount NUMBER;
BEGIN
    IF v_nights >= 7 THEN
        v_discount := 20;
    ELSIF v_nights >= 3 THEN
        v_discount := 10;
    ELSE
        v_discount := 0;
    END IF;

    DBMS_OUTPUT.PUT_LINE('Discount: ' || v_discount || '%');
END;
/

--Problem: Determine room category based on room type.
DECLARE
    v_room_type VARCHAR2(20) := 'Suite';
    v_category VARCHAR2(20);
BEGIN
    CASE v_room_type
        WHEN 'Single' THEN v_category := 'Basic';
        WHEN 'Double' THEN v_category := 'Standard';
        WHEN 'Suite' THEN v_category := 'Luxury';
        ELSE v_category := 'Unknown';
    END CASE;

    DBMS_OUTPUT.PUT_LINE('Room Category: ' || v_category);
END;
/

--Problem: Print a welcome message for each night of a guest's stay.DE
DECLARE
v_nights NUMBER :=3;
BEGIN
FOR i in 1.. v_nights LOOP
DBMS_OUTPUT.PUT_LINE('Welcome to night #' || i);
END LOOP;
end;
/

--Problem: Count how many guests you print until reaching the maximum (manually controlled).
DECLARE 
v_count NUMBER :=1;
BEGIN
WHILE v_count<=3 
LOOP
DBMS_OUTPUT.PUT_LINE('Processing guest #' || v_count);
v_count:=v_count+1;
END LOOP;
END;
/

--Problem: Simulate checking rooms until one is found available.
DECLARE
    v_room_id NUMBER := 100;
BEGIN
    LOOP
    DBMS_OUTPUT.PUT_LINE('Checking Room: ' || v_room_id);
    IF v_room_id = 102 THEN
     DBMS_OUTPUT.PUT_LINE(' Available Room Found: ' || v_room_id);
     EXIT;
    END IF;
   v_room_id := v_room_id + 1;
   END LOOP;
   END;
/
--C PART
--Store and display up to 3 Room IDs available for VIP guests.
DECLARE
TYPE RoomArray is VARRAY(3)OF NUMBER ;
vip_rooms RoomArray:=RoomArray(101,102,103);
BEGIN
for i in 1..vip_rooms.COUNT LOOP
 DBMS_OUTPUT.PUT_LINE('VIP Room ID: ' || vip_rooms(i));
 END LOOP;
 END;
 /
 -- Store and display guest names using index-by table
DECLARE
    TYPE GuestList IS TABLE OF VARCHAR2(50) INDEX BY PLS_INTEGER;
    guests GuestList;
BEGIN
    guests(1) := 'Leyla Nyzamova';
    guests(2) := 'Kerim Gurbannepesow';

    FOR i IN 1..guests.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE('Guest #' || i || ': ' || guests(i));
    END LOOP;
END;
/



 --Requirement D – Exception Handling 
 --3 implicit exceptions
-- 2 explicit exceptions
 -- IMPLICIT: NO_DATA_FOUND
 --Problem: Try to select a guest that doesn’t exist.
declare
v_email varchar2(50);
begin
select email into v_email
from guests_blackhotel
where National_id=99999;
DBMS_OUTPUT.PUT_LINE('Email: ' || v_email);
exception
when NO_DATA_FOUND then
 DBMS_OUTPUT.PUT_LINE(' No guest found with that ID.');
end;
/

--Problem: Select from multiple employees with the same job

declare
v_id NUMBER;
begin
select emp_id into v_id
from Employees_Blackhotel
where job_id=2;
 DBMS_OUTPUT.PUT_LINE('Emp ID: ' || v_id);
 exception
when TOO_many_Rows then
DBMS_OUTPUT.PUT_LINE('More than one employee found');
end;
/

--implicit zero_divide
--Problem: Divide total amount by 0 guests.
declare
v_total Number:=100;
v_count NUMBER:=0;
v_avg NUMBER;
begin
v_avg:=v_total/v_count;
exception
when zero_divide then
 DBMS_OUTPUT.PUT_LINE('Cannot divide by zero!');
end;
/
--Explicit
--RAise_app_error
--Problem: Room cost must not be negative.
DECLARE
        v_cost NUMBER := -50;
    BEGIN
        IF v_cost < 0 THEN
            RAISE_APPLICATION_ERROR(-20001, ' Room cost cannot be negative!');
        END IF;
    END;
    /
    
--Problem: Manually raise an exception if guest is not found.
declare
e_guest_not_found exception;
v_count Number;
begin
select count(*)into v_count 
from guests_blackhotel
where national_id=0;
if v_count=0 then
Raise e_guest_not_found;
end if;
exception
when e_guest_not_found then
 DBMS_OUTPUT.PUT_LINE(' Guest does not exist!');
end;
/
-- E part
-- Implicit Cursor (No Parameters)
--Update the salary of all Room Service employees and display how many rows were updated using SQL%ROWCOUNT.
Begin
update employees_blackhotel
set salary_in_SR =salary_in_SR+150
where job_id=3;
 DBMS_OUTPUT.PUT_LINE(SQL%ROWCOUNT || ' room service salaries updated.');
 end;
 /
--problem: Give a bonus to all employees earning more than 3000 and lock rows for safe update.
--Explicit Cursor (Without Parameters) + FOR UPDATE
DECLARE
    CURSOR c_bonus IS
        SELECT Emp_Id, Salary_in_SR
        FROM EMPLOYEES_BLACKHOTEL
        WHERE Salary_in_SR > 3000
        FOR UPDATE;
        begin
        for emp_rec in c_bonus 
        loop
        update employees_blackhotel
         set salary_in_SR =emp_rec.Salary_in_SR +100
        where current of c_bonus;
        DBMS_OUTPUT.PUT_LINE('Bonus applied to Emp ID: ' || emp_rec.Emp_Id);
        end loop;
        end;
        /
        --Explicit Cursor (With Parameter)
--Problem: Display all employees with a specific job ID (passed as a parameter to the cursor).


set serveroutput on;
declare
cursor c_by_job(p_job_id NUMBER)is
select emp_id,FIRST_name,Last_name
from employees_blackhotel
where job_id=p_job_id;

begin
for emp_rec in c_by_job(2)
loop
dbms_OUTPUT.PUT_LINE('Receptionist: ' ||emp_rec.First_name||' '||emp_rec.Last_name);
end loop;
end;
/

--F part
--problem Function: Calculate Total Reservation Cost

CREATE OR REPLACE FUNCTION CALC_TOTAL_COST(p_res_id NUMBER) RETURN NUMBER IS
    v_nights NUMBER;
    v_rate NUMBER;
BEGIN
    SELECT (Check_Out - Check_In), Cost_Per_Night
    INTO v_nights, v_rate
    FROM RESERVATIONS_BLACKHOTEL
    WHERE Reservation_Id = p_res_id;

    RETURN v_nights * v_rate;
END;
/

--problem  func get guest email
set SERVEROUTPUT on
CREATE or replace function get_guest_email(p_id Number)RETURN VARCHAR2 is
v_email VARCHAR2(50);
begin
select email into v_email from guests_blackhotel where National_id=p_id;
return v_email;
end;
/


--  problem Function to get room cost
set SERVEROUTPUT on;
CREATE OR REPLACE FUNCTION GET_ROOM_COST(p_room_id NUMBER) RETURN NUMBER IS
    v_cost NUMBER;
BEGIN
    SELECT Cost_Per_Night INTO v_cost FROM ROOMS_BLACKHOTEL WHERE Room_Id = p_room_id;
    RETURN v_cost;
END;
/


select * from guests_blackhotel;

-- problem Procedure: Assign Staff
CREATE or REPLACE procedure assign_staff(p_res_id Number,p_emp_id number)is
begin
insert into reservation_staff_blackhotel(reservation_id,emp_id,role,Assigned_date)
values(p_res_id,p_emp_id,'Assigned',Sysdate);
end;
/
--Procedure: problem Display Developer

create or replace procedure display_devoloper is
begin
    DBMS_OUTPUT.PUT_LINE('Project developed by Leyla Nyzamova');
 end;
 /
-- Procedure:  problem Update Employee Email
create or replace procedure update_email(p_emp_id number,p_email varchar2)is
begin
update employees_blackhotel set email= p_email where Emp_id=p_emp_id;

end;
/

--Package:requirment HOTEL_ADMIN_PKG
create or replace package hotel_admin_pkg as
function calc_total_cost(p_res_id number)return number;
function get_guest_email(p_id number)return varchar2;
function get_room_cost (p_room_id NUMBER) RETURN NUMBER;
procedure assign_staff(p_res_id number,p_emp_id number);
procedure update_email(p_emp_id number,p_email varchar2);
procedure display_devoloper;
end;
/

-- part G Statement-Level Trigger: Log Room Insert
create or replace TRIGGER TRG_Log_room_insert
after insert on rooms_blackhotel
begin
insert into Blackhotel_audit_log(action_type,user_name,table_name)
values('insert',user,'rooms_blackhotel');
end;
/
-- problem Log Employee Delete
create or replace TRIGGER TRG_LOG_emp_delete
after delete on employees_blackhotel
BEGIN
INSERT INTO BLACKHOTEL_AUDIT_LOG (ACTION_TYPE, USER_NAME, TABLE_NAME)
values('delete',user,'employees_blackhotel');
end;
/
    --problem Row-Level Trigger: Salary Update Log
set serveroutput on;
    create or replace trigger trg_salary_change
    before update of salary_in_sr on employees_blackhotel
    for each row
    begin
      DBMS_OUTPUT.PUT_LINE('Salary changed from '||:old.salary_in_sr||'to'||:new.Salary_in_sr);
      end;
      /
      --problem  Row-Level Trigger: Room Insert Message
      create or replace trigger trg_room_insert_notify
      after insert on rooms_blackhotel
      for each row
      begin
      dbms_output.put_line('Room_id'||:new.room_id||'added by devoloper :Leyla Nyzamova');
end;
/



    





