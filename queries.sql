--1 Insert a new company
INSERT INTO "companies" ("name", "industry")
VALUES ('moodz', 'retail');

--2 Insert a new country
INSERT INTO "countries" ("name")
VALUES ('dubai');

--3 Insert a new platform
INSERT INTO "platforms" ("name")
VALUES ('hellowork');

--4 Insert a new application
INSERT INTO "applications" ("applied_date", "job_title", "company_id", "country_id", "platform_id", "contract_type","is_remote")
VALUES (
CURRENT_DATE,
'business analyst marketing',
(SELECT "id" FROM "companies" WHERE "name" = 'moodz'),
(SELECT "id" FROM "countries" WHERE "name" = 'france'),
(SELECT "id" FROM "platforms" WHERE "name"='welcome to the jungle'),
'apprenticeship',
1);

--5 Give a new status
INSERT INTO "tracking_steps" ("application_id", "status_id", "last_updated")
VALUES (
    (SELECT "id" FROM "applications" WHERE "company_id" = (
        SELECT "id" FROM "companies" WHERE "name" = 'moodz')),
    (SELECT "id" FROM "status" WHERE "name" = 'rejected'),
    '2026-12-19'
);

--6 See the dashboard (current status of every application)
SELECT * FROM "daily_board";

--7 Find the companies where I had an interview with
SELECT DISTINCT "company_name"
FROM "daily_board"
WHERE "current_status" = 'interview';

--8 Find the applications that are still waiting for an answer
SELECT *
FROM "daily_board"
WHERE "current_status" IN ('sent', 'ghosted');

--9 Count applications per platform
SELECT "platforms"."name" AS "platform", COUNT("applications"."id") AS "nb_applications"
FROM "applications"
JOIN "platforms" ON "platforms"."id" = "applications"."platform_id"
GROUP BY "platforms"."id"
ORDER BY "nb_applications" DESC;

--10 Calculate my response rate
SELECT ROUND(
    100.0 * SUM("current_status" NOT IN ('sent', 'ghosted')) / COUNT(*),
    1
) AS "response_rate_percent"
FROM "daily_board";

--11 See the full history of one application
SELECT "companies"."name" AS "company", "status"."name" AS "status", "tracking_steps"."last_updated"
FROM "tracking_steps"
JOIN "status" ON "status"."id" = "tracking_steps"."status_id"
JOIN "applications" ON "applications"."id" = "tracking_steps"."application_id"
JOIN "companies" ON "companies"."id" = "applications"."company_id"
WHERE "tracking_steps"."application_id" = 1
ORDER BY "tracking_steps"."last_updated";
