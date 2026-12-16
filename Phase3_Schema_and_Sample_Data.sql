-- Phase 3 normalized MySQL schema and sample rows
CREATE DATABASE IF NOT EXISTS esports_tournament;
USE esports_tournament;
CREATE TABLE Game (
Game_ID INT NOT NULL AUTO_INCREMENT,
Game_Name VARCHAR(100) NOT NULL,
Genre VARCHAR(50) NOT NULL,
Developer VARCHAR(100) NULL,
Version VARCHAR(30) NULL,
CONSTRAINT pk_game PRIMARY KEY (Game_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Tournament (
Tournament_ID INT NOT NULL AUTO_INCREMENT,
Name VARCHAR(100) NOT NULL,
Game_ID INT NOT NULL,
Start_Date DATE NOT NULL,
End_Date DATE NOT NULL,
Format VARCHAR(50) NOT NULL,
Status ENUM('Planned','Registration Open','Ongoing','Completed','Cancelled') NOT NULL DEFAULT 'Planned',
Duration_Days INT GENERATED ALWAYS AS (DATEDIFF(End_Date, Start_Date) + 1) VIRTUAL,
CONSTRAINT pk_tournament PRIMARY KEY (Tournament_ID),
CONSTRAINT fk_tournament_game_id FOREIGN KEY (Game_ID) REFERENCES Game (Game_ID),
CONSTRAINT chk_tournament_dates CHECK (End_Date >= Start_Date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Team (
Team_ID INT NOT NULL AUTO_INCREMENT,
Team_Name VARCHAR(100) NOT NULL,
Country VARCHAR(60) NOT NULL,
Captain VARCHAR(100) NULL,
Status VARCHAR(20) NOT NULL DEFAULT 'Active',
CONSTRAINT pk_team PRIMARY KEY (Team_ID),
CONSTRAINT uq_team_name UNIQUE (Team_Name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Player (
Player_ID INT NOT NULL AUTO_INCREMENT,
Username VARCHAR(50) NOT NULL,
First_Name VARCHAR(50) NOT NULL,
Last_Name VARCHAR(50) NOT NULL,
Full_Name VARCHAR(101) GENERATED ALWAYS AS (CONCAT(First_Name, ' ', Last_Name)) VIRTUAL,
Country VARCHAR(60) NOT NULL,
Join_Date DATE NOT NULL,
CONSTRAINT pk_player PRIMARY KEY (Player_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Team_Membership (
Membership_ID INT NOT NULL AUTO_INCREMENT,
Team_ID INT NOT NULL,
Player_ID INT NOT NULL,
Join_Date DATE NOT NULL,
Leave_Date DATE NULL,
Role VARCHAR(30) NOT NULL,
Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
Active_Player_ID INT GENERATED ALWAYS AS (CASE WHEN Status = 'Active' THEN Player_ID ELSE NULL END) VIRTUAL,
CONSTRAINT pk_team_membership PRIMARY KEY (Membership_ID),
CONSTRAINT uq_one_active_membership UNIQUE (Active_Player_ID),
CONSTRAINT fk_team_membership_team_id FOREIGN KEY (Team_ID) REFERENCES Team (Team_ID),
CONSTRAINT fk_team_membership_player_id FOREIGN KEY (Player_ID) REFERENCES Player (Player_ID),
CONSTRAINT chk_membership_dates CHECK (Leave_Date IS NULL OR Leave_Date >= Join_Date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Registration (
Registration_ID INT NOT NULL AUTO_INCREMENT,
Tournament_ID INT NOT NULL,
Team_ID INT NOT NULL,
Registration_Date DATE NOT NULL,
Seed INT NULL,
Status ENUM('Pending','Confirmed','Rejected','Withdrawn') NOT NULL DEFAULT 'Pending',
CONSTRAINT pk_registration PRIMARY KEY (Registration_ID),
CONSTRAINT uq_registration_team_tournament UNIQUE (Team_ID, Tournament_ID),
CONSTRAINT fk_registration_tournament_id FOREIGN KEY (Tournament_ID) REFERENCES Tournament (Tournament_ID),
CONSTRAINT fk_registration_team_id FOREIGN KEY (Team_ID) REFERENCES Team (Team_ID),
CONSTRAINT chk_registration_seed CHECK (Seed IS NULL OR Seed > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Venue (
Venue_ID INT NOT NULL AUTO_INCREMENT,
Name VARCHAR(100) NOT NULL,
Location VARCHAR(150) NOT NULL,
Capacity INT NULL,
Type ENUM('Physical','Virtual') NOT NULL,
CONSTRAINT pk_venue PRIMARY KEY (Venue_ID),
CONSTRAINT chk_venue_capacity CHECK (Capacity IS NULL OR Capacity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Matches (
Match_ID INT NOT NULL AUTO_INCREMENT,
Tournament_ID INT NOT NULL,
Venue_ID INT NULL,
Round VARCHAR(30) NOT NULL,
Date_Time DATETIME NOT NULL,
Status ENUM('Scheduled','Live','Completed','Postponed','Cancelled') NOT NULL DEFAULT 'Scheduled',
Best_Of TINYINT UNSIGNED NOT NULL,
CONSTRAINT pk_matches PRIMARY KEY (Match_ID),
CONSTRAINT fk_matches_tournament_id FOREIGN KEY (Tournament_ID) REFERENCES Tournament (Tournament_ID),
CONSTRAINT fk_matches_venue_id FOREIGN KEY (Venue_ID) REFERENCES Venue (Venue_ID),
CONSTRAINT chk_match_best_of CHECK (Best_Of >= 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Match_Team (
Match_ID INT NOT NULL,
Team_ID INT NOT NULL,
Match_Role VARCHAR(30) NOT NULL,
CONSTRAINT pk_match_team PRIMARY KEY (Match_ID, Team_ID),
CONSTRAINT fk_match_team_match_id FOREIGN KEY (Match_ID) REFERENCES Matches (Match_ID),
CONSTRAINT fk_match_team_team_id FOREIGN KEY (Team_ID) REFERENCES Team (Team_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Referee (
Referee_ID INT NOT NULL AUTO_INCREMENT,
Name VARCHAR(100) NOT NULL,
Contact VARCHAR(100) NOT NULL,
Certification VARCHAR(100) NULL,
Status VARCHAR(20) NOT NULL DEFAULT 'Active',
CONSTRAINT pk_referee PRIMARY KEY (Referee_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Match_Referee (
Match_ID INT NOT NULL,
Referee_ID INT NOT NULL,
CONSTRAINT pk_match_referee PRIMARY KEY (Match_ID, Referee_ID),
CONSTRAINT fk_match_referee_match_id FOREIGN KEY (Match_ID) REFERENCES Matches (Match_ID),
CONSTRAINT fk_match_referee_referee_id FOREIGN KEY (Referee_ID) REFERENCES Referee (Referee_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Match_Result (
Result_ID INT NOT NULL AUTO_INCREMENT,
Match_ID INT NOT NULL,
Score VARCHAR(20) NOT NULL,
Winner_Team_ID INT NULL,
Completion_Time DATETIME NOT NULL,
CONSTRAINT pk_match_result PRIMARY KEY (Result_ID),
CONSTRAINT uq_result_match UNIQUE (Match_ID),
CONSTRAINT fk_match_result_match_id FOREIGN KEY (Match_ID) REFERENCES Matches (Match_ID),
CONSTRAINT fk_match_result_winner_team_id FOREIGN KEY (Winner_Team_ID) REFERENCES Team (Team_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Sponsor (
Sponsor_ID INT NOT NULL AUTO_INCREMENT,
Name VARCHAR(100) NOT NULL,
Contact VARCHAR(100) NOT NULL,
Sponsorship_Type VARCHAR(50) NOT NULL,
CONSTRAINT pk_sponsor PRIMARY KEY (Sponsor_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Sponsorship (
Tournament_ID INT NOT NULL,
Sponsor_ID INT NOT NULL,
CONSTRAINT pk_sponsorship PRIMARY KEY (Tournament_ID, Sponsor_ID),
CONSTRAINT fk_sponsorship_tournament_id FOREIGN KEY (Tournament_ID) REFERENCES Tournament (Tournament_ID),
CONSTRAINT fk_sponsorship_sponsor_id FOREIGN KEY (Sponsor_ID) REFERENCES Sponsor (Sponsor_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Prize (
Prize_ID INT NOT NULL AUTO_INCREMENT,
Tournament_ID INT NOT NULL,
Prize_Position INT NOT NULL,
Amount DECIMAL(12,2) NOT NULL,
Description VARCHAR(200) NULL,
CONSTRAINT pk_prize PRIMARY KEY (Prize_ID),
CONSTRAINT uq_prize_position UNIQUE (Tournament_ID, Prize_Position),
CONSTRAINT fk_prize_tournament_id FOREIGN KEY (Tournament_ID) REFERENCES Tournament (Tournament_ID),
CONSTRAINT chk_prize_position CHECK (Prize_Position >= 1),
CONSTRAINT chk_prize_amount CHECK (Amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
8. SQL INSERT statements with sample records
Sample data is fictional. Rows are inserted parents first, so the foreign keys are satisfied: Game,
Tournament, Team, Player, Team_Membership, Registration, Venue, Matches, Match_Team, Referee,
Match_Referee, Match_Result, Sponsor, Sponsorship, Prize. The data respects the business rules: every team
in a match has a Confirmed registration for that tournament, completed matches have one result, and player
4 has an Inactive past membership and one Active current membership.
INSERT INTO Game (Game_ID, Game_Name, Genre, Developer, Version) VALUES
(1, 'Valorant', 'Tactical Shooter', 'Riot Games', '9.0'),
(2, 'Counter-Strike 2', 'First-Person Shooter', 'Valve', '1.0'),
(3, 'Rocket League', 'Vehicular Soccer', 'Psyonix', '2.0');
INSERT INTO Tournament (Tournament_ID, Name, Game_ID, Start_Date, End_Date, Format, Status) VALUES
(1, 'Chitkara Valorant Open', 1, '2026-03-01', '2026-03-07', 'Single Elimination', 'Completed'),
(2, 'North Zone CS2 Cup', 2, '2026-12-05', '2026-12-09', 'Round Robin', 'Registration Open'),
(3, 'Rocket League Winter Clash', 3, '2027-01-15', '2027-01-18', 'Double Elimination', 'Planned');
INSERT INTO Team (Team_ID, Team_Name, Country, Captain, Status) VALUES
(1, 'Nova Esports', 'India', 'Arjun Singh', 'Active'),
(2, 'Crimson Wolves', 'India', 'Neha Kapoor', 'Active'),
(3, 'Iron Titans', 'Nepal', 'Sanjay Thapa', 'Active'),
(4, 'Blue Comets', 'Sri Lanka', 'Dilan Perera', 'Active');
INSERT INTO Player (Player_ID, Username, First_Name, Last_Name, Country, Join_Date) VALUES
(1, 'ArjunX', 'Arjun', 'Singh', 'India', '2025-06-10'),
(2, 'NovaRiya', 'Riya', 'Malhotra', 'India', '2025-07-02'),
(3, 'NehaK', 'Neha', 'Kapoor', 'India', '2025-05-20'),
(4, 'WolfKaran', 'Karan', 'Bedi', 'India', '2025-08-15'),
(5, 'SanjayT', 'Sanjay', 'Thapa', 'Nepal', '2025-04-12'),
(6, 'TitanBir', 'Bir', 'Gurung', 'Nepal', '2025-09-01'),
(7, 'DilanP', 'Dilan', 'Perera', 'Sri Lanka', '2025-03-18'),
(8, 'CometAsha', 'Asha', 'Fernando', 'Sri Lanka', '2025-10-05');
INSERT INTO Team_Membership (Membership_ID, Team_ID, Player_ID, Join_Date, Leave_Date, Role, Status) VALUES
(1, 1, 1, '2025-06-15', NULL, 'Captain', 'Active'),
(2, 1, 2, '2025-07-05', NULL, 'Player', 'Active'),
(3, 2, 3, '2025-05-25', NULL, 'Captain', 'Active'),
(4, 4, 4, '2025-08-20', '2025-12-31', 'Player', 'Inactive'),
(5, 2, 4, '2026-01-10', NULL, 'Player', 'Active'),
(6, 3, 5, '2025-04-20', NULL, 'Captain', 'Active'),
(7, 3, 6, '2025-09-05', NULL, 'Player', 'Active'),
(8, 4, 7, '2025-03-25', NULL, 'Captain', 'Active'),
(9, 4, 8, '2025-10-10', NULL, 'Player', 'Active');
INSERT INTO Registration (Registration_ID, Tournament_ID, Team_ID, Registration_Date, Seed, Status) VALUES
(1, 1, 1, '2026-02-01', 1, 'Confirmed'),
(2, 1, 2, '2026-02-02', 4, 'Confirmed'),
(3, 1, 3, '2026-02-03', 2, 'Confirmed'),
(4, 1, 4, '2026-02-04', 3, 'Confirmed'),
(5, 2, 1, '2026-11-01', 1, 'Confirmed'),
(6, 2, 2, '2026-11-02', 2, 'Confirmed'),
(7, 2, 3, '2026-11-03', NULL, 'Pending');
INSERT INTO Venue (Venue_ID, Name, Location, Capacity, Type) VALUES
(1, 'Chitkara Esports Arena', 'Rajpura, Punjab', 300, 'Physical'),
(2, 'Online Lobby', 'Cloud server', NULL, 'Virtual');
INSERT INTO Matches (Match_ID, Tournament_ID, Venue_ID, Round, Date_Time, Status, Best_Of) VALUES
(1, 1, 1, 'Semi-final', '2026-03-03 16:00:00', 'Completed', 3),
(2, 1, 1, 'Semi-final', '2026-03-03 19:00:00', 'Completed', 3),
(3, 1, 1, 'Final', '2026-03-07 18:00:00', 'Completed', 5),
(4, 2, 2, 'Round 1', '2026-12-05 17:00:00', 'Scheduled', 3);
INSERT INTO Match_Team (Match_ID, Team_ID, Match_Role) VALUES
(1, 1, 'Home'),
(1, 4, 'Away'),
(2, 3, 'Home'),
(2, 2, 'Away'),
(3, 1, 'Home'),
(3, 3, 'Away'),
(4, 1, 'Home'),
(4, 2, 'Away');
INSERT INTO Referee (Referee_ID, Name, Contact, Certification, Status) VALUES
(1, 'Aman Verma', 'aman.verma@example.com', 'Level 2', 'Active'),
(2, 'Riya Sharma', 'riya.sharma@example.com', 'Level 3', 'Active'),
(3, 'Karan Mehta', 'karan.mehta@example.com', NULL, 'Active');
INSERT INTO Match_Referee (Match_ID, Referee_ID) VALUES
(1, 1),
(2, 2),
(3, 1),
(3, 2),
(4, 3);
INSERT INTO Match_Result (Result_ID, Match_ID, Score, Winner_Team_ID, Completion_Time) VALUES
(1, 1, '2-0', 1, '2026-03-03 17:30:00'),
(2, 2, '2-1', 3, '2026-03-03 21:10:00'),
(3, 3, '1-3', 3, '2026-03-07 20:40:00');
INSERT INTO Sponsor (Sponsor_ID, Name, Contact, Sponsorship_Type) VALUES
(1, 'TechNova Peripherals', 'sales@technova.example.com', 'Title Sponsor'),
(2, 'Byte Energy', 'events@byteenergy.example.com', 'Beverage Partner'),
(3, 'CloudNine Hosting', 'partners@cloudnine.example.com', 'Technology Partner');
INSERT INTO Sponsorship (Tournament_ID, Sponsor_ID) VALUES
(1, 1),
(1, 2),
(2, 1),
(2, 3);
INSERT INTO Prize (Prize_ID, Tournament_ID, Prize_Position, Amount, Description) VALUES
(1, 1, 1, 50000.00, 'Champion trophy and cash prize'),
(2, 1, 2, 25000.00, 'Runner-up medal and cash prize'),
(3, 1, 3, 10000.00, 'Third place cash prize'),
(4, 2, 1, 30000.00, 'Winner trophy and cash prize'),
(5, 2, 2, 15000.00, 'Runner-up cash prize');
