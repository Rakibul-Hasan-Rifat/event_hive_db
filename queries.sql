-- Queries of user table
create table if not exists users (
	id serial primary key,
	name varchar(50) not null,
	email varchar(100) unique not null,
	password varchar(250) not null,
	role varchar(16) check(role in ('attendee', 'organizer')) default 'attendee'
);

insert into users 
	(name, email, password, role)
values 
	('Farah Ahmed',	'farah@example.com', '12345', 'organizer'),
	('Sami Khan',	'sami@example.com', '12345', 'organizer'),
	('Nadia Islam',	'nadia@example.com', '12345', 'attendee'),
	('Arif Rahman',	'arif@example.com', '12345', 'attendee'),
	('Jui Roy',	'jui@example.com', '12345', 'attendee');

select * from users;

-- Queries of event table
create table if not exists events (
	id serial primary key,
	title varchar(100) not null, 
	description text not null, 
	category varchar(16) not null, 
	date timestamp not null, 
	location varchar(80) not null, 
	total_seats int check(total_seats > 0) not null,
	available_seats int not null,
	price decimal(10, 2) check(price >= 0) not null,
	organizer_id int references users(id) on delete cascade
);

alter table events 
alter column description drop not null;

insert into events 
	("id", title, category, date, location, total_seats, available_seats, price, organizer_id)
values
	(101, 'SQL Bootcamp', 	'tech',	'2027-02-12 10:00', 'Dhaka', 12, 6, 500.00, 1),
	(102, 'Acoustic Night',	'music', '2027-02-08 18:00', 'Dhaka',	10,	5, 800.00, 2),
	(103, 'Git Workshop', 'tech', '2027-02-01 09:00', 'Online', 20, 20, 0.00, 1),
	(104, 'SQL Bootcamp',	'tech',	'2027-02-20 10:00',	'Chattogram',	6,	0,	350.00,	2),
	(105, 'Design Lab',	'workshop',	'2027-02-18 15:00',	'Khulna',	25,	25,	350.00,	1),
	(106, 'Cloud Basics', 'tech',	'2027-01-31 14:00', 'Online', 15,	15,	250.00,	2),
	(107, 'Photo Walk', 'workshop',	'2027-02-14 08:00',	'Sylhet',	10,	5,	600.00,	2);

select * from events;

-- Queries of booking table
create table if not exists bookings (
	id serial primary key, 
	event_id int references events(id) on delete cascade, 
	attendee_id int references users(id) on delete cascade, 
	tickets_booked int not null, 
	total_price int not null, 
	status varchar(16) check (status in ('confirmed', 'cancelled'))
);

insert into bookings 
	(event_id, attendee_id, tickets_booked, total_price, status)
values
	(101,	3,	2,	1000.00,	'confirmed'),
	(102,	4,	4,	3200.00,	'confirmed'),
	(101,	2,	1,	500.00,	'confirmed'),
	(104,	3,	1,	300.00,	'confirmed'),
	(102,	3,	1,	800.00,	'cancelled'),
	(101,	5,	3,	1500.00,	'confirmed'),
	(104,	4,	2,	600.00,	'confirmed'),
	(102,	1,	1,	800.00,	'confirmed'),
	(104,	5,	1,	350.00,	'confirmed'),
	(106,	4,	2,	500.00,	'cancelled'),
	(104,	3,	2,	700.00,	'confirmed'),
	(101,	4,	2,	1000.00,	'cancelled'),
	(107,	3,	2,	1200.00,	'confirmed'),
	(107,	5,	2,	1200.00,	'confirmed'),
	(107,	1,	1,	600.00,	'confirmed');

select * from bookings;

alter table bookings 
alter column total_price type decimal(10,2);

-- query-1
select 
	b.id as booking_id, 
	name as attendee_name, 
	event_id, 
	title as event_title, 
	tickets_booked, 
	total_price, 
	status 
from bookings b
join users u on b.attendee_id = u.id 
join events e on b.event_id = e.id
order by booking_id asc;

-- query-2
select 
	id as event_id, 
	title, 
	category 
from events 
where id not in (
		select distinct(event_id) from bookings
	) 
order by event_id asc;

-- query-3
select
	id as event_id,
	title,
	available_seats,
	price
from events
where category = 'tech' and available_seats > 0 and date >= '2027-02-01'
order by date asc;

-- query-4
select 
	event_id, 
	title, 
	count(*) as confirmed_bookings, 
	sum(tickets_booked) as tickets_sold, 
	sum(total_price) as revenue 
from bookings b 
join events e 
	on b.event_id = e.id
where event_id in (
	select event_id from bookings where status = 'confirmed' group by event_id having count(*) > 2
	) 
	and
	status != 'cancelled'
group by event_id, title
order by revenue desc;

select * from bookings;
select * from users;
select * from events;