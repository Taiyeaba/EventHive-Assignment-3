# EventHive Database Design & SQL Queries

## Project Overview
EventHive is a simple PostgreSQL database project for an event booking platform.
It keeps track of users, events, and ticket bookings. Using this database, we can check which events have never been booked, which tech events still have seats left, and how much money popular events made from confirmed bookings.

I built this project to practice database design (ERD, primary keys, foreign keys, and table rules) and four SQL queries using `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, and `SUM`.

---

## Rules & Design Notes
- There are three tables: `users`, `events`, and `bookings`.
- Both `attendee` and `organizer` can book tickets, but an organizer cannot book their own event.
- Two different events can have the same title, so `title` is not unique.
- A user can book the same event more than once, so `(event_id, attendee_id)` is not unique.
- Passwords are stored as hashes, not plain text.
- `role` can only be `attendee` or `organizer`, and `status` can only be `confirmed` or `cancelled`.
- `total_seats` must be more than 0. When a new event is created, `available_seats` starts equal to `total_seats` and always stays between 0 and `total_seats`.
- `price` and `total_price` use two decimal places and cannot be negative.
- `total_price` is saved when the booking is made (`tickets_booked * price`). If the event price changes later, old bookings keep their old total.
- When a booking is cancelled, the row stays in the table with status `cancelled`, the seats are added back, and it is not counted in ticket sales or revenue.
- Every table has an auto-generated `id` as primary key, plus `created_at` and `updated_at` timestamps. `updated_at` changes whenever a row is updated.
- Short aliases (`u`, `e`, `b`) are used in the queries to keep them simple and easy to read.

---

## Tables

### `users`
Stores user accounts (both attendees and organizers).

- `id` (INT, PK, auto-generated)
- `name` (VARCHAR, required)
- `email` (VARCHAR, required, unique)
- `password` (TEXT, required, hashed)
- `role` (VARCHAR, required, default `attendee`, allowed: `attendee` or `organizer`)
- `created_at` (TIMESTAMPTZ, required, default `CURRENT_TIMESTAMP`)
- `updated_at` (TIMESTAMPTZ, required, default `CURRENT_TIMESTAMP`)

---

### `events`
Stores all events created by organizers.

- `id` (INT, PK, auto-generated)
- `title` (VARCHAR, required, can repeat)
- `description` (TEXT, required)
- `category` (VARCHAR, required)
- `date` (TIMESTAMPTZ, required)
- `location` (VARCHAR, required)
- `total_seats` (INT, required, more than 0)
- `available_seats` (INT, required, between 0 and `total_seats`)
- `price` (NUMERIC(10, 2), required, 0 or more)
- `organizer_id` (INT, required, FK referencing `users(id)`)
- `created_at` (TIMESTAMPTZ, required, default `CURRENT_TIMESTAMP`)
- `updated_at` (TIMESTAMPTZ, required, default `CURRENT_TIMESTAMP`)

---

### `bookings`
Stores every booking made for an event.

- `id` (INT, PK, auto-generated)
- `event_id` (INT, required, FK referencing `events(id)`)
- `attendee_id` (INT, required, FK referencing `users(id)`)
- `tickets_booked` (INT, required, at least 1)
- `total_price` (NUMERIC(10, 2), required, 0 or more, saved at booking time)
- `status` (VARCHAR, required, default `confirmed`, allowed: `confirmed` or `cancelled`)
- `created_at` (TIMESTAMPTZ, required, default `CURRENT_TIMESTAMP`)
- `updated_at` (TIMESTAMPTZ, required, default `CURRENT_TIMESTAMP`)

---

## Table Relationships

| Relationship | Forward | Reverse | Simple Meaning |
|---|:---:|:---:|---|
| User organizes events (`users.id` -> `events.organizer_id`) | 1:N | N:1 | One organizer can create many events. Each event has one organizer. |
| User makes bookings (`users.id` -> `bookings.attendee_id`) | 1:N | N:1 | One user can make many bookings. Each booking belongs to one user. |
| Event receives bookings (`events.id` -> `bookings.event_id`) | 1:N | N:1 | One event can have many bookings. Each booking is for one event. |
| Attendance (`users` <-> `events` through `bookings`) | M:N | M:N | A user can join many events, and an event can have many attendees. This works through the `bookings` table. The organizer link is separate. |

---

## ERD
[EventHive ERD on DrawSQL](https://drawsql.app/teams/taiyeaba-shams/diagrams/eventhive)

---

## Query Explanations (`queries.sql`)

All four queries are in `queries.sql`, in order, with `-- Query 1` to `-- Query 4` comments.

### Query 1: Booking History (`INNER JOIN`)
Shows every booking with the attendee's name, event ID, event title, tickets booked, original total price, and status.

I joined `bookings` with `users` (using `attendee_id`) and with `events` (using `event_id`) through `INNER JOIN`. There is no `WHERE` condition, so cancelled bookings show up too. Results are sorted by booking ID from lowest to highest.

### Query 2: Events With No Booking History (`NOT EXISTS`)
Finds events that have never been booked at all.

For each event, the subquery looks for any matching row in `bookings`. `NOT EXISTS` keeps the event only if nothing is found. So if an event had a booking that was cancelled later, it still counts as booked and does not appear here. Results are sorted by event ID ascending.

### Query 3: Available Tech Events (`WHERE`, `AND`, `ORDER BY`)
Lists `tech` events that still have at least 1 seat left and start on or after `2027-02-01 09:00:00+06` (Dhaka time).

I used `WHERE` with `AND` to check all three conditions together: category is `tech`, `available_seats > 0`, and date is on or after the given cutoff time. Results are sorted by event date first, then event ID.

### Query 4: Ticket Sales and Revenue (`WHERE`, `GROUP BY`, `HAVING`, `COUNT`, `SUM`)
Shows only events with more than 2 confirmed bookings, along with how many confirmed bookings they have, total tickets sold, and total confirmed revenue.

First, `WHERE b.status = 'confirmed'` drops cancelled bookings before grouping. Then `GROUP BY e.id, e.title` groups each event separately (so two events with the same title do not get mixed together). `COUNT(b.id)` counts the bookings, `SUM(b.tickets_booked)` adds up the tickets, and `SUM(b.total_price)` adds up the revenue. `HAVING COUNT(b.id) > 2` keeps only events with more than 2 confirmed bookings. Finally, it sorts by highest revenue first, and smaller event ID first if two events tie.

---

## Viva Video
[EventHive Viva Video] (https://drive.google.com/file/d/1BlpwFS6wjDfXXbb9iK_ExxbUWOyz9htO/view?usp=sharing).

---

## Conclusion
This project helped me understand how tables connect using primary keys and foreign keys, and how to write practical SQL queries with joins, subqueries, filters, and grouping.
