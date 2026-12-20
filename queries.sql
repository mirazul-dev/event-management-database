-- Create user table 

create table users(
  id serial primary key,
  name varchar(100) not null, 
  email varchar(100) unique not null,
  password text not null,
  role varchar(20) not null default 'attendee' check(role in('attendee', 'organizer')),

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- insert data into users
insert into users(id, name, email,password,role)
values
  (1, 'Farah Ahmed', 'farah@example.com', '$2y$10$r.R4w8cxfN2s6DvMXL/Kke7.iLPmUeHWwspXppxKuOI/X97vLWkNq', 'organizer'),
  (2, 'Sami Khan', 'sami@example.com', '$2y$10$llOw4OXGa8o8SyjsPUumwOs5qm1TXhevkuKA5D7v3rxasLuZBF0FG', 'organizer'),
  (3, 'Nadia Islam', 'nadia@example.com', '$2y$10$jwSUz3GemSwvq0VPFLR5O.DdJiA0UXBh5Lq0py/OXz8jVgjm89J42', 'attendee'),
  (4, 'Arif Rahman', 'arif@example.com', '$2y$10$ZsYsdQOoi26dCOge9JzlAOUCD9mt7BKJG45rKSAikeDRw1iJJdO7m', 'attendee'),
  (5, 'Jui Roy', 'jui@example.com', '$2y$10$/0Tos9aGhI5DiD6dbmLFT.9zSxEjQc1LVOSf36gKd19eUXODC7GnS', 'attendee');

-- create Events Table 
create table events(
  id serial primary key,
  title varchar(200) not null,
  description text not null,
  category varchar(50) not null,
  date timestamptz not null,
  location varchar(100) not null,
  total_seats integer not null check( total_seats > 0),
  available_seats integer not null  check(available_seats >= 0 and available_seats <= total_seats),
  price numeric(10,2) not null check( price >= 0),
  organizer_id integer not null references users(id),
  
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Insert into events
insert into events (id, title, description, category, date, location,
                    total_seats, available_seats, price, organizer_id)
values
  (101, 'SQL Bootcamp', 'Practice joins and grouping.', 'tech', '2027-02-12 10:00:00+06', 'Dhaka', 12, 6, 500.00, 1),
  (102, 'Acoustic Night', 'Live acoustic music.', 'music', '2027-02-08 18:00:00+06', 'Dhaka', 10, 5, 800.00, 2),
  (103, 'Git Workshop', 'Learn Git with a team.', 'tech', '2027-02-01 09:00:00+06', 'Online', 20, 20, 0.00, 1),
  (104, 'SQL Bootcamp', 'Explore relational databases.', 'tech', '2027-02-20 10:00:00+06', 'Chattogram', 6, 0, 350.00, 2),
  (105, 'Design Lab', 'Build a design system.', 'workshop', '2027-02-18 15:00:00+06', 'Khulna', 25, 25, 350.00, 1),
  (106, 'Cloud Basics', 'Learn cloud fundamentals.', 'tech', '2027-01-31 14:00:00+06', 'Online', 15, 15, 250.00, 2),
  (107, 'Photo Walk', 'Practice outdoor photography.', 'workshop', '2027-02-14 08:00:00+06', 'Sylhet', 10, 5, 600.00, 2);

-- create bookings table
create table bookings(
  id serial primary key,
  event_id integer not null references events(id) on delete no action,
  attendee_id integer not null references users(id),
  tickets_booked integer not null check(tickets_booked > 0),
  total_price numeric(10,2) not null check(total_price >= 0),
  status varchar(20) not null default 'confirmed' check(status in('confirmed', 'cancelled')),

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

insert into bookings (id, event_id, attendee_id, tickets_booked, total_price, status)
values
  (1, 101, 3, 2, 1000.00, 'confirmed'),
  (2, 102, 4, 4, 3200.00, 'confirmed'),
  (3, 101, 2, 1, 500.00, 'confirmed'),
  (4, 104, 3, 1, 300.00, 'confirmed'),
  (5, 102, 3, 1, 800.00, 'cancelled'),
  (6, 101, 5, 3, 1500.00, 'confirmed'),
  (7, 104, 4, 2, 600.00, 'confirmed'),
  (8, 102, 1, 1, 800.00, 'confirmed'),
  (9, 104, 5, 1, 350.00, 'confirmed'),
  (10, 106, 4, 2, 500.00, 'cancelled'),
  (11, 104, 3, 2, 700.00, 'confirmed'),
  (12, 101, 4, 2, 1000.00, 'cancelled'),
  (13, 107, 3, 2, 1200.00, 'confirmed'),
  (14, 107, 5, 2, 1200.00, 'confirmed'),
  (15, 107, 1, 1, 600.00, 'confirmed');

-- create update modified function
CREATE FUNCTION update_modified_column()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

-- create trigger fro users
CREATE TRIGGER users_trigger
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION update_modified_column();

-- create trigger fro events
CREATE TRIGGER events_trigger
BEFORE UPDATE ON events
FOR EACH ROW
EXECUTE FUNCTION update_modified_column();

-- create trigger fro bookings
CREATE TRIGGER bookings_trigger
BEFORE UPDATE ON bookings
FOR EACH ROW
EXECUTE FUNCTION update_modified_column();


-- Query 1 · Booking history
select b.id as booking_id, u.name as attendee_name, event_id, title as event_title,  tickets_booked, total_price, status from bookings as b
inner join events as e on e.id = b.event_id inner join users as u on u.id = b.attendee_id order by booking_id asc

-- Query 2 · Events with no booking history
select id as event_id, title, category from events as e
where not exists(select 1 from bookings as b where b.event_id = e.id) order by event_id asc

-- Query 3 · Available tech events
select id as event_id, title, available_seats,price from events as e
where e.category = 'tech' and e.available_seats > 0 and e.date >= '2027-02-01 09:00:00+06' order by e.date asc, e.id

-- Query 4 · Ticket sales and revenue
select event_id, title, count(b.id) as confirmed_bookings, sum(b.tickets_booked) as tickets_sold, sum(b.tickets_booked * e.price) as revenue from bookings as b
inner join events as e on b.event_id = e.id where b.status = 'confirmed'
group by event_id, title having count(e.id) > 2 
order by revenue desc, event_id asc;






