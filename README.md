# Event Management and Booking System | PostgreSQL

A PostgreSQL database project for managing event organizers, attendees, events, and ticket bookings. This repository demonstrates relational database design, sample data insertion, joins, filtering, grouping, and aggregate queries.

## Database Schema

The database contains three related tables:

| Table | Purpose |
| --- | --- |
| `users` | Stores attendees and organizers. |
| `events` | Stores event details, pricing, capacity, and organizer. |
| `bookings` | Stores ticket reservations and booking statuses. |

### Relationships

- `events.organizer_id` references `users.id`.
- `bookings.attendee_id` references `users.id`.
- `bookings.event_id` references `events.id`.
- All three foreign keys use `ON DELETE CASCADE`.

> **Note:** The database does not enforce attendee-only bookings or organizer-only event ownership through constraints. Those roles must be validated separately if required.

## 1. Create and Populate `users`

```sql
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(250) NOT NULL,
    role VARCHAR(16) CHECK (role IN ('attendee', 'organizer')) DEFAULT 'attendee'
);

INSERT INTO users (name, email, password, role)
VALUES
    ('Farah Ahmed', 'farah@example.com', '12345', 'organizer'),
    ('Sami Khan', 'sami@example.com', '12345', 'organizer'),
    ('Nadia Islam', 'nadia@example.com', '12345', 'attendee'),
    ('Arif Rahman', 'arif@example.com', '12345', 'attendee'),
    ('Jui Roy', 'jui@example.com', '12345', 'attendee');

SELECT * FROM users;
```

## 2. Create and Populate `events`

```sql
CREATE TABLE IF NOT EXISTS events (
    id SERIAL PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(16) NOT NULL,
    date TIMESTAMP NOT NULL,
    location VARCHAR(80) NOT NULL,
    total_seats INT CHECK (total_seats > 0) NOT NULL,
    available_seats INT NOT NULL,
    price DECIMAL(10, 2) CHECK (price >= 0) NOT NULL,
    organizer_id INT REFERENCES users(id) ON DELETE CASCADE
);

ALTER TABLE events
ALTER COLUMN description DROP NOT NULL;

INSERT INTO events
    (id, title, category, date, location, total_seats, available_seats, price, organizer_id)
VALUES
    (101, 'SQL Bootcamp', 'tech', '2027-02-12 10:00', 'Dhaka', 12, 6, 500.00, 1),
    (102, 'Acoustic Night', 'music', '2027-02-08 18:00', 'Dhaka', 10, 5, 800.00, 2),
    (103, 'Git Workshop', 'tech', '2027-02-01 09:00', 'Online', 20, 20, 0.00, 1),
    (104, 'SQL Bootcamp', 'tech', '2027-02-20 10:00', 'Chattogram', 6, 0, 350.00, 2),
    (105, 'Design Lab', 'workshop', '2027-02-18 15:00', 'Khulna', 25, 25, 350.00, 1),
    (106, 'Cloud Basics', 'tech', '2027-01-31 14:00', 'Online', 15, 15, 250.00, 2),
    (107, 'Photo Walk', 'workshop', '2027-02-14 08:00', 'Sylhet', 10, 5, 600.00, 2);

SELECT * FROM events;
```

## 3. Create and Populate `bookings`

```sql
CREATE TABLE IF NOT EXISTS bookings (
    id SERIAL PRIMARY KEY,
    event_id INT REFERENCES events(id) ON DELETE CASCADE,
    attendee_id INT REFERENCES users(id) ON DELETE CASCADE,
    tickets_booked INT NOT NULL,
    total_price INT NOT NULL,
    status VARCHAR(16) CHECK (status IN ('confirmed', 'cancelled'))
);

INSERT INTO bookings (event_id, attendee_id, tickets_booked, total_price, status)
VALUES
    (101, 3, 2, 1000.00, 'confirmed'),
    (102, 4, 4, 3200.00, 'confirmed'),
    (101, 2, 1, 500.00, 'confirmed'),
    (104, 3, 1, 300.00, 'confirmed'),
    (102, 3, 1, 800.00, 'cancelled'),
    (101, 5, 3, 1500.00, 'confirmed'),
    (104, 4, 2, 600.00, 'confirmed'),
    (102, 1, 1, 800.00, 'confirmed'),
    (104, 5, 1, 350.00, 'confirmed'),
    (106, 4, 2, 500.00, 'cancelled'),
    (104, 3, 2, 700.00, 'confirmed'),
    (101, 4, 2, 1000.00, 'cancelled'),
    (107, 3, 2, 1200.00, 'confirmed'),
    (107, 5, 2, 1200.00, 'confirmed'),
    (107, 1, 1, 600.00, 'confirmed');

SELECT * FROM bookings;

ALTER TABLE bookings
ALTER COLUMN total_price TYPE DECIMAL(10, 2);
```

## SQL Queries

### Query 1: Booking Details with Attendee and Event Information

Retrieve every booking with its attendee name and event title, ordered by booking ID. This includes both confirmed and cancelled bookings.

```sql
SELECT
    b.id AS booking_id,
    name AS attendee_name,
    event_id,
    title AS event_title,
    tickets_booked,
    total_price,
    status
FROM bookings b
JOIN users u ON b.attendee_id = u.id
JOIN events e ON b.event_id = e.id
ORDER BY booking_id ASC;
```

**Concepts:** `INNER JOIN`, aliases, `ORDER BY`.

### Query 2: Events Without Any Bookings

Find events whose IDs do not appear in the bookings table, regardless of booking status.

```sql
SELECT
    id AS event_id,
    title,
    category
FROM events
WHERE id NOT IN (
    SELECT DISTINCT(event_id) FROM bookings
)
ORDER BY event_id ASC;
```

**Concepts:** subquery, `NOT IN`, `DISTINCT`.

**Expected result with sample data:** Events `103` (Git Workshop) and `105` (Design Lab).

### Query 3: Upcoming Tech Events with Available Seats

Find tech events on or after February 1, 2027, with at least one available seat, ordered by event date.

```sql
SELECT
    id AS event_id,
    title,
    available_seats,
    price
FROM events
WHERE category = 'tech'
  AND available_seats > 0
  AND date >= '2027-02-01'
ORDER BY date ASC;
```

**Concepts:** `WHERE`, `AND`, date filtering, sorting.

**Expected result with sample data:** Events `103` (Git Workshop) and `101` (SQL Bootcamp), in that order.

### Query 4: Revenue for Events with More Than Two Confirmed Bookings

Show events with more than two confirmed booking records, including the number of confirmed bookings, total tickets sold, and total revenue. Sort by revenue descending.

```sql
SELECT
    event_id,
    title,
    COUNT(*) AS confirmed_bookings,
    SUM(tickets_booked) AS tickets_sold,
    SUM(total_price) AS revenue
FROM bookings b
JOIN events e
    ON b.event_id = e.id
WHERE event_id IN (
    SELECT event_id
    FROM bookings
    WHERE status = 'confirmed'
    GROUP BY event_id
    HAVING COUNT(*) > 2
)
AND status != 'cancelled'
GROUP BY event_id, title
ORDER BY revenue DESC;
```

**Concepts:** `JOIN`, `GROUP BY`, `HAVING`, `COUNT`, `SUM`, subqueries.

**Expected result with sample data:**

| Event ID | Event title | Confirmed bookings | Tickets sold | Revenue |
| --- | --- | ---: | ---: | ---: |
| 101 | SQL Bootcamp | 3 | 6 | 3000.00 |
| 107 | Photo Walk | 3 | 5 | 3000.00 |
| 104 | SQL Bootcamp | 4 | 6 | 1950.00 |

> **Ordering correction:** Because Query 4 sorts by revenue descending, events `101` and `107` (3000.00 each) appear before event `104` (1950.00). Their relative order is unspecified without a secondary sort key.

## How to Run

1. Create a PostgreSQL database.
2. Run the `users`, `events`, and `bookings` sections **in that order**.
3. Execute Queries 1–4 to inspect the results.
4. Use `SELECT * FROM users;`, `SELECT * FROM events;`, and `SELECT * FROM bookings;` to inspect sample records.

> **Important:** These sample inserts are intended for a fresh database. Running them again may cause duplicate-email or duplicate-ID errors. The passwords (`12345`) are placeholder values for demonstration only; never store plaintext passwords in a real application.

## Data Notes

- `bookings.total_price` is initially created as `INT` and then changed to `DECIMAL(10,2)`, matching the provided SQL.
- Sample booking amounts are not always equal to `events.price * tickets_booked`; the queries report stored booking amounts rather than recalculating them.
- The sample includes bookings associated with users whose role is `organizer`.
- Seat availability is sample data and is not automatically updated by the SQL inserts.
- `events.id` uses explicit values (`101`–`107`); if inserting new events without IDs afterward, synchronize its serial sequence as needed.

## Technologies

- PostgreSQL
- SQL

## License

This project is provided for educational purposes.
