USE deploy_logg;

-- users --
INSERT INTO users (full_name, email)
VALUES 
('Anas Abedrabbo', 'anas@job.se'),
('Emma Johnson',  'emma@job.se'),
('Liam Carter',   'liam@job.se'),
('Sofia Nguyen',  'sofia@job.se'),
('Oliver Brown',  'oliver@job.se');


-- projects --
INSERT INTO projects (name, description)
VALUES 
('Webshop', 'Online store for Brit Cosmetics'),
('Payment API',   'REST API for card and invoice payments'),
('Mobile App',    NULL);

-- project_members --
INSERT INTO project_members (user_id, project_id, member_role)
VALUES 
(1,1,'admin'),
(2, 1, 'member'),
(3, 1, 'member'),
(2, 2, 'admin'),
(4, 2, 'member'),
(1, 2, 'member'),
(5, 3, 'admin'),
(3, 3, 'member');

-- environments --
INSERT INTO environments (project_id, name, env_tier)
VALUES 
(1, 'production', 'prod'),
(1, 'dev',        'dev'),
(1, 'test',       'test'),
(2, 'dev',        'dev'),
(2, 'staging',    'test'),
(2, 'production', 'prod'),
(3, 'dev',        'dev'),
(3, 'production', 'prod');

-- releases --
INSERT INTO releases (project_id, version, commit_sha)
VALUES 
(1,'v1.0.0','a3f9c2e1b4d5f60718293a4b5c6d7e8f90a1b2c3'),
(1, 'v1.1.0', 'b1e2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4'),
(1, 'v1.2.0', 'c7d8e9f0a1b2c3d4e5f60718293a4b5c6d7e8f90'),
(2, 'v0.1.0', 'd4c3b2a1f0e9d8c7b6a5948372615049382716a5'),
(2, 'v0.2.0', 'e1f2a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4'),
(3, 'v2.0.0', 'f0e1d2c3b4a5968778695a4b3c2d1e0f9a8b7c6d');

-- deployments --
INSERT INTO deployments (release_id, environment_id,deployed_by,status,finished_at)
VALUES 
(1, 1, 1, 'success', '2026-11-28 14:30:00'),
(2, 2, 2, 'success', '2026-12-01 09:15:00'),  -- Webshop v1.1.0 -> dev
(2, 3, 2, 'success', '2026-12-02 10:00:00'),  -- Webshop v1.1.0 -> test
(2, 1, 1, 'success', '2026-12-03 13:45:00'),  -- Webshop v1.1.0 -> prod
(3, 1, 3, 'failed',  '2026-12-05 16:20:00'),  -- Webshop v1.2.0 -> prod failed
(2, 1, 1, 'success', '2026-12-05 16:40:00'),  -- rollback to v1.1.0
(4, 4, 4, 'success', '2026-12-06 11:00:00'),  -- Payment API v0.1.0 -> dev
(5, 5, 2, 'failed',  '2026-12-07 14:10:00'),  -- Payment API v0.2.0 -> staging failed
(5, 5, 2, 'pending', NULL),                   -- Payment API v0.2.0 retry, running
(6, 7, 5, 'success', '2026-12-08 08:30:00'),  -- Mobile App v2.0.0 -> dev
(6, 8, 5, 'pending', NULL);                   -- Mobile App v2.0.0 -> prod, running

