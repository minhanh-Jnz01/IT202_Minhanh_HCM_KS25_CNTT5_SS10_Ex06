create database hospitalSytem_db;
use hospitalSytem_db;
create table patients (
    patient_id char(5) primary key,
    full_name varchar(100) not null,
    admission_time datetime default current_timestamp
);

create table vitals_logs (
    log_id int auto_increment primary key,
    patient_id char(5),
    heart_rate int check (heart_rate > 0),
    blood_pressure varchar(20),
    record_time datetime default current_timestamp,

    foreign key (patient_id)
    references patients(patient_id)
);

create index idx_patient_record
on vitals_logs(patient_id, record_time);

create view er_dashboard_view as
select
    p.patient_id,
    p.full_name,

    coalesce(cast(v.heart_rate as char), 'Pending') as heart_rate,

    coalesce(v.blood_pressure, 'Pending') as blood_pressure,

    v.record_time,

    case
        when v.heart_rate > 120 or v.heart_rate < 50 then 'CRITICAL'
        else 'STABLE'
    end as urgency_level

from patients p

left join vitals_logs v
on p.patient_id = v.patient_id

and v.record_time = (
    select max(v2.record_time)
    from vitals_logs v2
    where v2.patient_id = p.patient_id
);

update er_dashboard_view
set heart_rate = 90
where patient_id = 'BN001';

insert into er_dashboard_view (
    patient_id,
    full_name
)
values (
    'BN010',
    'nguyen van a'
);