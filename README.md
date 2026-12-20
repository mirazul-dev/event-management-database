# EventHive — Event Management Database

## Overview

EventHive is a PostgreSQL-based event management database designed to manage users, events, and ticket bookings.

The database helps organizers manage events and allows attendees to book tickets. It also maintains booking history, tracks available seats, and supports reports for event bookings, ticket sales, and revenue.

## Database Tables

The database contains three tables:

### 1. Users

Stores account information for attendees and organizers.

- `id` — Primary Key
- `name` — User's name
- `email` — Unique email address
- `password` — Hashed password
- `role` — attendee or organizer
- `created_at` — Account creation timestamp
- `updated_at` — Last update timestamp

### 2. Events

Stores event information and connects each event to its organizer.

- `id` — Primary Key
- `title` — Event title
- `description` — Event description
- `category` — Event category
- `date` — Event date and time
- `location` — Event location
- `total_seats` — Total event capacity
- `available_seats` — Remaining available seats
- `price` — Price per ticket
- `organizer_id` — Foreign Key referencing `users(id)`
- `created_at` — Event creation timestamp
- `updated_at` — Last update timestamp

### 3. Bookings

Stores ticket booking information and maintains booking history.

- `id` — Primary Key
- `event_id` — Foreign Key referencing `events(id)`
- `attendee_id` — Foreign Key referencing `users(id)`
- `tickets_booked` — Number of tickets booked
- `total_price` — Original booking total
- `status` — confirmed or cancelled
- `created_at` — Booking creation timestamp
- `updated_at` — Last update timestamp

## Table Relationships

The database uses the following relationships:

1. **Users and Events (One-to-Many):** One organizer can create multiple events, but each event belongs to one organizer.

2. **Users and Bookings (One-to-Many):** One user can make multiple bookings, but each booking belongs to one user.

3. **Events and Bookings (One-to-Many):** One event can have multiple bookings, but each booking belongs to one event.

The Many-to-Many relationship between users and events is represented through the bookings table.

## Business Rules

- User email addresses must be unique.
- User roles are limited to `attendee` and `organizer`.
- Event capacity must be greater than zero.
- Available seats must remain between zero and total capacity.
- Ticket prices cannot be negative.
- Each booking must contain at least one ticket.
- Booking status can only be `confirmed` or `cancelled`.
- Confirmed bookings reduce available seats.
- Cancelled bookings restore available seats while remaining in booking history.
- Booking totals preserve the original price at the time of booking.
- All three tables automatically maintain `created_at` and `updated_at` timestamps.
- Database triggers automatically refresh `updated_at` whenever a row is updated.

## SQL Queries

The `queries.sql` file contains four PostgreSQL queries:

1. **Booking History:** Retrieves booking information using INNER JOIN across all three tables.
2. **Events with No Booking History:** Finds events that have never received a booking using NOT EXISTS.
3. **Available Tech Events:** Filters upcoming tech events with available seats.
4. **Ticket Sales and Revenue:** Calculates confirmed bookings, tickets sold, and revenue using GROUP BY, HAVING, COUNT, and SUM.

## GitHub Repository

[View EventHive GitHub Repository](https://github.com/mirazul-dev/event-management-database)

## ERD Diagram

[View EventHive ERD Diagram](https://drawsql.app/teams/miraz-dev/diagrams/eventhive)

## Viva Video

[Watch EventHive Viva Video](https://drive.google.com/drive/folders/1jm6L1nQZttJIe-SQjlwki2NcyzkcVGe8?usp=drive_link)

---

**Technology:** PostgreSQL  
**Assignment:** Apollo Level 2 — B8A3  
**Project:** EventHive — Database Design & SQL Queries
