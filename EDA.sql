CREATE TABLE hospital.hospital_data AS
select a.AppointmentID, a.`Date`,a.PatientID,a.DoctorID ,b.InvoiceID,b.Items,b.Amount,d.DoctorName,d.Specialization,m.ProcedureName ,p.firstname,p.lastname
from hospital.appointment a 
JOIN hospital.billing b on a.PatientID=b.PatientID
JOIN hospital.doctor d on a.DoctorID=d.DoctorID
JOIN hospital.`medical procedure` m on a.AppointmentID=m.AppointmentID
JOIN hospital.patient p on a.PatientID=p.PatientID ;


select *
from hospital.hospital_data;

ALTER TABLE hospital.hospital_data
ADD COLUMN PatientName VARCHAR(100);

UPDATE  hospital.hospital_data 
SET PatientName= CONCAT(firstname,' ' ,lastname);

ALTER TABLE hospital.hospital_data  DROP COLUMN firstname ;
ALTER TABLE hospital.hospital_data  DROP COLUMN lastname ;


select *
from hospital.hospital_data;


-- -- -- Exploratory Data Analysis
# 1) What is the most frequent procedure ?
with p_count as (select ProcedureName , count(*) as frequent 
	from hospital.hospital_data
	group by ProcedureName 
	)
select * , row_number()over(order by frequent desc) as `rank`
from p_count;

# 2) The least Frequent Procedure 
with p_count as (select ProcedureName , count(*) as frequent 
	from hospital.hospital_data
	group by ProcedureName 
	)
select * , row_number()over(order by frequent asc) as `rank`
from p_count;

# 3) The number of doctors for each specialization
select Specialization , count( distinct DoctorID) as frequent 
from hospital.hospital_data
group by Specialization
Order By frequent DESC;

# 4) How much does each patient pay ?
select PatientID, SUM(Amount) as total, YEAR(`Date`) as `Year`
from  hospital.hospital_data
group by PatientID, YEAR(`Date`)
order by total DESC;

# 5) The number of patients for each month , for each year

select distinct YEAR(`Date`) 
from  hospital.hospital_data;

select year(`Date`) as `year` ,count(distinct PatientID) as n_patient
from  hospital.hospital_data
group by `year` 
order by n_patient desc;

select *, ROW_NUMBER() OVER (PARTITION BY `year` ORDER BY n_patient) AS `order`
from (
	select year(`Date`) as `year`,month(`Date`) as `month` ,count(Distinct PatientID) as n_patient
	from hospital.hospital_data 
	GROUP BY `month` ,Year(`Date`) 
	) AS monthly_counts
ORDER BY `year`, `month`; 

# 6) The doctor with the highest working load


select d2.*, d1.DoctorName
from ( select distinct DoctorID , DoctorName , YEAR(`Date`) as `year` from hospital.hospital_data ) d1
JOIN 
	(select DoctorID, YEAR(`Date`) as`year` ,count(PatientID) as n_patient 
	from hospital.hospital_data
	group by DoctorID, YEAR(`Date`)
	order by YEAR(`Date`) ,n_patient ) d2
on d1.DoctorID=d2.DoctorID and d1.`year`=d2.`year`;

# 7)The procedure that costs the most and the one the costs the least

select ProcedureName , Amount  , row_number()over(order by Amount desc) as `rank`
from hospital.hospital_data;

select ProcedureName , Amount  , row_number()over(order by Amount asc) as `rank`
from hospital.hospital_data;

# 8) average payment 
select ProcedureName, AVG(Amount) AS avg_payment
from hospital.hospital_data
group by ProcedureName
order by avg_payment DESC;