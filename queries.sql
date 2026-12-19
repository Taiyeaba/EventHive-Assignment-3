-- EventHive · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings

-- Query 1: Booking History
-- Shows all bookings with the user name and event details.
-- Cancelled bookings are also included.
-- Results are sorted by booking ID in ascending order.
SELECT
    b.id AS booking_id,
    u.name AS attendee_name,
    e.id AS event_id,
    e.title AS event_title,
    b.tickets_booked AS tickets_booked,
    b.total_price AS total_price,
    b.status AS status
FROM bookings AS b
INNER JOIN users AS u ON u.id = b.attendee_id
INNER JOIN events AS e ON e.id = b.event_id
ORDER BY b.id ASC;

-- Query 2: Events with No Bookings
-- Shows events that have no bookings.
-- Cancelled bookings are also counted as booking history.
-- Results are sorted by event ID.
SELECT
    e.id AS event_id,
    e.title AS title,
    e.category AS category
FROM events AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings AS b
    WHERE b.event_id = e.id
)
ORDER BY e.id ASC;

-- Query 3: Available Tech Events
-- Shows tech events that still have available seats.
-- Only events starting from 1 February 2027 at 9 AM are included.
-- Results are sorted by event date and ID.
SELECT
    e.id AS event_id,
    e.title AS title,
    e.available_seats AS available_seats,
    e.price AS price
FROM events AS e
WHERE e.category = 'tech'
  AND e.available_seats > 0
  AND e.date >= '2027-02-01 09:00:00+06'
ORDER BY e.date ASC, e.id ASC;

-- Query 4: Ticket Sales and Revenue
-- Shows ticket sales and total revenue for each event.
-- Only confirmed bookings are counted.
-- Events with more than two confirmed bookings are included.
-- Events with the same title are shown separately.
-- Results are sorted by revenue from highest to lowest.
SELECT
    e.id AS event_id,
    e.title AS title,
    COUNT(b.id) AS confirmed_bookings,
    SUM(b.tickets_booked) AS tickets_sold,
    SUM(b.total_price) AS revenue
FROM events AS e
INNER JOIN bookings AS b ON b.event_id = e.id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(b.id) > 2
ORDER BY revenue DESC, e.id ASC;
