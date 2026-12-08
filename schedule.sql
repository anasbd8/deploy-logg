CREATE DATABASE IF NOT EXISTS deploy_logg;

USE deploy_logg;

DROP TABLE IF EXISTS project_members;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS users;

CREATE TABLE users(
    id          INT AUTO_INCREMENT,
    full_name   VARCHAR (250) NOT NULL,
    email       VARCHAR(255) NOT NULL 
UNIQUE,
    created_at  DATETIME NOT NULL DEFAULT 
CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
);

CREATE TABLE projects(
    id          INT      AUTO_INCREMENT,
    name        VARCHAR (250) NOT NULL UNIQUE,
    description TEXT,
    created_at  DATETIME NOT NULL DEFAULT 
CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
);

CREATE TABLE project_members(
    user_id     INT NOT NULL,
    project_id  INT NOT NULL,
    member_role ENUM ('admin', 'member') NOT NULL DEFAULT
'member',
    joined_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, project_id),
    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE 
CASCADE,
    FOREIGN KEY(project_id)  REFERENCES projects(id) ON DELETE
CASCADE
);