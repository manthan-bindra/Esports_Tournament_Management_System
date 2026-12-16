-- Phase 3 query examples for the esports_tournament schema
USE esports_tournament;

-- Tournament with its game
SELECT t.Tournament_ID,t.Name AS Tournament,g.Game_Name,t.Start_Date,t.End_Date,t.Duration_Days,t.Status
FROM Tournament t JOIN Game g ON g.Game_ID=t.Game_ID
ORDER BY t.Tournament_ID;

-- Registration with tournament and team
SELECT r.Registration_ID,t.Name AS Tournament,tm.Team_Name,r.Seed,r.Status
FROM Registration r JOIN Tournament t ON t.Tournament_ID=r.Tournament_ID
JOIN Team tm ON tm.Team_ID=r.Team_ID ORDER BY r.Registration_ID;

-- Active team rosters
SELECT tm.Team_Name,p.Full_Name,p.Username,m.Role
FROM Team_Membership m JOIN Team tm ON tm.Team_ID=m.Team_ID
JOIN Player p ON p.Player_ID=m.Player_ID WHERE m.Status='Active'
ORDER BY tm.Team_Name,m.Role,p.Full_Name;

-- Match schedule, participants and venue
SELECT m.Match_ID,t.Name AS Tournament,m.Round,tm.Team_Name,mt.Match_Role,v.Name AS Venue
FROM Matches m JOIN Tournament t ON t.Tournament_ID=m.Tournament_ID
JOIN Match_Team mt ON mt.Match_ID=m.Match_ID JOIN Team tm ON tm.Team_ID=mt.Team_ID
LEFT JOIN Venue v ON v.Venue_ID=m.Venue_ID ORDER BY m.Match_ID,mt.Match_Role;

-- Match results and winners
SELECT m.Match_ID,m.Round,r.Score,w.Team_Name AS Winner,r.Completion_Time
FROM Match_Result r JOIN Matches m ON m.Match_ID=r.Match_ID
JOIN Team w ON w.Team_ID=r.Winner_Team_ID ORDER BY m.Match_ID;

-- Prize pool per tournament
SELECT t.Name,COUNT(p.Prize_ID) AS Prize_Positions,SUM(p.Amount) AS Total_Prize_Pool
FROM Tournament t JOIN Prize p ON p.Tournament_ID=t.Tournament_ID
GROUP BY t.Tournament_ID,t.Name ORDER BY t.Tournament_ID;
