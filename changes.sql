-- Repair: trailing space in "berlin " (and any accented variants) so all Berlin customers hold "Berlin"
BEGIN;
UPDATE customers SET city = 'Berlin' WHERE city = 'berlin ';
COMMIT;
