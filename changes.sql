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
