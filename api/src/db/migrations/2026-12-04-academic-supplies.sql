-- Rename "Course Equipment" to "Academic Supplies".
-- Safe to run more than once; existing listings keep their category_id.

BEGIN;

DO $$
DECLARE
  legacy_id uuid;
  target_id uuid;
BEGIN
  SELECT category_id INTO legacy_id
    FROM categories
   WHERE slug = 'course-equipment';

  SELECT category_id INTO target_id
    FROM categories
   WHERE slug = 'academic-supplies';

  IF legacy_id IS NOT NULL AND target_id IS NULL THEN
    UPDATE categories
       SET name = 'Academic Supplies',
           slug = 'academic-supplies',
           description = 'Calculators, lab supplies, and other academic essentials',
           display_order = 4
     WHERE category_id = legacy_id;
  ELSIF legacy_id IS NOT NULL AND target_id IS NOT NULL THEN
    -- Both rows exist: keep the canonical one and re-point listings.
    UPDATE listings
       SET category_id = target_id
     WHERE category_id = legacy_id;

    DELETE FROM categories
     WHERE category_id = legacy_id;
  END IF;
END $$;

ALTER TABLE listings DROP CONSTRAINT IF EXISTS listings_item_type_chk;
ALTER TABLE listings DROP CONSTRAINT IF EXISTS listings_item_type_check;

UPDATE listings
   SET item_type = 'Academic Supplies'
 WHERE item_type = 'Equipment';

ALTER TABLE listings
  ADD CONSTRAINT listings_item_type_chk
  CHECK (item_type IN ('Uniform', 'Academic Supplies'));

COMMIT;
