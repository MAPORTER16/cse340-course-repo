-- Organizations table
CREATE TABLE organization ( 
organization_id SERIAL PRIMARY KEY,
name VARCHAR(150) NOT NULL,
description TEXT NOT NULL,
contact_email VARCHAR(255) NOT NULL,	
logo_filename VARCHAR(255) NOT NULL
);

-- Sample organizations
INSERT INTO organization (name, description, contact_email, logo_filename)
VALUES ('BrightFuture Builders','A nonprofit focused on improving community infrastructure through sustainable construction projects.', 'info@brightfuturebuilders.org', 'brightfuture-logo.png'),
	('GreenHarvest Growers', 'An urban farming collective promoting food sustainability and education in local neighborhoods.', 'contact@greenharvest.org', 'greenharvest-logo.png'),
	('UnityServe Volunteers', 'A volunteer coordination group supporting local charities and service initiatives.', 'hello@unityserve.org', 'unityserve-logo.png');

-- Service projects table (each project is sponsored by one organization)
CREATE TABLE project (
project_id SERIAL PRIMARY KEY,
organization_id INTEGER NOT NULL REFERENCES organization(organization_id),
title VARCHAR(150) NOT NULL,
description TEXT NOT NULL,
location VARCHAR(255) NOT NULL,
date DATE NOT NULL
);

-- Sample service projects (5 per organization)
INSERT INTO project (organization_id, title, description, location, date)
VALUES (1, 'Community Playground Build', 'Help assemble a new accessible playground for neighborhood children.', 'Riverside Park, Rexburg, ID', '2026-11-14'),
	(1, 'Senior Home Repair Day', 'Make minor repairs and safety upgrades to the homes of elderly residents.', 'Downtown Rexburg, ID', '2026-11-21'),
	(1, 'Affordable Home Framing Weekend', 'Frame walls for an affordable family home alongside experienced builders.', '450 S 2nd W, Rexburg, ID', '2026-12-05'),
	(1, 'Park Bench Restoration', 'Sand, repair, and repaint park benches and picnic tables.', 'Porter Park, Rexburg, ID', '2027-01-16'),
	(1, 'Accessible Ramp Installation', 'Build wheelchair ramps for community members with mobility needs.', 'Idaho Falls, ID', '2027-02-06'),
	(2, 'Community Garden Planting', 'Prepare garden beds and plant seasonal vegetables for the neighborhood.', 'Madison County Community Garden, Rexburg, ID', '2026-11-07'),
	(2, 'Backyard Composting Workshop', 'Teach families how to start and maintain a backyard compost pile.', 'Madison Library, Rexburg, ID', '2026-11-18'),
	(2, 'Greenhouse Winter Prep', 'Insulate the community greenhouse and transplant seedlings for winter.', 'GreenHarvest Greenhouse, Rexburg, ID', '2026-12-12'),
	(2, 'School Garden Lessons', 'Lead hands-on gardening lessons for elementary school students.', 'Kennedy Elementary, Rexburg, ID', '2027-01-23'),
	(2, 'Farmers Market Produce Rescue', 'Collect surplus produce at the market and deliver it to the local food pantry.', 'Rexburg Farmers Market, Rexburg, ID', '2027-03-13'),
	(3, 'Holiday Food Drive', 'Collect, sort, and package food donations for families in need.', 'Rexburg Community Center, Rexburg, ID', '2026-11-28'),
	(3, 'Coat and Blanket Drive', 'Gather warm winter clothing and blankets and deliver them to local shelters.', 'Idaho Falls Rescue Mission, Idaho Falls, ID', '2026-12-19'),
	(3, 'Senior Center Game Night', 'Spend an evening playing games and visiting with seniors.', 'Rexburg Senior Center, Rexburg, ID', '2027-01-09'),
	(3, 'After-School Tutoring', 'Tutor students in reading and math after school.', 'Madison Middle School, Rexburg, ID', '2027-02-20'),
	(3, 'Community Blood Drive', 'Greet donors, run check-in, and serve refreshments at a community blood drive.', 'Manwaring Center, Rexburg, ID', '2027-03-27');

-- Categories table
CREATE TABLE category (
category_id SERIAL PRIMARY KEY,
name VARCHAR(100) NOT NULL UNIQUE
);

-- Project/category relationship (many-to-many): a project can have many categories
-- and a category can have many projects
CREATE TABLE project_category (
project_id INTEGER NOT NULL REFERENCES project(project_id) ON DELETE CASCADE,
category_id INTEGER NOT NULL REFERENCES category(category_id) ON DELETE CASCADE,
PRIMARY KEY (project_id, category_id)
);

-- Sample categories
INSERT INTO category (name)
VALUES ('Environmental'),
	('Educational'),
	('Community Service'),
	('Health and Wellness'),
	('Construction and Repair');

-- Assign each project to at least one category
-- (1 Environmental, 2 Educational, 3 Community Service, 4 Health and Wellness, 5 Construction and Repair)
INSERT INTO project_category (project_id, category_id)
VALUES (1, 5), (1, 3),
	(2, 5), (2, 3),
	(3, 5),
	(4, 5), (4, 1),
	(5, 5), (5, 4),
	(6, 1),
	(7, 1), (7, 2),
	(8, 1),
	(9, 2), (9, 1),
	(10, 1), (10, 3),
	(11, 3),
	(12, 3),
	(13, 3), (13, 4),
	(14, 2),
	(15, 4), (15, 3);

-- Roles table (role-based access control): each user has one role
CREATE TABLE roles (
role_id SERIAL PRIMARY KEY,
role_name VARCHAR(50) UNIQUE NOT NULL,
role_description TEXT
);

-- Starting roles
INSERT INTO roles (role_name, role_description)
VALUES ('user', 'Standard user with basic access'),
	('admin', 'Administrator with full system access');

-- Users table (email is the username; passwords are stored only as bcrypt hashes)
CREATE TABLE users (
user_id SERIAL PRIMARY KEY,
name VARCHAR(100) NOT NULL,
email VARCHAR(100) UNIQUE NOT NULL,
password_hash VARCHAR(255) NOT NULL,
role_id INTEGER REFERENCES roles(role_id),
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Project/volunteer relationship (many-to-many): a user can volunteer for many projects
-- and a project can have many volunteers. The composite primary key stops a user
-- from signing up for the same project twice.
CREATE TABLE project_volunteer (
user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
project_id INTEGER NOT NULL REFERENCES project(project_id) ON DELETE CASCADE,
signed_up_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
PRIMARY KEY (user_id, project_id)
);
