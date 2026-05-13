create database CarRentalManagement ;
use CarRentalManagement ;
-- tạo bảng 
create table Vehicles (
vehicle_id varchar(5) primary key ,
vehicle_name varchar(100) not null ,
vehicle_type varchar(200) ,
daily_rate decimal(18,2) check(daily_rate>0),
status varchar(200) default 'Available'
);

create table Clients (
client_id varchar(5) primary key ,
full_name varchar(200) not null ,
citizen_id int unique ,
phone_number varchar(11) ,
register_date date
);

create table Rentals (
rental_id varchar(5) primary key,
client_id varchar(5) , 
vehicle_id varchar(5) , 
start_date date , 
expected_return_date date ,
total_amount decimal(18,2) check(total_amount>0) ,
status varchar(10) default 'Active',
foreign key(client_id) references Clients(client_id) ,
foreign key (vehicle_id) references Vehicles(vehicle_id) 
);

create table Payments (
payment_id varchar(5) primary key ,
rental_id varchar(5) ,
payment_date date ,
amount decimal(18,2) check(amount>0) ,
method varchar(10) default 'Cash' ,
foreign key(rental_id) references Rentals (rental_id)
) ; 

create table Maintenance_Logs (
log_id int primary key , 
vehicle_id varchar(5) ,
description varchar(100) ,
maintenance_date date ,
cost decimal(18,2) default 0 check(cost>=0),
foreign key(vehicle_id) references Vehicles (vehicle_id)
);
-- dml 
insert into Vehicles (vehicle_id ,vehicle_name ,vehicle_type ,daily_rate ,status) values
('V001','Toyota Vios','Sedan',700000,'Available'),
('V002','Hyundai Tucson','SUV',1200000,'Rented'),
('V003','Ford Transit' ,'Van',1800000,'Available'),
('V004','Mazda CX5','SUV',1300000,'Maintenance') ,
('V005','Kia Morning','Hatchback',500000,'Available');

insert into Clients(client_id,full_name,citizen_id,phone_number,register_date) values
('C001','Nguyen Van An' ,001199900001,'0901112223','2024-01-15'),
('C002','Tran Thi Bich' ,001198800002 ,'0988877766','2024-06-20'),
('C003','Le Hoang Nam',001200000003,'0903334445','2025-03-10'),
('C004','Nguyen Minh Duc',001199500004,'0355556667','2023-12-05'),
('C005','Pham Thu Ha',001200100005,'0779998881','2026-01-01');


insert into Rentals(rental_id,client_id,vehicle_id,start_date,expected_return_date,total_amount,status) values
('R001','C001','V002','2025-01-10','2025-01-15',6000000,'Active'),
('R002','C002','V001','2025-02-05','2025-02-08',2100000,'Completed'),
('R003','C003','V003','2025-03-12','2025-03-15',5400000,'Completed'),
('R004','C004','V005','2024-12-20','2024-12-22',1000000,'Completed'),
('R005','C005','V004','2026-01-05','2026-01-10',6500000,'Cancelled');

insert into Payments(payment_id,rental_id,payment_date,amount,method) values 
('P001','R002','2025-02-08',2100000,'Cash'),
('P002','R003','2025-03-15',5400000,'Transfer'),
('P003','R004','2024-12-22',1000000,'Card'),
('P004','R001','2025-01-10',3000000,'Transfer'),
('P005','R005','2026-01-05',2000000,'Cash');

insert into Maintenance_Logs(log_id,vehicle_id,description,maintenance_date,cost) values
(1,'V004','Bao duong dong co','2025-12-01',1500000),
(2,'V001','Thay dau may','2023-11-15',300000),
(3,'V003','Kiem tra phanh','2024-05-20',700000),
(4,'V005','Ve sinh noi that','2023-10-10',200000),
(5,'V002','Sua dieu hoa','2025-01-05',900000);

-- update 
update Vehicles 
set daily_rate = daily_rate *1.1 
where vehicle_type = 'SUV' ;

-- dalete 
delete from Maintenance_Logs 
where cost < 500000 and maintenance_date < '2024-01-01' ;

-- truy vấn 
-- câu 1 
select * from Rentals 
where start_date between '2025-01-01' and '2025-03-31' ;

-- câu 2 
select full_name , phone_number from Clients 
where full_name like 'Nguyen%' and register_date < '2025-01-01' ;

-- câu 3 
select * from Payments 
order by amount desc 
limit 4 offset 2 ;


-- truy vấn dữ liệu nâng cao 
-- câu 1 
select vehicle_name , vehicle_type , start_date , total_amount 
from Vehicles v 
left join Rentals r on v.vehicle_id = r.vehicle_id ;

-- câu 2 
SELECT
    c.client_id,
    c.full_name,
    SUM(p.amount) AS total_paid
FROM Clients c
JOIN Rentals r
    ON c.client_id = r.client_id
JOIN Payments p
    ON r.rental_id = p.rental_id
GROUP BY c.client_id, c.full_name
HAVING SUM(p.amount) > 20000000;
-- câu 3 
select vehicle_type , count(rental_id) as 'số lượt thuê xe theo từng loại'
from Vehicles v 
join Rentals r on v.vehicle_id = r.vehicle_id 
group by vehicle_type 
order by count(rental_id) desc 
limit 1 ;
-- phần 4
-- phần 1
 create index idx_rental_dates on Rentals (start_date,expected_return_date) ;
  -- phần 2 
  create view vw_vehicle_status_summary as 
  select vehicle_name , vehicle_type , 
-- phân 5 
-- câu 1 
delimiter //
create trigger trg_after_payment_inser
 after insert on Payments for each row 
 begin 
 update Rentals  
 set status = 'Completed' 
 where rental_id = new.rental_id ;
update Vehicles  
set status = 'Available' 
where vehicle_id = ( select vehicle_id
        from Rentals
        where rental_id = NEW.rental_id);
end // 
delimiter ;

-- câu 2 
delimiter //
create trigger trg_prevent_delete_active_client 
after delete on Clients for each row 
begin 
IF EXISTS (
        SELECT 1
        FROM Rentals
        WHERE client_id = OLD.client_id
          AND status = 'Active'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'lỗi';
    END IF;
end //
delimiter ; 

-- phần 6 
-- câu 1
delimiter //
create procedure sp_get_vehicle_availability (
IN p_vehicle_id VARCHAR(10),
OUT p_message VARCHAR(50)
)
begin 

end//
delimiter ;

