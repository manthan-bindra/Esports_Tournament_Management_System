-- Phase 2 complete MySQL table schema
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
