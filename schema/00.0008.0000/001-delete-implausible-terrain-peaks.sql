START TRANSACTION;

DELETE FROM peaks
WHERE altitude_source = 'Terrain'
  AND altitude_m > 8849;

COMMIT;
