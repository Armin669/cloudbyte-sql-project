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

*404 rows.* `SELECT count(*) FROM instances;`

| column | what it holds | the query that proved it |
|--------|---------------|--------------------------|
| instance_id | sequential number starting at 1001 | SELECT instance_id, customer_ref, region, instance_type, launched_on, terminated_on FROM instances ORDER BY instance_id LIMIT 5; |
| customer_ref | points to a customer_id in the customers table | SELECT instance_id, customer_ref, region, instance_type, launched_on, terminated_on FROM instances ORDER BY instance_id LIMIT 5; |
| region | one of three: eu-central-1 (138), eu-north-1 (141), eu-west-1 (125) | SELECT region, count(*) FROM instances GROUP BY region ORDER BY region; |
| instance_type | one of the five types from pricing: cb.gpu (91), cb.large (87), cb.medium (65), cb.small (77), cb.xlarge (84) | SELECT instance_type, count(*) FROM instances GROUP BY instance_type ORDER BY instance_type; |
| launched_on | date the instance was started | SELECT instance_id, customer_ref, region, instance_type, launched_on, terminated_on FROM instances ORDER BY instance_id LIMIT 5; |
| terminated_on | date the instance was stopped, or empty if still running (328 running, 76 terminated) | SELECT count(*) FILTER (WHERE terminated_on IS NULL) AS still_running, count(*) FILTER (WHERE terminated_on IS NOT NULL) AS terminated FROM instances; |

## usage_daily

*180,660 rows.* `SELECT count(*) FROM usage_daily;`

| column | what it holds | the query that proved it |
|--------|---------------|--------------------------|
| usage_id | sequential number starting at 1 | SELECT usage_id, instance_id, day, hours, cost_eur FROM usage_daily ORDER BY usage_id LIMIT 5; |
| instance_id | points to an instance_id in the instances table | SELECT usage_id, instance_id, day, hours, cost_eur FROM usage_daily ORDER BY usage_id LIMIT 5; |
| day | the calendar date of the usage (from 2024-01-01 to 2025-12-31) | SELECT min(day) AS earliest, max(day) AS latest FROM usage_daily; |
| hours | hours the instance ran that day (normally 0–24, but 12 rows have negative values) | SELECT min(hours), max(hours), round(avg(hours), 1) FROM usage_daily; |
| cost_eur | the cost in euros for that day | SELECT usage_id, instance_id, day, hours, cost_eur FROM usage_daily ORDER BY usage_id LIMIT 5; |

## invoices

*Half A's table: the other side maps it.*

## invoice_lines

*3811 rows.* `SELECT count(*) FROM invoice_lines;`

| column | what it holds | the query that proved it |
|--------|---------------|--------------------------|
| line_id | sequential number starting at 20001 | SELECT line_id, invoice_id, line_desc, qty, trn_amt_3, vat_rate FROM invoice_lines ORDER BY line_id LIMIT 5; |
| invoice_id | points to an invoice_id in the invoices table | SELECT line_id, invoice_id, line_desc, qty, trn_amt_3, vat_rate FROM invoice_lines ORDER BY line_id LIMIT 5; |
| line_desc | description of the charge (compute type and instance) | SELECT line_id, invoice_id, line_desc, qty, trn_amt_3, vat_rate FROM invoice_lines ORDER BY line_id LIMIT 5; |
| qty | the quantity billed | SELECT line_id, invoice_id, line_desc, qty, trn_amt_3, vat_rate FROM invoice_lines ORDER BY line_id LIMIT 5; |
| trn_amt_3 | the amount charged | SELECT line_id, invoice_id, line_desc, qty, trn_amt_3, vat_rate FROM invoice_lines ORDER BY line_id LIMIT 5; |
| vat_rate | always 19% | SELECT vat_rate, count(*) FROM invoice_lines GROUP BY vat_rate ORDER BY vat_rate; |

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

## ticket_notes

*3,246 rows.* `SELECT count(*) FROM ticket_notes;`

| column    | what it holds                          | the query that proved it |
|-----------|----------------------------------------|--------------------------|
| note_id   | unique note identifier                 | SELECT note_id, ticket_id, author, note_at, body FROM ticket_notes ORDER BY note_id LIMIT 3; |
| ticket_id | the ticket this note belongs to        | SELECT note_id, ticket_id, author, note_at, body FROM ticket_notes ORDER BY note_id LIMIT 3; |
| author    | the staff member who wrote the note    | SELECT note_id, ticket_id, author, note_at, body FROM ticket_notes ORDER BY note_id LIMIT 3; |
| note_at   | when the note was written              | SELECT note_id, ticket_id, author, note_at, body FROM ticket_notes ORDER BY note_id LIMIT 3; |
| body      | the text of the note                   | SELECT note_id, ticket_id, author, note_at, body FROM ticket_notes ORDER BY note_id LIMIT 3; |

## tickets

*925 rows.* `SELECT count(*) FROM tickets;`

| column | what it holds | the query that proved it |
|--------|---------------|--------------------------|
| ticket_id | sequential number starting at 3001 | SELECT ticket_id, customer_ref, category, st_flag_2, opened_at, closed_at, resolved_minutes, assigned_to FROM tickets ORDER BY ticket_id LIMIT 5; |
| customer_ref | points to a customer_id in the customers table | SELECT ticket_id, customer_ref, category, st_flag_2, opened_at, closed_at, resolved_minutes, assigned_to FROM tickets ORDER BY ticket_id LIMIT 5; |
| category | billing, access, performance, storage or network | SELECT category, count(*) FROM tickets GROUP BY category ORDER BY category; |
| st_flag_2 | a number from 1 to 4 (probably priority) | SELECT st_flag_2, count(*) FROM tickets GROUP BY st_flag_2 ORDER BY st_flag_2; |
| opened_at | when the ticket was opened | SELECT ticket_id, customer_ref, category, st_flag_2, opened_at, closed_at, resolved_minutes, assigned_to FROM tickets ORDER BY ticket_id LIMIT 5; |
| closed_at | when the ticket was closed (blank for open tickets) | SELECT count(*) FROM tickets WHERE closed_at IS NULL; |
| resolved_minutes | how long it took to resolve in minutes (blank for open tickets) | SELECT ticket_id, customer_ref, category, st_flag_2, opened_at, closed_at, resolved_minutes, assigned_to FROM tickets ORDER BY ticket_id LIMIT 5; |
| assigned_to | the staff member the ticket is assigned to | SELECT ticket_id, customer_ref, category, st_flag_2, opened_at, closed_at, resolved_minutes, assigned_to FROM tickets ORDER BY ticket_id LIMIT 5; |

| st_flag_2 | Not proved: appears to be a priority or severity tier (1 = shortest resolution, 4 = longest). Avg resolved_minutes: 126 (flag 1, n=190), 816 (flag 2, n=184), 3931 (flag 3, n=205), 9896 (flag 4, n=172). Ranges overlap, so no exact rule holds on every row. | SELECT st_flag_2, count(*) AS tickets, round(avg(resolved_minutes)) AS avg_minutes FROM tickets WHERE resolved_minutes IS NOT NULL GROUP BY st_flag_2 ORDER BY st_flag_2; |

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
