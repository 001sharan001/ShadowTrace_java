-- Run once against shadowtrace_db before starting the updated application.
USE shadowtrace_db;

ALTER TABLE users ADD COLUMN role VARCHAR(20) NOT NULL DEFAULT 'DETECTIVE';
ALTER TABLE cases ADD COLUMN category VARCHAR(80) NOT NULL DEFAULT 'GENERAL';
ALTER TABLE cases ADD COLUMN created_by INT NULL;
ALTER TABLE clues ADD COLUMN is_key_evidence BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE solutions ADD COLUMN score INT NOT NULL DEFAULT 0;
ALTER TABLE solutions ADD COLUMN duration_seconds INT NOT NULL DEFAULT 0;
ALTER TABLE solutions ADD COLUMN feedback VARCHAR(500) NULL;


CREATE TABLE solution_evidence (
    solution_id INT NOT NULL,
    clue_id INT NOT NULL,
    PRIMARY KEY (solution_id, clue_id),
    CONSTRAINT fk_solution_evidence_solution FOREIGN KEY (solution_id) REFERENCES solutions(solution_id) ON DELETE CASCADE,
    CONSTRAINT fk_solution_evidence_clue FOREIGN KEY (clue_id) REFERENCES clues(clue_id) ON DELETE CASCADE
);

CREATE INDEX idx_solutions_user_case ON solutions(user_id, case_id);
CREATE INDEX idx_solutions_score ON solutions(score);


