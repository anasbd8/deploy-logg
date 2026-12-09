USE deploy_logg;

-- CREATE: Add new user --
INSERT INTO users (full_name, email)
VALUES ('Tom Holland', 'im@spiderman.com');

SELECT * FROM users;

-- READ: list all users, newest first --
SELECT id, full_name, email, created_at
FROM users
ORDER BY created_at DESC, id DESC;

-- UPDATE: change a user's email --
UPDATE users
SET email = 'tom@spider.com'
WHERE id = 6;

-- DELETE: remove a user --
DELETE FROM users
WHERE id = 6;

-- Fails for user 1: RESTRICT protects deployment history
WHERE id = 1;

-- FILTER: find projects whose name contains '...'
SELECT id, name, description
FROM projects
WHERE name LIKE '%App%';

-- PAGINATION: latest deployments, page 2 (5 per page) --
SELECT id, release_id, environment_id, status, started_at
FROM deployments
ORDER BY id DESC
LIMIT 5 OFFSET 5;

-- JOIN: show each deployment with the name of who deployed it --
SELECT d.id, d.status, u.full_name
FROM deployments AS d
JOIN users AS u ON d.deployed_by = u.id;

-- JOIN: full deployment log with projects, version, environment and users --
SELECT 
d.id, p.name AS project, 
r.version, e.name AS environment,
u.full_name, d.status 
FROM deployments AS d
JOIN releases AS r ON d.release_id = r.id
JOIN projects AS p ON r.project_id = p.id
JOIN environments AS e ON d.environment_id = e.id
JOIN users AS u ON d.deployed_by = u.id
ORDER BY d.id;

-- REPORT: number of deployments per status --
SELECT status, COUNT(*) AS total
FROM deployments
GROUP BY status;

-- VIEW: reusable deployment log with readable names --
CREATE OR REPLACE VIEW deployment_log AS
SELECT 
d.id, p.name AS project, 
r.version, e.name AS environment,
u.full_name, d.status 
FROM deployments AS d
JOIN releases AS r ON d.release_id = r.id
JOIN projects AS p ON r.project_id = p.id
JOIN environments AS e ON d.environment_id = e.id
JOIN users AS u ON d.deployed_by = u.id;

-- usage of the view --
SELECT * FROM deployment_log WHERE status = 'failed';