# EventHive — Event Management Database

## Project Overview

EventHive is a PostgreSQL-based event management database designed to manage users, events, and ticket bookings.

The database allows organizers to create and manage events while attendees can book tickets. It stores booking records, tracks event seat availability, and supports SQL reports for booking history, events without bookings, available tech events, ticket sales, and revenue.

## Design Considerations

The database is designed with relational database principles to maintain data consistency and integrity.

- Each table has a primary key to uniquely identify its records.
- Foreign keys connect related records across tables.
- Unique and CHECK constraints prevent invalid data.
- Default values are used for roles, booking status, and timestamps.
- The bookings table connects users and events and also preserves booking history.
- Triggers automatically update the `updated_at` field whenever a record is modified.

## Database Tables

The database contains three tables: `users`, `events`, and `bookings`.

### 1. Users

Stores account information for attendees and organizers.

| Column | Description |
|---|---|
| `id` | Primary key; automatically generated |
| `name` | User's name; required |
| `email` | Unique email address; required |
| `password` | Password value; required |
| `role` | User role: `attendee` or `organizer`; defaults to `attendee` |
| `created_at` | Account creation timestamp |
| `updated_at` | Last update timestamp |

### 2. Events

Stores event details and identifies the organizer who owns each event.

| Column | Description |
|---|---|
| `id` | Primary key; automatically generated |
| `title` | Event title; required |
| `description` | Event description; required |
| `category` | Event category; required |
| `date` | Event date and time; required |
| `location` | Event location; required |
| `total_seats` | Total event capacity; must be greater than zero |
| `available_seats` | Remaining seats; must be between zero and total seats |
| `price` | Price per ticket; cannot be negative |
| `organizer_id` | Foreign key referencing `users(id)` |
| `created_at` | Event creation timestamp |
| `updated_at` | Last update timestamp |

### 3. Bookings

Stores ticket booking information and maintains booking history.

| Column | Description |
|---|---|
| `id` | Primary key; automatically generated |
| `event_id` | Foreign key referencing `events(id)` |
| `attendee_id` | Foreign key referencing `users(id)` |
| `tickets_booked` | Number of tickets booked; must be greater than zero |
| `total_price` | Total booking amount stored for the booking |
| `status` | Booking status: `confirmed` or `cancelled`; defaults to `confirmed` |
| `created_at` | Booking creation timestamp |
| `updated_at` | Last update timestamp |

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| Users → Events | 1:N | N:1 | One organizer can create zero or more events. Each event belongs to one organizer. |
| Users → Bookings | 1:N | N:1 | One attendee can make zero or more bookings. Each booking belongs to one attendee. |
| Events → Bookings | 1:N | N:1 | One event can have zero or more bookings. Each booking belongs to one event. |
| Users ↔ Events | M:N | M:N | A user can book many events, and an event can be booked by many users. The `bookings` table connects them and stores additional details such as ticket quantity, total price, and booking status. |

## ERD Diagram

The Entity Relationship Diagram shows the tables, columns, primary keys, foreign keys, and relationships.

[View EventHive ERD Diagram](https://drawsql.app/teams/miraz-dev/diagrams/eventhive)

## SQL Queries Explanation

The `queries.sql` file contains four SQL queries.

### Query 1 — Booking History

**Purpose:** Retrieve booking information with attendee and event details.

**Explanation:** Uses `INNER JOIN` to connect the `bookings`, `events`, and `users` tables. It returns the booking ID, attendee name, event ID and title, number of tickets, total price, and booking status. Results are sorted by booking ID in ascending order.

**Concepts used:** `INNER JOIN`, `ORDER BY`, column aliases.

### Query 2 — Events with No Booking History

**Purpose:** Find events that have never received a booking.

**Explanation:** Uses `NOT EXISTS` with a subquery to check whether a booking record exists for each event. An event is returned only when no matching booking record exists. This also means an event with only cancelled bookings is not treated as an event with no booking history.

**Concepts used:** `NOT EXISTS`, subquery, `ORDER BY`.

### Query 3 — Available Tech Events

**Purpose:** Find upcoming tech events that still have available seats.

**Explanation:** Filters events where the category is `tech`, available seats are greater than zero, and the event date meets the specified date condition. Results are sorted by event date and then event ID.

**Concepts used:** `WHERE`, `AND`, comparison operators, `ORDER BY`.

### Query 4 — Ticket Sales and Revenue

**Purpose:** Report events with more than two confirmed bookings, including booking count, tickets sold, and revenue.

**Explanation:** Uses `INNER JOIN` to connect bookings with events. It includes only confirmed bookings, groups records by event ID and title, and uses `HAVING` to keep events with more than two confirmed bookings. Aggregate functions calculate the number of confirmed bookings, total tickets sold, and revenue using ticket quantity multiplied by the event's ticket price. Results are sorted by revenue in descending order and event ID in ascending order.

**Concepts used:** `INNER JOIN`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT()`, `SUM()`, `ORDER BY`.

## Key Features

- Relational database design with three connected tables.
- Primary key and foreign key constraints.
- Unique email constraint for users.
- CHECK constraints to maintain valid roles, seat counts, ticket quantities, prices, and booking statuses.
- Default values for user role, booking status, and timestamps.
- Booking records retain their status, including cancelled bookings.
- PostgreSQL trigger function updates `updated_at` automatically when records are changed.
- Four SQL queries demonstrate joins, subqueries, filtering, grouping, and aggregate functions.

## Viva Video

[Watch EventHive Viva Video](https://drive.google.com/drive/folders/1jm6L1nQZttJIe-SQjlwki2NcyzkcVGe8?usp=drive_link)

## GitHub Repository

[View EventHive GitHub Repository](https://github.com/mirazul-dev/event-management-database)

---

**Technology:** PostgreSQL  
**Assignment:** Apollo Level 2 — B8A3  
**Project:** EventHive — Database Design & SQL Queries

## Conclusion

EventHive is a PostgreSQL-based event management database designed to manage users, events, and ticket bookings efficiently.

This project demonstrates practical knowledge of relational database design, primary and foreign keys, constraints, triggers, and SQL queries. It also provides a clear understanding of how users, events, and bookings are connected through database relationships.

The project helped strengthen my understanding of PostgreSQL and real-world database management.
