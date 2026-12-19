
-- Represent the companies receiving applications.
CREATE TABLE "companies" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    "industry" TEXT,
PRIMARY KEY ("id")
);

-- Represent the countries where applications are submitted.
CREATE TABLE "countries" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
PRIMARY KEY("id")
);

-- Represent the platforms and job boards used to apply.
CREATE TABLE "platforms" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
PRIMARY KEY ("id")
);

-- Represent the unique possible status of each application.
CREATE TABLE "status" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
PRIMARY KEY ("id")
);

-- Represent individual job applications.
CREATE TABLE "applications" (
    "id" INTEGER,
    "applied_date" NUMERIC NOT NULL DEFAULT CURRENT_DATE,
    "job_title" TEXT NOT NULL,
    "company_id" INTEGER NOT NULL,
    "country_id" INTEGER NOT NULL,
    "platform_id" INTEGER NOT NULL,
    "contract_type" TEXT NOT NULL CHECK("contract_type" IN ('permanent','fixed_term','temporary', 'internship', 'apprenticeship', 'freelance')),
    "is_remote" BOOLEAN DEFAULT 0,
PRIMARY KEY ("id"),
FOREIGN key ("company_id") REFERENCES "companies"("id"),
FOREIGN key ("country_id") REFERENCES "countries"("id"),
FOREIGN key ("platform_id") REFERENCES "platforms"("id")
);

--Represent the status history and timeline of each application.
CREATE TABLE "tracking_steps" (
    "application_id" INTEGER NOT NULL,
    "status_id" INTEGER NOT NULL,
    "last_updated" NUMERIC NOT NULL DEFAULT CURRENT_DATE,
PRIMARY KEY("application_id", "status_id"),
FOREIGN KEY ("application_id") REFERENCES "applications"("id"),
FOREIGN KEY ("status_id") REFERENCES "status"("id")
);

--Create views to merge data
CREATE VIEW "daily_board" AS
SELECT "applications"."applied_date", "applications"."job_title", "companies"."name" AS 'company_name', "countries"."name" AS 'country',
"status"."name" AS 'current_status',"platforms"."name" AS 'platform'
FROM "applications"
JOIN "companies" ON "applications"."company_id" = "companies"."id"
JOIN "platforms" ON "applications"."platform_id" = "platforms"."id"
JOIN "tracking_steps" ON "applications"."id"  = "tracking_steps"."application_id"
JOIN "status" ON "tracking_steps"."status_id" = "status"."id"
JOIN "countries" ON "countries"."id" = "applications"."country_id"
ORDER BY "tracking_steps"."last_updated" DESC, "applications"."applied_date" DESC;

--Create indexes to speed daily research
CREATE INDEX "status_name_search" ON "status" ("name");
CREATE INDEX "company_name_search" ON "companies"("name");
CREATE INDEX "platform_name_search" ON "platforms"("name");

-- Create a trigger that automatically insert a new row into "tracking_steps" whenever a new row is added to "applications".
CREATE TRIGGER "tracking"
AFTER INSERT ON "applications"
FOR EACH ROW
BEGIN
    INSERT INTO "tracking_steps" ("application_id", "status_id", "last_updated")
    VALUES (
    NEW."id",
        (SELECT "id" FROM "status" WHERE "name" = 'sent'),
    CURRENT_DATE
            );
END;

