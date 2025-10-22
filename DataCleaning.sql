-- Data Cleaning
# Appointment Table
select * from hospital.appointment;

ALTER TABLE hospital.appointment DROP COLUMN `Time`;
ALTER TABLE hospital.appointment MODIFY COLUMN `Date` DATE ;
-- -- Duplicates
WITH count AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY AppointmentID, `Date`, PatientID, DoctorID 
                              ORDER BY PatientID) AS c
    FROM hospital.appointment
)
SELECT *
FROM count
WHERE c > 1;

-- -- NULL 
select * 
from hospital.appointment 
where AppointmentID is NULL OR `Date` is NULL OR PatientID is NULL OR DoctorID is NULL  ;

# Billing Table
select * from hospital.billing ;
WITH count AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY InvoiceID,PatientID ,Items, Amount ORDER BY PatientID) AS c
    FROM hospital.billing
)
SELECT *
FROM count
WHERE c > 1;

-- -- NULL 
select * 
from hospital.billing 
where PatientID is NULL OR `Items` is NULL OR InvoiceID is NULL OR Amount is NULL  ;

-- -- Invalid Values/ Outliers
select *
from hospital.billing 
where amount < 0;


# Doctor Table 
select * from hospital.doctor;
ALTER TABLE hospital.doctor DROP COLUMN `DoctorContact`;

-- -- Consistency 

UPDATE hospital.doctor set DoctorName=TRIM(lower(DoctorName));
UPDATE hospital.doctor set Specialization=TRIM(lower(Specialization));

select Distinct Specialization 
from hospital.doctor ;

UPDATE hospital.doctor
SET Specialization = CASE 
    WHEN Specialization LIKE '%ologists' THEN REPLACE(Specialization, 'ologists', 'ologist')
    WHEN Specialization = 'pediatrics' THEN 'pediatric'
    WHEN Specialization = 'geriatrics' THEN 'geriatric'
    ELSE Specialization
END;
select Distinct Specialization 
from hospital.doctor ;

WITH count AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY DoctorID,DoctorName ,Specialization ORDER BY DoctorID) AS c
    FROM hospital.doctor
)
SELECT *
FROM count
WHERE c > 1;

-- -- NULL 
select * 
from hospital.doctor 
where DoctorID is NULL OR DoctorName is NULL OR Specialization is NULL  ;


#Medical Procedure 
select * from hospital.`medical procedure`;



-- -- Consistency
UPDATE hospital.`medical procedure` set ProcedureName=TRIM(lower(ProcedureName));

select distinct ProcedureName
from hospital.`medical procedure`;

UPDATE hospital.`medical procedure`
SET ProcedureName = REGEXP_REPLACE(ProcedureName, '\\(.*\\)', '');

UPDATE hospital.`medical procedure`
SET ProcedureName = REPLACE(ProcedureName, ',', '');

select distinct ProcedureName
from hospital.`medical procedure`;

-- -- Duplicates
WITH count AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY ProcedureID, ProcedureName , AppointmentID 
                              ORDER BY ProcedureID) AS c
    FROM hospital.`medical procedure`
)
SELECT *
FROM count
WHERE c > 1;

-- -- NULL 
select * 
from hospital.`medical procedure`
where ProcedureID is NULL OR ProcedureName is NULL OR AppointmentID is NULL ;

# Patient table
select * 
from hospital.patient;

UPDATE hospital.patient set firstname=TRIM(lower(firstname));
UPDATE hospital.patient set lastname=TRIM(lower(lastname));

select * from hospital.patient ;
WITH count AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY PatientID,firstname,lastname, email ORDER BY PatientID) AS c
    FROM  hospital.patient
)
SELECT *
FROM count
WHERE c > 1;

-- -- NULL 
select * 
from  hospital.patient 
where PatientID is NULL OR firstname is NULL OR lastname is NULL OR email is NULL  ;