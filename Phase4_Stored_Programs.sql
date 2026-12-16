-- Phase 4 MySQL cursors, procedures, functions, and triggers
USE esports_tournament;

-- Program 1
DELIMITER $$
CREATE PROCEDURE sp_active_roster()
BEGIN
DECLARE done BOOL DEFAULT FALSE;
DECLARE v_team VARCHAR(100); DECLARE v_player VARCHAR(101);
DECLARE cur CURSOR FOR
SELECT t.Team_Name, CONCAT(p.First_Name,' ',p.Last_Name)
FROM Team_Membership m JOIN Team t USING(Team_ID)
JOIN Player p USING(Player_ID) WHERE m.Status='Active'
ORDER BY t.Team_Name,p.Last_Name;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=TRUE;
DECLARE EXIT HANDLER FOR SQLEXCEPTION RESIGNAL;
OPEN cur;
roster_loop: LOOP
FETCH cur INTO v_team,v_player;
IF done THEN LEAVE roster_loop; END IF;
SELECT v_team AS Team_Name,v_player AS Player_Name;
END LOOP;
CLOSE cur;
END$$
DELIMITER ;

-- Program 2
DELIMITER $$
CREATE PROCEDURE sp_prize_summaries()
BEGIN
DECLARE done BOOL DEFAULT FALSE; DECLARE v_name VARCHAR(100);
DECLARE v_count INT; DECLARE v_total DECIMAL(12,2);
DECLARE cur CURSOR FOR
SELECT t.Name,COUNT(p.Prize_ID),SUM(p.Amount)
FROM Tournament t JOIN Prize p USING(Tournament_ID)
GROUP BY t.Tournament_ID,t.Name ORDER BY t.Tournament_ID;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=TRUE;
DECLARE EXIT HANDLER FOR SQLEXCEPTION RESIGNAL;
OPEN cur;
summary_loop: LOOP
FETCH cur INTO v_name,v_count,v_total;
IF done THEN LEAVE summary_loop; END IF;
SELECT v_name AS Tournament,v_count AS Prize_Positions,
v_total AS Total_Prize_Pool;
END LOOP;
CLOSE cur;
END$$
DELIMITER ;

-- Program 3
DELIMITER $$
CREATE PROCEDURE sp_register_team(
IN p_tournament INT, IN p_team INT, IN p_seed INT,
OUT p_registration_id INT)
BEGIN
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN ROLLBACK; RESIGNAL; END;
START TRANSACTION;
IF p_seed IS NOT NULL AND p_seed<1 THEN
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Seed must be positive';
END IF;
INSERT INTO Registration(Tournament_ID,Team_ID,Registration_Date,Seed,Status)
VALUES(p_tournament,p_team,CURDATE(),p_seed,'Pending');
SET p_registration_id=LAST_INSERT_ID();
COMMIT;
END$$
DELIMITER ;

-- Program 4
DELIMITER $$
CREATE PROCEDURE sp_complete_match(
IN p_match INT, IN p_score VARCHAR(20), IN p_winner INT,
IN p_completed DATETIME)
BEGIN
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN ROLLBACK; RESIGNAL; END;
START TRANSACTION;
IF NOT EXISTS(SELECT 1 FROM Matches WHERE Match_ID=p_match) THEN
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Match does not exist';
END IF;
INSERT INTO Match_Result(Match_ID,Score,Winner_Team_ID,Completion_Time)
VALUES(p_match,p_score,p_winner,p_completed);
UPDATE Matches SET Status='Completed' WHERE Match_ID=p_match;
COMMIT;
END$$
DELIMITER ;

-- Program 5
DELIMITER $$
CREATE FUNCTION fn_tournament_days(p_tournament INT)
RETURNS INT DETERMINISTIC READS SQL DATA
BEGIN
DECLARE v_days INT;
SELECT DATEDIFF(End_Date,Start_Date)+1 INTO v_days
FROM Tournament WHERE Tournament_ID=p_tournament;
RETURN v_days;
END$$
DELIMITER ;

-- Program 6
DELIMITER $$
CREATE FUNCTION fn_prize_pool(p_tournament INT)
RETURNS DECIMAL(12,2) DETERMINISTIC READS SQL DATA
BEGIN
DECLARE v_total DECIMAL(12,2) DEFAULT 0;
SELECT COALESCE(SUM(Amount),0) INTO v_total
FROM Prize WHERE Tournament_ID=p_tournament;
RETURN v_total;
END$$
DELIMITER ;

-- Program 7
DELIMITER $$
CREATE TRIGGER bi_match_result_winner
BEFORE INSERT ON Match_Result FOR EACH ROW
BEGIN
IF NEW.Winner_Team_ID IS NOT NULL AND NOT EXISTS(
SELECT 1 FROM Match_Team
WHERE Match_ID=NEW.Match_ID AND Team_ID=NEW.Winner_Team_ID)
THEN SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT='Winner must be a team in this match';
END IF;
END$$
DELIMITER ;

-- Program 8
DELIMITER $$
CREATE TRIGGER bu_match_completed_result
BEFORE UPDATE ON Matches FOR EACH ROW
BEGIN
IF NEW.Status='Completed' AND OLD.Status<>'Completed'
AND NOT EXISTS(SELECT 1 FROM Match_Result
WHERE Match_ID=OLD.Match_ID)
THEN SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT='Completed match requires a result';
END IF;
END$$
DELIMITER ;

