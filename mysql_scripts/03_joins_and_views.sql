Phase 5A (Deep Dive): Multi-Table JOINS & Reporting Views

File: mysql_scripts/03_joins_and_views.sql | Goal: Relational joins seekhna aur ek clean BI reporting layer banana.

1. State-Level Pollution Leaderboard (INNER JOIN): stations aur station_day tables ko join karke har state ka average aqi, total active monitoring days, aur ek din ka sabse kharab (worst) aqi nikalein.

2. Silent / Unreporting Stations (LEFT JOIN Anti-Join): stations table mein aise stations dhoondhein jinka station_day table mein ek bhi record nahi hai (ya ek bhi valid aqi reading nahi hai).

▸ SQL Focus: LEFT JOIN ... WHERE sd.station_id IS NULL

3. Inactive Station Leakage Check (INNER JOIN): Check karein ki kya kisi aise station ne jiska status = 'Inactive' hai, 2020 mein phir bhi readings bheji hain? Agar haan, to har aise station ke rows count karein.

4. City vs. Station Variance (3-Table JOIN): stations, station_day, aur city_day ko matching city aur record_date par join karein. Aise stations dhoondhein jinka daily aqi unki apni city ke daily average se 100 points se zyada tha.

5. Abstraction View Banayein (vw_clean_city_aqi): city_day par ek View banayein jo NULL AQI rows ko hataye, extreme sensor anomalies (aqi > 1000) ko exclude kare, aur 3 naye columns add kare: record_year, record_month, aur season.

6. Executive State Summary View (vw_state_monthly_severity): stations aur station_day ko join karke ek View banayein jo har state aur year-month ke hisaab se monthly average pm2_5, average aqi, aur 'Severe' days ka count dikhaye.

7. Views Ko Query aur Verify Karein: Dono Views par query chalakar 2019 ke top 5 sabse kharab state-months nikalein — bina final query mein ek bhi JOIN likhe.

Phase 5B (Deep Dive): Automated Stored Procedures

File: mysql_scripts/04_stored_procedures.sql | Goal: Baar-baar use hone wala (reusable) aur parameterized SQL automation banana.

1. Parameterized City-Year Report (IN Parameters): get_city_aqi_report(IN p_city VARCHAR(50), IN p_year INT) naam ka procedure banayein jo us city aur saal ka monthly average aqi, average pm2_5, max aqi, aur total Severe days return kare.

▸ Syntax Tip: CREATE PROCEDURE se pehle DELIMITER // 

lagayein aur procedure khatam hone ke baad wapas DELIMITER;


set karein.

2. Dynamic Risk Classifier (IN + OUT Parameters + IF-ELSE): classify_city_risk(IN p_city VARCHAR(50), IN p_year INT, OUT p_risk_level VARCHAR(30)) banayein jo city ka saal bhar ka average aqi nikale aur p_risk_level set kare: 'Safe' (≤100), 'Action Required' (101–250), ya 'Public Health Emergency' (>250).

3. Lockdown Comparison Procedure: compare_lockdown_city(IN p_city VARCHAR(50)) banayein jo March–May 2019 vs. March–May 2020 ka average aqi aamne-saamne (side-by-side) dikhaye aur saath mein kitne percentage drop (kami) aayi wo bhi bataye.

4. Sabhi Procedures Ko Run aur Verify Karein: Har procedure ko 'Delhi' aur 'Bengaluru' ke liye call karein (jaise: CALL classify_city_risk('Delhi', 2019, @risk);

SELECT @risk;


) aur unke outputs note karein.

Phase 5C (Deep Dive): ACID Transactions & Data Recovery

File: mysql_scripts/05_acid_transactions.sql | Goal: Bina data loss ke bulk updates aur rollback recovery ki practice karna.

1. Audit Log Table Banayein: aqi_audit_log naam ka table banayein jisme log_id (AUTO_INCREMENT PRIMARY KEY), action_type, affected_rows, notes, aur logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP columns hon.

2. Galti Simulate Karein aur Full ROLLBACK Karein: Autocommit band karein (SET autocommit = 0;

), START TRANSACTION;

chalayein,
aur jaan - boojhkar ek galat
UPDATE chalayein jisme Delhi ke sabhi stations ko 'Decommissioned' kar dein.SELECT se kharab hua data dekhein,
phir
ROLLBACK;


chalakar confirm karein ki data 100% wapas pehle jaisa ho gaya.

3. SAVEPOINT Se Partial Recovery Karein: Ek naye transaction mein: (a) blank statuses ko 'Under Review' update karein, (b) SAVEPOINT sp_after_status banayein, (c) kisi station par galti se DELETE ya galat update chalayein, (d) ROLLBACK TO sp_after_status;

chalakar sirf step (c) ko undo karein, aur (e) step (a) ko COMMIT;


karke save kar dein.

4. Atomic Clean-Up + Audit COMMIT: Ek hi atomic transaction mein, staging copy (ya city_day) ke extreme sensor spikes (aqi > 1000) ko NULL update karein AUR saath hi aqi_audit_log mein uski summary entry insert karein, phir COMMIT karein.