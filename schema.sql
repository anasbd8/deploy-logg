CREATE DATABASE IF NOT EXISTS deploy_logg;
USE deploy_logg;

-- Ta bort i omvänd ordning (barn före föräldrar)
DROP TABLE IF EXISTS deployments;
DROP TABLE IF EXISTS releases;
DROP TABLE IF EXISTS environments;
DROP TABLE IF EXISTS project_members;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id         INT          NOT NULL AUTO_INCREMENT,
    full_name  VARCHAR(250) NOT NULL,
    email      VARCHAR(255) NOT NULL UNIQUE,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
);

CREATE TABLE projects (
    id          INT          NOT NULL AUTO_INCREMENT,
    name        VARCHAR(250) NOT NULL UNIQUE,
    description TEXT,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
);

CREATE TABLE project_members (
    user_id     INT      NOT NULL,
    project_id  INT      NOT NULL,
    member_role ENUM('admin','member') NOT NULL DEFAULT 'member',
    joined_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, project_id),
    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
);

CREATE TABLE environments (
    id         INT          NOT NULL AUTO_INCREMENT,
    project_id INT          NOT NULL,
    name       VARCHAR(255) NOT NULL,
    env_tier   ENUM('dev','test','prod') NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
    UNIQUE (project_id, name)
);

CREATE TABLE releases (
    id         INT          NOT NULL AUTO_INCREMENT,
    project_id INT          NOT NULL,
    version    VARCHAR(255) NOT NULL,
    commit_sha CHAR(40)     NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
    UNIQUE (project_id, version)
);

CREATE TABLE deployments (
    id             INT      NOT NULL AUTO_INCREMENT,
    release_id     INT      NOT NULL,
    environment_id INT      NOT NULL,
    deployed_by    INT      NOT NULL,
    status         ENUM('pending','success','failed') NOT NULL DEFAULT 'pending',
    started_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    finished_at    DATETIME NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (release_id)     REFERENCES releases(id)     ON DELETE RESTRICT,
    FOREIGN KEY (environment_id) REFERENCES environments(id) ON DELETE RESTRICT,
    FOREIGN KEY (deployed_by)    REFERENCES users(id)        ON DELETE RESTRICT
);

-- VIEW: reusable deployment log with readable names (used by app menu option 1)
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
