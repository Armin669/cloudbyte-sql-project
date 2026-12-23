# CloudByte handover

The eleven tables of cloudbyte, one heading each, in the order schema.sql declares them: every column, what it holds, and the query that proved it. I hold half B, and map the three tables both halves share and my own four; the other half's four carry their heading and one line that names their half.

## staff

*12 rows.* `SELECT count(*) FROM staff;`

| column | what it holds | the query that proved it |
|--------|---------------|--------------------------|
| username | the staff member’s login name (alice, bob, carol, …) | SELECT username, department, started_on FROM staff ORDER BY username LIMIT 5; |
| department | Engineering, Marketing or Operations | SELECT department, count(*) FROM staff GROUP BY department ORDER BY department; |
| started_on | the date the person joined CloudByte | SELECT username, department, started_on FROM staff ORDER BY username LIMIT 5; |

## customers

*43 rows.* `SELECT count(*) FROM customers;`

| column | what it holds | the query that proved it |
|--------|---------------|--------------------------|
| customer_id | sequential number starting at 1 | SELECT customer_id, company_name FROM customers ORDER BY customer_id LIMIT 5; |
| company_name | the customer’s company name (Acme GmbH, Brandt Logistik, …) | SELECT customer_id, company_name FROM customers ORDER BY customer_id LIMIT 5; |
| city | city name; mostly German cities. Note: “Berlin” and “berlin” both appear | SELECT city, count(*) FROM customers GROUP BY city ORDER BY count(*) DESC LIMIT 10; |
| country | mostly DE (40). Also CH, SE, AT (1 each) | SELECT country, count(*) FROM customers GROUP BY country ORDER BY count(*) DESC; |
| signed_on | date the customer signed up, from 2023-01-17 to 2025-04-08 | SELECT min(signed_on), max(signed_on) FROM customers; |
| plan | one of three: basic (16), enterprise (9), standard (18) | SELECT plan, count(*) FROM customers GROUP BY plan ORDER BY plan; |
| status | active (38) or churned (5) | SELECT status, count(*) FROM customers GROUP BY status ORDER BY status; |

| contact_1_email | the customer's first email, filled on 41 of the 43 customers | SELECT count(*) FILTER (WHERE contact_1_email <> '') AS has_1, count(*) FILTER (WHERE contact_2_email <> '') AS has_2, count(*) FILTER (WHERE contact_3_email <> '') AS has_3 FROM customers; |
| contact_2_email | a second email, filled on 29 of the 43 | SELECT count(*) FILTER (WHERE contact_1_email <> '') AS has_1, count(*) FILTER (WHERE contact_2_email <> '') AS has_2, count(*) FILTER (WHERE contact_3_email <> '') AS has_3 FROM customers; |
| contact_3_email | a third email, filled on 2 of the 43. A fourth contact has nowhere to go: no column holds one, and finding a customer by email means searching all three columns | SELECT count(*) FILTER (WHERE contact_1_email <> '') AS has_1, count(*) FILTER (WHERE contact_2_email <> '') AS has_2, count(*) FILTER (WHERE contact_3_email <> '') AS has_3 FROM customers; |

## pricing

*5 rows.* `SELECT count(*) FROM pricing;`

| column | what it holds | the query that proved it |
|--------|---------------|--------------------------|
| instance_type | one of five instance sizes: cb.small, cb.medium, cb.large, cb.xlarge, cb.gpu | SELECT instance_type, rate_eur_hour FROM pricing ORDER BY rate_eur_hour; |
| rate_eur_hour | price in euros per hour for that instance type | SELECT instance_type, rate_eur_hour FROM pricing ORDER BY rate_eur_hour; |

## instances

*Half A's table: the other side maps it.*

## usage_daily

*Half A's table: the other side maps it.*

## invoices

*Half A's table: the other side maps it.*

## invoice_lines

*Half A's table: the other side maps it.*

## contacts

*87 rows.* `SELECT count(*) FROM contacts;`

| column | what it holds | the query that proved it |
|--------|---------------|--------------------------|
| contact_id | sequential number starting at 701 | SELECT contact_id, customer_ref, full_name, email, role FROM contacts ORDER BY contact_id LIMIT 5; |
| customer_ref | points to a customer_id in the customers table | SELECT contact_id, customer_ref, full_name, email, role FROM contacts ORDER BY contact_id LIMIT 5; |
| full_name | the contact person's name | SELECT contact_id, customer_ref, full_name, email, role FROM contacts ORDER BY contact_id LIMIT 5; |
| email | the contact's email address | SELECT contact_id, customer_ref, full_name, email, role FROM contacts ORDER BY contact_id LIMIT 5; |
| role | admin, billing or technical | SELECT role, count(*) FROM contacts GROUP BY role ORDER BY role; |

## tickets

*925 rows.* `SELECT count(*) FROM tickets;`

| column | what it holds | the query that proved it |
|--------|---------------|--------------------------|
| ticket_id | sequential number starting at 3001 | SELECT ticket_id, customer_ref, category, st_flag_2, opened_at, closed_at, resolved_minutes, assigned_to FROM tickets ORDER BY ticket_id LIMIT 5; |
| customer_ref | points to a customer_id in the customers table | SELECT ticket_id, customer_ref, category, st_flag_2, opened_at, closed_at, resolved_minutes, assigned_to FROM tickets ORDER BY ticket_id LIMIT 5; |
| category | the type of ticket (access, billing, network, performance, storage) | SELECT category, count(*) FROM tickets GROUP BY category ORDER BY category; |
| st_flag_2 | a number from 1 to 4 (roughly equal distribution) | SELECT st_flag_2, count(*) FROM tickets GROUP BY st_flag_2 ORDER BY st_flag_2; |
| opened_at | when the ticket was opened | SELECT ticket_id, customer_ref, category, st_flag_2, opened_at, closed_at, resolved_minutes, assigned_to FROM tickets ORDER BY ticket_id LIMIT 5; |
| closed_at | when the ticket was closed (71 tickets still open) | SELECT count(*) FROM tickets WHERE closed_at IS NULL; |
| resolved_minutes | how long it took to resolve (empty when still open) | SELECT ticket_id, customer_ref, category, st_flag_2, opened_at, closed_at, resolved_minutes, assigned_to FROM tickets ORDER BY ticket_id LIMIT 5; |
| assigned_to | the staff member handling the ticket | SELECT ticket_id, customer_ref, category, st_flag_2, opened_at, closed_at, resolved_minutes, assigned_to FROM tickets ORDER BY ticket_id LIMIT 5; |

| st_flag_2 | Not proved: appears to be a priority or severity tier (1 = shortest resolution, 4 = longest). Avg resolved_minutes: 126 (flag 1, n=190), 816 (flag 2, n=184), 3931 (flag 3, n=205), 9896 (flag 4, n=172). Ranges overlap, so no exact rule holds on every row. | SELECT st_flag_2, count(*) AS tickets, round(avg(resolved_minutes)) AS avg_minutes FROM tickets WHERE resolved_minutes IS NOT NULL GROUP BY st_flag_2 ORDER BY st_flag_2; |

## ticket_notes

*3,246 rows.* `SELECT count(*) FROM ticket_notes;`

| column    | what it holds                          | the query that proved it |
|-----------|----------------------------------------|--------------------------|
| note_id   | unique note identifier                 | SELECT note_id, ticket_id, author, note_at, body FROM ticket_notes ORDER BY note_id LIMIT 3; |
| ticket_id | the ticket this note belongs to        | SELECT note_id, ticket_id, author, note_at, body FROM ticket_notes ORDER BY note_id LIMIT 3; |
| author    | the staff member who wrote the note    | SELECT note_id, ticket_id, author, note_at, body FROM ticket_notes ORDER BY note_id LIMIT 3; |
| note_at   | when the note was written              | SELECT note_id, ticket_id, author, note_at, body FROM ticket_notes ORDER BY note_id LIMIT 3; |
| body      | the text of the note                   | SELECT note_id, ticket_id, author, note_at, body FROM ticket_notes ORDER BY note_id LIMIT 3; |

## portal_hits

*135877 rows.* `SELECT count(*) FROM portal_hits;`

| column | what it holds | the query that proved it |
|--------|---------------|--------------------------|
| hit_id | sequential number starting at 1 | SELECT hit_id, customer_ref, contact_ref, hit_at, path, status_code, duration_ms FROM portal_hits ORDER BY hit_id LIMIT 5; |
| customer_ref | points to a customer_id in the customers table | SELECT hit_id, customer_ref, contact_ref, hit_at, path, status_code, duration_ms FROM portal_hits ORDER BY hit_id LIMIT 5; |
| contact_ref | points to a contact_id in the contacts table | SELECT hit_id, customer_ref, contact_ref, hit_at, path, status_code, duration_ms FROM portal_hits ORDER BY hit_id LIMIT 5; |
| hit_at | when the page was visited | SELECT hit_id, customer_ref, contact_ref, hit_at, path, status_code, duration_ms FROM portal_hits ORDER BY hit_id LIMIT 5; |
| path | the page path that was visited | SELECT hit_id, customer_ref, contact_ref, hit_at, path, status_code, duration_ms FROM portal_hits ORDER BY hit_id LIMIT 5; |
| status_code | 200 (OK), 404 (not found) or 500 (server error) | SELECT status_code, count(*) FROM portal_hits GROUP BY status_code ORDER BY status_code; |
| duration_ms | how long the page took to load in milliseconds | SELECT hit_id, customer_ref, contact_ref, hit_at, path, status_code, duration_ms FROM portal_hits ORDER BY hit_id LIMIT 5; |

portal_hits has no rows after 2025-11-28 20:57:12, while tickets go until 2025-12-31 08:07:00. Found with SELECT max(hit_at) FROM portal_hits; SELECT max(opened_at) FROM tickets;

## Relationships

| relationship | rows with no match | the query that counted them |
|---|---|---|
| `contacts.customer_ref` → `customers.customer_id` | 0 | `SELECT count(*) AS bad_rows FROM contacts c LEFT JOIN customers cu ON c.customer_ref = cu.customer_id WHERE cu.customer_id IS NULL;` |
| `tickets.customer_ref` → `customers.customer_id` | 6 | `SELECT count(*) AS bad_rows FROM tickets t LEFT JOIN customers cu ON t.customer_ref = cu.customer_id WHERE cu.customer_id IS NULL;` |
| `ticket_notes.ticket_id` → `tickets.ticket_id` | 0 | `SELECT count(*) AS bad_rows FROM ticket_notes tn LEFT JOIN tickets t ON tn.ticket_id = t.ticket_id WHERE t.ticket_id IS NULL;` |
| `portal_hits.customer_ref` → `customers.customer_id` | 0 | `SELECT count(*) AS bad_rows FROM portal_hits ph LEFT JOIN customers cu ON ph.customer_ref = cu.customer_id WHERE cu.customer_id IS NULL;` |
| `portal_hits.contact_ref` → `contacts.contact_id` | 0 | `SELECT count(*) AS bad_rows FROM portal_hits ph LEFT JOIN contacts c ON ph.contact_ref = c.contact_id WHERE c.contact_id IS NULL;` |

```sql
ALTER TABLE tickets
ADD CONSTRAINT fk_tickets_customer
FOREIGN KEY (customer_ref) REFERENCES customers (customer_id);
```

```text
ERROR:  insert or update on table "tickets" violates foreign key constraint "fk_tickets_customer"
DETAIL:  Key (customer_ref)=(44) is not present in table "customers".
```

```sql
SELECT ticket_id, customer_ref
FROM tickets
WHERE customer_ref = 44;
```

```text
 ticket_id | customer_ref 
-----------+--------------
      3920 |           44
      3921 |           44
(2 rows)
```

## Corrections

| Fault | Finding query | Count | Check result |
|---|---|---|---|
| Trailing space in city value "berlin " (length 7) so it did not match "Berlin" | SELECT count(*) AS rows_to_fix FROM customers WHERE lower(btrim(city)) = 'berlin' AND city <> 'Berlin'; | 2 | 0 (after fix) |
| Null resolved_minutes on closed tickets (no duration calculated) | SELECT count(*) FROM tickets WHERE closed_at IS NOT NULL AND resolved_minutes IS NULL; | 103 | 0 (after fix) |
| Tickets that close before they open (closed_at earlier than opened_at) | SELECT count(*) AS rows_to_fix FROM tickets WHERE closed_at < opened_at; | 2 | 0 (after fix) |
| Acme GmbH listed twice in customers (ids 1 and 41). Copy 41 merged into 1. The DELETE removed the address anke@acmegmbh.example, which no other row holds | SELECT lower(btrim(company_name)) AS company, count(*) AS rows FROM customers GROUP BY lower(btrim(company_name)) HAVING count(*) > 1; | 1 | 0 (0 rows after fix) |
| Five people loaded twice in contacts (same customer_ref and full_name). Kept the row with more portal hits, moved the other row's hits to it, deleted ids 786, 715, 734, 759 and 767 | SELECT customer_ref, full_name, count(*) AS rows FROM contacts GROUP BY customer_ref, full_name HAVING count(*) > 1 ORDER BY customer_ref, full_name; | 5 | 0 (0 rows after fix) |
| Two test accounts in customers (42 zz_test_account and 43 TEST-Account), not real companies. Deleted with every row that belongs to them in the other eight tables | SELECT customer_id, company_name FROM customers WHERE company_name ILIKE '%test%' ORDER BY customer_id; | 2 | 0 (0 rows after fix) |
| Tickets whose customer_ref (44, 45 or 46) names no customer in customers. Deleted with their 23 ticket_notes rows | SELECT count(*) AS orphan_tickets FROM tickets t LEFT JOIN customers c ON c.customer_id = t.customer_ref WHERE c.customer_id IS NULL; | 6 | 0 (after fix) |

Run again on 2026-12-23, after all seven repairs: every finding query in this table found nothing.
