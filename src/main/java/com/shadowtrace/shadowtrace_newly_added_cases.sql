USE shadowtrace_db;

-- Each detective can keep one private note for each case.
CREATE TABLE IF NOT EXISTS detective_case_notes (
    note_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    case_id INT NOT NULL,
    note_text TEXT NOT NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_detective_case_notes_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_detective_case_notes_case
        FOREIGN KEY (case_id) REFERENCES cases(case_id) ON DELETE CASCADE,
    UNIQUE KEY uq_detective_case_note (user_id, case_id)
);

-- Add the active flag once. This check makes the case script safe to rerun.
SET @active_column_exists = (
    SELECT COUNT(*)
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'cases'
      AND COLUMN_NAME = 'is_active'
);
SET @active_column_sql = IF(
    @active_column_exists = 0,
    'ALTER TABLE cases ADD COLUMN is_active BOOLEAN NOT NULL DEFAULT TRUE',
    'SELECT ''is_active column already exists'''
);
PREPARE active_column_statement FROM @active_column_sql;
EXECUTE active_column_statement;
DEALLOCATE PREPARE active_column_statement;

-- Add four complete mystery cases to the currently selected ShadowTrace database.

-- Safe to run more than once: case titles, suspect names, and clue titles are checked before insertion.
START TRANSACTION;

INSERT INTO cases (title, description, difficulty, status, correct_answer)
SELECT 'The Vanishing Violin', 'A rare violin vanished from a locked rehearsal room shortly before a concert. The room was unlocked only for the conductor, the instrument technician, and the lead violinist.', 'EASY', 'OPEN', 'Mara Chen'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title = 'The Vanishing Violin');

SET @case_id = (SELECT case_id FROM cases WHERE title = 'The Vanishing Violin' ORDER BY case_id LIMIT 1);
INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, d.name, d.age, d.occupation, d.description, d.is_guilty FROM (
  SELECT 'Mara Chen' name, 34 age, 'Lead violinist' occupation, 'She knew the instrument case and had a solo scheduled.' description, 1 is_guilty UNION ALL
  SELECT 'Owen Price', 46, 'Conductor', 'He was on stage reviewing the program during the final check.', 0 UNION ALL
  SELECT 'Lila Gomez', 29, 'Instrument technician', 'She had legitimate access while tuning the violin earlier that day.', 0
) d WHERE NOT EXISTS (SELECT 1 FROM suspects s WHERE s.case_id=@case_id AND s.name=d.name);

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden)
SELECT @case_id, d.title, d.description, d.is_hidden FROM (
  SELECT 'Rosin on the latch' title, 'Fresh violin rosin was found on the inside latch, though the technician had wiped it clean after tuning.' description, 0 is_hidden UNION ALL
  SELECT 'Solo marked in pencil', 'The lead violinist''s part has a pencilled note: "take the old one before the encore."', 0 UNION ALL
  SELECT 'Case weight', 'The instrument case weighed less when it was returned than when it was logged in.', 0
) d WHERE NOT EXISTS (SELECT 1 FROM clues c WHERE c.case_id=@case_id AND c.clue_title=d.title);

INSERT INTO cases (title, description, difficulty, status, correct_answer)
SELECT 'The Lighthouse Signal', 'During a storm, the harbor lighthouse sent an unauthorized signal that diverted a cargo vessel. The signal room was locked, and three staff members had access to the service corridor.', 'MEDIUM', 'OPEN', 'Elias Ward'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title = 'The Lighthouse Signal');

SET @case_id = (SELECT case_id FROM cases WHERE title = 'The Lighthouse Signal' ORDER BY case_id LIMIT 1);


INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, d.name, d.age, d.occupation, d.description, d.is_guilty FROM (
  SELECT 'Elias Ward' name, 51 age, 'Harbor radio operator' occupation, 'He had access to the signal controls and knew the vessel route.' description, 1 is_guilty UNION ALL
  SELECT 'Nina Patel', 38, 'Lighthouse keeper', 'She was repairing the generator in the lower room.', 0 UNION ALL
  SELECT 'Tom Bell', 27, 'Dock messenger', 'He delivered a maintenance note shortly before the signal.', 0
) d WHERE NOT EXISTS (SELECT 1 FROM suspects s WHERE s.case_id=@case_id AND s.name=d.name);


INSERT INTO clues (case_id, clue_title, clue_description, is_hidden)
SELECT @case_id, d.title, d.description, d.is_hidden FROM (
  SELECT 'Dry control panel' title, 'The signal lever was dry despite rainwater on the corridor floor; someone used the indoor access route.' description, 0 is_hidden UNION ALL
  SELECT 'Copied route chart', 'A torn copy of the cargo vessel route was found in the radio operator''s desk.', 0 UNION ALL
  SELECT 'Generator log', 'The keeper''s repair log confirms the generator room was occupied during the signal.', 0
) d WHERE NOT EXISTS (SELECT 1 FROM clues c WHERE c.case_id=@case_id AND c.clue_title=d.title);

INSERT INTO cases (title, description, difficulty, status, correct_answer)
SELECT 'The Museum After Midnight', 'A priceless bronze compass disappeared from a display after the museum closed. No alarm was triggered, and only the curator, a guard, and a restoration apprentice remained inside.', 'MEDIUM', 'OPEN', 'Noah Reed'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title = 'The Museum After Midnight');


SET @case_id = (SELECT case_id FROM cases WHERE title = 'The Museum After Midnight' ORDER BY case_id LIMIT 1);
INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, d.name, d.age, d.occupation, d.description, d.is_guilty FROM (
  SELECT 'Noah Reed' name, 24 age, 'Restoration apprentice' occupation, 'He had handled the compass during a scheduled cleaning and knew the display mechanism.' description, 1 is_guilty UNION ALL
  SELECT 'Ada Brooks', 57, 'Museum curator', 'She held the display keys and was preparing the next exhibition.', 0 UNION ALL
  SELECT 'Victor Hale', 42, 'Night guard', 'He monitored the galleries and reported no alarm activity.', 0
) d WHERE NOT EXISTS (SELECT 1 FROM suspects s WHERE s.case_id=@case_id AND s.name=d.name);


INSERT INTO clues (case_id, clue_title, clue_description, is_hidden)
SELECT @case_id, d.title, d.description, d.is_hidden FROM (
  SELECT 'Wax on the hinge' title, 'A small amount of fresh conservation wax was left on the display hinge.' description, 0 is_hidden UNION ALL
  SELECT 'Unsigned cleaning card', 'The cleaning card is unsigned, but its handwriting matches the apprentice''s workshop notes.', 0 UNION ALL
  SELECT 'Silent alarm test', 'The alarm was briefly disabled using the maintenance procedure known to restoration staff.', 0
) d WHERE NOT EXISTS (SELECT 1 FROM clues c WHERE c.case_id=@case_id AND c.clue_title=d.title);

INSERT INTO cases (title, description, difficulty, status, correct_answer)
SELECT 'The Midnight Train Ledger', 'A railway payroll ledger disappeared from a locked station office during the midnight shift. It contained records that could expose a long-running payment fraud.', 'HARD', 'OPEN', 'Clara Voss'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title = 'The Midnight Train Ledger');

SET @case_id = (SELECT case_id FROM cases WHERE title = 'The Midnight Train Ledger' ORDER BY case_id LIMIT 1);
INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, d.name, d.age, d.occupation, d.description, d.is_guilty FROM (
  SELECT 'Clara Voss' name, 44 age, 'Payroll clerk' occupation, 'She prepared the ledger and could alter the payroll entries.' description, 1 is_guilty UNION ALL
  SELECT 'Peter Shaw', 36, 'Station master', 'He held the office master key and was checking the platform schedule.', 0 UNION ALL
  SELECT 'Imani Cole', 31, 'Night cleaner', 'She cleaned the corridor but says she never entered the office.', 0
) d WHERE NOT EXISTS (SELECT 1 FROM suspects s WHERE s.case_id=@case_id AND s.name=d.name);

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden)
SELECT @case_id, d.title, d.description, d.is_hidden FROM (
  SELECT 'Carbon-paper stain' title, 'Blue carbon residue on the clerk''s cuff matches the ledger sheets, which were handled after the office was supposedly locked.' description, 0 is_hidden UNION ALL
  SELECT 'Key register', 'The master key remained signed in with the station master throughout the shift.', 0 UNION ALL
  SELECT 'Altered totals', 'The ledger''s final page contains corrections in the same narrow handwriting as the payroll clerk''s notes.', 0
) d WHERE NOT EXISTS (SELECT 1 FROM clues c WHERE c.case_id=@case_id AND c.clue_title=d.title);

COMMIT;

-- Run once after shadowtrace_evaluation_features.sql.

-- Cases 8, 9, and 10 remain active, so the complete catalog is available.
START TRANSACTION;

UPDATE cases
SET is_active = TRUE
WHERE case_id IN (8, 9, 10)
  AND title IN ('the unknown', 'helloo', 'hello');

-- 1. The Clockmaker's Last Chime
INSERT INTO cases (title, description, difficulty, status, correct_answer, category)
SELECT 'The Clockmaker''s Last Chime',
       'A rare pocket watch disappeared from a repair shop during its noon chime. The front door stayed locked, and three people were inside.',
       'EASY', 'OPEN', 'Lyle Mercer', 'THEFT'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title = 'The Clockmaker''s Last Chime');

SET @case_id = (SELECT case_id FROM cases WHERE title = 'The Clockmaker''s Last Chime' ORDER BY case_id LIMIT 1);
INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Lyle Mercer', 22, 'Clock repair apprentice', 'He was alone at the workbench when the noon chime sounded.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Lyle Mercer');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Ada Finch', 48, 'Shop owner', 'She had the only key to the locked display cabinet.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Ada Finch');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Mina Cole', 35, 'Customer', 'She was waiting for a repair and says she never left the front room.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Mina Cole');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Fresh brass dust', 'Brass filings on Lyle''s sleeve match the freshly cut cabinet key.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Fresh brass dust');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Stopped wall clock', 'The wall clock was stopped at noon, though the shop bell had already chimed.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Stopped wall clock');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Cabinet scratch', 'A thin new scratch appears beside the cabinet lock.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Cabinet scratch');

-- 2. The Blue Lantern Ledger
INSERT INTO cases (title, description, difficulty, status, correct_answer, category)
SELECT 'The Blue Lantern Ledger',
       'A harbor supply ledger lists several deliveries that never arrived. The missing crates were recorded on a foggy night when the blue warning lantern was lit.',
       'MEDIUM', 'OPEN', 'Mira Sol', 'FRAUD'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title = 'The Blue Lantern Ledger');

SET @case_id = (SELECT case_id FROM cases WHERE title = 'The Blue Lantern Ledger' ORDER BY case_id LIMIT 1);

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Mira Sol', 39, 'Harbor bookkeeper', 'She entered the delivery totals and kept the duplicate ledger.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Mira Sol');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Jonas Reed', 52, 'Dock supervisor', 'He signed for the deliveries but says the crates never reached his dock.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Jonas Reed');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Pavel North', 28, 'Lantern keeper', 'He lit the blue warning lantern during the fog.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Pavel North');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Duplicate totals', 'The duplicate ledger has different totals in Mira''s handwriting.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Duplicate totals');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Empty loading bay', 'The loading bay was empty when the dock supervisor signed the receipt.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Empty loading bay');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Ink under the blotter', 'A discarded tally beneath the bookkeeper''s blotter matches the missing crate numbers.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Ink under the blotter');

-- 3. The Orchard Cipher
INSERT INTO cases (title, description, difficulty, status, correct_answer, category)
SELECT 'The Orchard Cipher',
       'A coded planting map vanished from the town orchard before the annual seed exchange. The map marked the location of several rare apple trees.',
       'EASY', 'OPEN', 'Rowan Pike', 'MYSTERY'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title = 'The Orchard Cipher');

SET @case_id = (SELECT case_id FROM cases WHERE title = 'The Orchard Cipher' ORDER BY case_id LIMIT 1);

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Rowan Pike', 31, 'Orchard keeper', 'He maintained the trees and knew the old cipher used on the map.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Rowan Pike');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Tess Bloom', 44, 'Seed collector', 'She wanted to trade for cuttings from the rare trees.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Tess Bloom');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Eli Moss', 19, 'Volunteer', 'He delivered labels to the tool shed that morning.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Eli Moss');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Reversed labels', 'The labels on Rowan''s tools use the same reversed symbols as the cipher.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Reversed labels');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Fresh soil', 'A patch of fresh soil lies beneath the map cabinet.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Fresh soil');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Marked gloves', 'A pair of gloves in Rowan''s shed has ink matching the map marks.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Marked gloves');

-- 4. The Silent Gallery
INSERT INTO cases (title, description, difficulty, status, correct_answer, category)
SELECT 'The Silent Gallery',
       'A small landscape painting was replaced with a convincing copy during a quiet afternoon at the town gallery. No alarms were triggered.',
       'MEDIUM', 'OPEN', 'Elise Ward', 'THEFT'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title = 'The Silent Gallery');

SET @case_id = (SELECT case_id FROM cases WHERE title = 'The Silent Gallery' ORDER BY case_id LIMIT 1);
INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Elise Ward', 36, 'Art restorer', 'She handled the painting while preparing its frame for display.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Elise Ward');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Marco Bell', 50, 'Gallery curator', 'He held the gallery keys and selected the display schedule.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Marco Bell');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'June Park', 24, 'Gallery guide', 'She led a tour past the painting shortly before it was noticed.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='June Park');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Matching varnish', 'Fresh varnish on Elise''s work cloth matches the copy, not the original painting.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Matching varnish');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Tour schedule', 'The guide''s tour passed the gallery at the time the copy was placed.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Tour schedule');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Frame measurements', 'The copy has the exact backing measurements noted on the restorer''s worksheet.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Frame measurements');

-- 5. The Snowbound Broadcast
INSERT INTO cases (title, description, difficulty, status, correct_answer, category)
SELECT 'The Snowbound Broadcast',
       'A mountain station broadcast a false all-clear during a snowstorm, delaying a supply convoy. The transmission came from inside the locked radio room.',
       'HARD', 'OPEN', 'Grant Hale', 'SABOTAGE'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title = 'The Snowbound Broadcast');

SET @case_id = (SELECT case_id FROM cases WHERE title = 'The Snowbound Broadcast' ORDER BY case_id LIMIT 1);

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Grant Hale', 47, 'Radio operator', 'He recorded the shift log and knew how to replay a stored message.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Grant Hale');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Nora Vale', 33, 'Weather observer', 'She supplied the storm readings used in the broadcast.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Nora Vale');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Ben Frost', 29, 'Station mechanic', 'He repaired the generator near the radio room.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Ben Frost');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Replay switch', 'The replay switch is worn and was recently used to send a stored recording.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Replay switch');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Weather notebook', 'The observer''s notes correctly predicted the storm would continue.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Weather notebook');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Shift log correction', 'A correction in Grant''s shift log was written after the false all-clear.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Shift log correction');

-- 6. The Glasshouse Alibi

INSERT INTO cases (title, description, difficulty, status, correct_answer, category)
SELECT 'The Glasshouse Alibi',
       'A rare orchid vanished from a locked glasshouse during a public tour. A broken sprinkler left the center aisle wet, but the plant was taken without disturbing the water.',
       'MEDIUM', 'OPEN', 'Niko Vale', 'THEFT'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title = 'The Glasshouse Alibi');

SET @case_id = (SELECT case_id FROM cases WHERE title = 'The Glasshouse Alibi' ORDER BY case_id LIMIT 1);

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Niko Vale', 41, 'Botanist', 'He knew the service route behind the orchid benches.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Niko Vale');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Rhea Stone', 55, 'Glasshouse manager', 'She had the keys and was leading the tour.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Rhea Stone');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Cal Moss', 26, 'Gardener', 'He repaired the sprinkler earlier that morning.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Cal Moss');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Dry service mat', 'A dry mat behind the benches shows someone used the hidden service route.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Dry service mat');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Sprinkler repair tag', 'The repair tag confirms the sprinkler leak began before the tour.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Sprinkler repair tag');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Bench map', 'A service route sketch is tucked inside Niko''s plant notebook.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Bench map');

-- 7. The Platform Nine Parcel
INSERT INTO cases (title, description, difficulty, status, correct_answer, category)
SELECT 'The Platform Nine Parcel',
       'A sealed parcel of rare navigation charts was swapped during a brief station stop. The replacement package had the same weight but a different seal.',
       'MEDIUM', 'OPEN', 'Tessa Quinn', 'FRAUD'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title = 'The Platform Nine Parcel');

SET @case_id = (SELECT case_id FROM cases WHERE title = 'The Platform Nine Parcel' ORDER BY case_id LIMIT 1);

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Tessa Quinn', 30, 'Parcel courier', 'She handled the parcel at both ends of the journey.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Tessa Quinn');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Omar Bell', 43, 'Station porter', 'He loaded the parcels onto the platform cart.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Omar Bell');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Ivy Chen', 37, 'Ticket clerk', 'She checked the train schedule and issued the stop notice.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Ivy Chen');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Double seal impression', 'The spare seal impression in Tessa''s route book matches the replacement parcel.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Double seal impression');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Cart weight sheet', 'The porter''s weight sheet shows both parcels had the same recorded weight.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Cart weight sheet');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Route book correction', 'A route entry was altered after the courier signed for the original parcel.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Route book correction');

COMMIT;

UPDATE cases SET category = 'THEFT'
WHERE case_id IN (
    SELECT case_id FROM (
        SELECT case_id FROM cases
        WHERE category = 'GENERAL'
          AND title IN ('The Missing Diamond', 'The Stolen Necklace',
                        'The Vanishing Violin', 'The Museum After Midnight')
    ) AS theft_cases
);

UPDATE cases SET category = 'FRAUD'
WHERE case_id IN (
    SELECT case_id FROM (
        SELECT case_id FROM cases
        WHERE category = 'GENERAL'
          AND title IN ('The Lighthouse Signal', 'The Midnight Train Ledger')
    ) AS fraud_cases
);

-- Replace the curly quote characters that appeared incorrectly in some
-- existing database copies of this clue.
UPDATE clues
SET clue_description = 'The lead violinist''s part has a pencilled note: "take the old one before the encore."'
WHERE clue_id = 3;


-- Keep the original cases 8-10 visible with their history intact.
UPDATE cases
SET is_active = TRUE
WHERE case_id IN (8, 9, 10)
  AND title IN ('the unknown', 'helloo', 'hello');

-- Refresh cases 7-10 while keeping existing submission rows linked by case ID.
START TRANSACTION;

-- Keep old clue rows so historic evidence references still work, but hide
-- them from detective play and remove them from the new scoring key.
UPDATE clues
SET is_hidden = TRUE, is_key_evidence = FALSE
WHERE clue_id > 0 AND case_id BETWEEN 7 AND 10;

-- Suspects are not referenced by submissions, so replace these lists.
DELETE FROM suspects
WHERE suspect_id > 0 AND case_id BETWEEN 7 AND 10;

-- Replace the hints without deleting or changing submitted attempts.

UPDATE cases
SET title = 'The Lantern Room Key',
    description = 'A brass master key vanished from the locked lantern room of the town museum. Three staff members had access during the evening inspection.',
    category = 'THEFT', difficulty = 'EASY', correct_answer = 'Leona Marsh', status = 'OPEN'
WHERE case_id = 7;

UPDATE cases
SET title = 'The Last Train Ticket',
    description = 'A rare first-run train ticket disappeared from the station archive just before a collector arrived to inspect it. The archive door was never forced.',
    category = 'THEFT', difficulty = 'MEDIUM', correct_answer = 'Nolan Pike', status = 'OPEN'
WHERE case_id = 8;

UPDATE cases
SET title = 'A Note Before Dawn',
    description = 'A sealed planting plan was taken from the locked greenhouse office before sunrise. The envelope was found on the desk, carefully opened and resealed.',
    category = 'MYSTERY', difficulty = 'EASY', correct_answer = 'Cora Bell', status = 'OPEN'
WHERE case_id = 9;

UPDATE cases
SET title = 'The Quiet Room Recording',
    description = 'A witness recording was edited before a public hearing. The original file was stored in a quiet-room archive that only three staff members could access.',
    category = 'FRAUD', difficulty = 'MEDIUM', correct_answer = 'Ellis Rowe', status = 'OPEN'
WHERE case_id = 10;

-- Case 7: The Lantern Room Key
INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 7, 'Leona Marsh', 42, 'Museum archivist', 'She catalogued the keys and had access to the lantern room inventory.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=7 AND name='Leona Marsh');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 7, 'Victor Shaw', 51, 'Night guard', 'He checked the museum doors during the evening inspection.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=7 AND name='Victor Shaw');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 7, 'Ravi Sen', 29, 'Electrician', 'He repaired a lamp near the lantern room earlier that day.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=7 AND name='Ravi Sen');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 7, 'Brass filings', 'Fresh brass filings in the archivist''s work tray match the freshly copied key.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=7 AND clue_title='Brass filings');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 7, 'Guard round sheet', 'The guard''s signed round sheet places him at the front entrance during the disappearance.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=7 AND clue_title='Guard round sheet');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 7, 'Key inventory correction', 'A key number was erased and rewritten in Leona''s handwriting after the inspection.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=7 AND clue_title='Key inventory correction');

-- Case 8: The Last Train Ticket
INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 8, 'Nolan Pike', 34, 'Station clerk', 'He logged the archive visit and issued the collector''s inspection pass.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=8 AND name='Nolan Pike');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 8, 'Mara Ellis', 47, 'Train conductor', 'She kept the departure records and was on the platform at the time.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=8 AND name='Mara Ellis');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 8, 'Theo Grant', 25, 'Archive assistant', 'He arranged the display case for the collector''s visit.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=8 AND name='Theo Grant');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 8, 'Inspection pass copy', 'The duplicate pass in Nolan''s desk uses the same number as the missing ticket.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=8 AND clue_title='Inspection pass copy');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 8, 'Platform register', 'The conductor''s register confirms she stayed on the platform during the archive visit.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=8 AND clue_title='Platform register');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 8, 'Archive seal', 'The archive seal was replaced with a copy matching the station clerk''s stamp.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=8 AND clue_title='Archive seal');

-- Case 9: A Note Before Dawn
INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 9, 'Cora Bell', 38, 'Greenhouse attendant', 'She prepared the planting plan and opened the office each morning.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=9 AND name='Cora Bell');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 9, 'Finn Oak', 56, 'Head gardener', 'He approved the plan but says he did not enter the office overnight.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=9 AND name='Finn Oak');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 9, 'Lena Frost', 21, 'Student volunteer', 'She watered the seedlings before the greenhouse closed.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=9 AND name='Lena Frost');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 9, 'Resealed envelope', 'The envelope was resealed with the same patterned tape kept in Cora''s desk.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=9 AND clue_title='Resealed envelope');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 9, 'Watering chart', 'The volunteer''s chart shows she left before the office was locked.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=9 AND clue_title='Watering chart');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 9, 'Pencil marks', 'The copied planting symbols match corrections in Cora''s daily notebook.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=9 AND clue_title='Pencil marks');

-- Case 10: The Quiet Room Recording
INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 10, 'Ellis Rowe', 33, 'Audio technician', 'Ellis prepared the recordings and had permission to maintain the archive system.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=10 AND name='Ellis Rowe');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 10, 'Ruth Dale', 49, 'Records manager', 'She scheduled the hearing and checked the archive sign-in sheet.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=10 AND name='Ruth Dale');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT 10, 'Samir West', 27, 'Court assistant', 'He carried the recording to the hearing room in a sealed case.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=10 AND name='Samir West');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 10, 'Edit history', 'The archive log shows a cut made with Ellis''s technician account after the file was sealed.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=10 AND clue_title='Edit history');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 10, 'Sealed transport case', 'The seal on the case was intact when it reached the hearing room.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=10 AND clue_title='Sealed transport case');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT 10, 'Monitor settings', 'The room''s audio monitor retained the technician''s custom settings from the editing session.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=10 AND clue_title='Monitor settings');

-- Case 18: The Copper Compass
INSERT INTO cases (title, description, difficulty, status, correct_answer, category)
SELECT 'The Copper Compass',
       'A copper compass disappeared from the town history room during a school visit. The display case was found locked, with no damage to its glass.',
       'EASY', 'OPEN', 'Iris Bell', 'THEFT'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title='The Copper Compass');

SET @case_id = (SELECT case_id FROM cases WHERE title='The Copper Compass' ORDER BY case_id LIMIT 1);

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Iris Bell', 32, 'Exhibit assistant', 'She prepared the display and knew the case latch could be opened with a service tool.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Iris Bell');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Gabe North', 46, 'History teacher', 'He led the student group and kept the visit schedule.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Gabe North');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Milo Reed', 19, 'Museum volunteer', 'He answered questions near the display during the visit.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Milo Reed');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Latch tool mark', 'A fresh mark on the latch matches the narrow service tool issued to exhibit assistants.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Latch tool mark');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Visit schedule', 'The teacher''s schedule places the class in the reading room when the compass disappeared.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Visit schedule');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Tool sign-out sheet', 'The service tool was signed out by Iris and returned after the display was checked.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Tool sign-out sheet');

-- Case 19: The Midnight Herbarium
INSERT INTO cases (title, description, difficulty, status, correct_answer, category)
SELECT 'The Midnight Herbarium',
       'A page of rare pressed plants went missing from a university herbarium overnight. The specimen cabinet was locked, and the room log shows only three late entries.',
       'MEDIUM', 'OPEN', 'Felix Ward', 'MYSTERY'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title='The Midnight Herbarium');

SET @case_id = (SELECT case_id FROM cases WHERE title='The Midnight Herbarium' ORDER BY case_id LIMIT 1);

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Felix Ward', 28, 'Research fellow', 'He catalogued the missing page and had permission to handle the collection.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Felix Ward');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Dr. Anya Cole', 54, 'Curator', 'She held the cabinet key and reviewed the collection inventory.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Dr. Anya Cole');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Owen Lake', 23, 'Library assistant', 'He delivered reference books to the herbarium before closing.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Owen Lake');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Catalog amendment', 'The entry for the missing page was changed in Felix''s catalog notes after closing.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Catalog amendment');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Cabinet key log', 'The curator''s key remained sealed in its lockbox overnight.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Cabinet key log');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Pressed fern fibers', 'Plant fibers on Felix''s notebook match the backing paper used for the missing specimen.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Pressed fern fibers');

-- Case 20: The Harbor Bell Code
INSERT INTO cases (title, description, difficulty, status, correct_answer, category)
SELECT 'The Harbor Bell Code',
       'A coded bell signal sent the night ferry to the wrong berth, delaying a sealed delivery. The signal book was altered, but the bell mechanism itself worked normally.',
       'HARD', 'OPEN', 'Sana Voss', 'FRAUD'
WHERE NOT EXISTS (SELECT 1 FROM cases WHERE title='The Harbor Bell Code');

SET @case_id = (SELECT case_id FROM cases WHERE title='The Harbor Bell Code' ORDER BY case_id LIMIT 1);
INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Sana Voss', 40, 'Harbor signal clerk', 'She maintained the signal book and could authorize changes to the bell code.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Sana Voss');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Peter Moss', 57, 'Ferry captain', 'He followed the signal and reported the wrong berth after docking.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Peter Moss');

INSERT INTO suspects (case_id, name, age, occupation, description, is_guilty)
SELECT @case_id, 'Luca Gray', 26, 'Bell mechanic', 'He serviced the bell mechanism the afternoon before the signal.', FALSE
WHERE NOT EXISTS (SELECT 1 FROM suspects WHERE case_id=@case_id AND name='Luca Gray');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Altered code table', 'The changed bell sequence is written in Sana''s narrow block lettering.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Altered code table');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Mechanic''s service note', 'The mechanic''s note confirms the bell mechanism passed its test before the signal.', FALSE, FALSE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Mechanic''s service note');

INSERT INTO clues (case_id, clue_title, clue_description, is_hidden, is_key_evidence)
SELECT @case_id, 'Authorization stamp', 'The false code change carries the signal clerk''s authorization stamp.', FALSE, TRUE
WHERE NOT EXISTS (SELECT 1 FROM clues WHERE case_id=@case_id AND clue_title='Authorization stamp');


COMMIT;

SELECT ROW_NUMBER() OVER (ORDER BY case_id) AS case_number,
       case_id AS database_id, title, category, difficulty, status
FROM cases
WHERE is_active = TRUE
ORDER BY case_id;
