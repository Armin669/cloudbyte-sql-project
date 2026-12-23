-- Repair: "berlin " (lower case, trailing space) so all Berlin customers hold "Berlin"
BEGIN;
UPDATE customers SET city = 'Berlin' WHERE city = 'berlin ';
COMMIT;

-- Repair: null resolved_minutes on closed tickets (filled with whole minutes from opened_at to closed_at)
BEGIN;
UPDATE tickets 
SET resolved_minutes = round(EXTRACT(EPOCH FROM (closed_at - opened_at)) / 60) 
WHERE closed_at IS NOT NULL 
  AND resolved_minutes IS NULL;
COMMIT;

-- Repair: closed_at earlier than opened_at on tickets (rebuilt from opened_at plus resolved_minutes)
BEGIN;
UPDATE tickets SET closed_at = opened_at + resolved_minutes * INTERVAL '1 minute' WHERE closed_at < opened_at;
COMMIT;

-- Repair: Acme GmbH listed twice in customers (copy 41 merged into 1)
BEGIN;
UPDATE instances SET customer_ref = 1 WHERE customer_ref = 41;
UPDATE invoices SET customer_ref = 1 WHERE customer_ref = 41;
UPDATE contacts SET customer_ref = 1 WHERE customer_ref = 41;
UPDATE tickets SET customer_ref = 1 WHERE customer_ref = 41;
UPDATE portal_hits SET customer_ref = 1 WHERE customer_ref = 41;
DELETE FROM customers WHERE customer_id = 41;
COMMIT;

-- Repair: five people loaded twice in contacts (portal hits moved to the row with more hits, duplicates deleted)
BEGIN;
UPDATE portal_hits SET contact_ref = 785 WHERE contact_ref = 786;
UPDATE portal_hits SET contact_ref = 714 WHERE contact_ref = 715;
UPDATE portal_hits SET contact_ref = 733 WHERE contact_ref = 734;
UPDATE portal_hits SET contact_ref = 760 WHERE contact_ref = 759;
UPDATE portal_hits SET contact_ref = 766 WHERE contact_ref = 767;
DELETE FROM contacts WHERE contact_id IN (786, 715, 734, 759, 767);
COMMIT;
