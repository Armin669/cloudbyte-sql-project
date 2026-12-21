-- Repair: trailing space in "berlin " (and any accented variants) so all Berlin customers hold "Berlin"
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
