# Design Document

By Mélanie Buisson

Video overview: <https://youtu.be/YkwkAFXzMmo>

## Scope

My database is designed to track job applications during a job search by centralizing all essential information.
As such, the database scope includes the following :

* Applications: containing basic informations of each application including the submission date, job title, company location (country), submission platform, contract type, and whether the position is remote.
* Tracking_steps: containing the status history of each application.
* Companies: including basic identification details such as the company's name and industry.
* Status: all possible statuses that an application can go through.
* Platforms: all platforms and job boards used to submit applications.
* Countries: all countries where companies are located.

Potential names and other information relating to recruiters are out of the scope.

## Functional Requirements

This database will support:
* CRUD operations for every table. Please note that the operation 'DELETE' or 'UPDATE' for the tracking_steps table is discouraged, in order to preserve the full history.
* Tracking all job applications through the `tracking_steps` table.
* Filter or search by company name, platform or current status.

However, the system will not support storing or managing any recruiters personal information or archive applications in the database.

## Representation
Entities are saved in SQlite tables with the following schema.

### Entities
The database called `applications_tracking.db` includes the following entities:

#### Companies

The `companies` table includes :

* `id` which is the unique id for each company set as an `INTEGER` with the `PRIMARY KEY` constraint applied, to ensure fast, automatic indexing and easy retrieval.
* `name` which is a `TEXT` representing the name of the company, set with the `NOT NULL` and `UNIQUE` constraint to prevent any duplicates.
* `industry` which is the industry field of the company, set as `TEXT`.

All the columns are required and therefore have the `NOT NULL` constraint except the column `industry` because it's a secondary information and is not required to identify a company.

#### Countries

the `countries` table includes :

* `id` which is the unique id for each country with the `PRIMARY KEY` constraint applied.
* `name` which is the name of the country where the application is submitted, set as `TEXT`, `NOT NULL` and `UNIQUE`constraint applied to avoid any duplicates.

#### Plarforms

The `platforms` table includes :

* `id` which is the unique id for each platform with the `PRIMARY KEY` constraint applied.
* `name` which is the name of the job board used to apply, set as `TEXT` and `UNIQUE`constraint applied to avoid any duplicates.

All the columns are required and therefore have the `NOT NULL` constraint.

#### Applications

The `applications` table includes :

* `id` which is the unique id for each application set as an `INTEGER` with the `PRIMARY KEY` constraint applied.
* `applied_date` representing the date the application has been submitted, set as `NUMERIC` with the `DEFAULT CURRENT_DATE`constraint.
* `job_title` representing the title of the job offer, set as `TEXT`.
* `company_id` representing the id of the company. set as `INTEGER`.
This column has the `FOREIGN KEY`constraint applied, referencing the `id` column in the `companies` table in order to ensure data integrity.
* `platform_id` representing the id of the platform used to apply, set as `INTEGER`.
This column has the `FOREIGN KEY`constraint applied, referencing the `id` column in the `platforms` table also in order to ensure data integrity.
* `contract_type` representing the type of the contract mentioned in the job offer, set as `TEXT`with a `CHECK IN` constraint applied to avoid any keying mistakes.
* `remote` which indicates whether the position supports remote work,  set as `BOOLEAN`(1 for yes, 0 for no) with the `DEFAULT 0`constraint.

All the column are required and therefore have the `NOT NULL` constraint.

Note that since the `company_id` is required, the company profil must be created beforehand in the `companies` table to obtain its ID.
The same applies to `platform_id`: the platform must already exist in the `platforms` table.

#### Status

The `status` table includes :

* `id` which is the unique id for each status, set as an `INTEGER` with the `PRIMARY KEY` constraint applied.
* `name` representing the name of the status, set as `TEXT` with the `UNIQUE` constraint applied to avoid any duplicates.

All the column are required and therefore have the `NOT NULL` constraint.

#### Tracking_steps

The `tracking_steps` table includes :

* `application_id` representing the id of the application, set as `INTEGER` with the `PRIMARY KEY` constraint applied.
This column has the `FOREIGN KEY`constraint applied, referencing the `id` column in the `applications` table.
* `status_id`representing the id of the current status of the application, set as `INTEGER`with the `PRIMARY KEY` constraint applied.
This column has the `FOREIGN KEY`constraint applied, referencing the `id` column in the `status` table.
* `last_updated` representing the date where the status has been updated, set as `NUMERIC` with a `DEFAULT CURRENT_DATE` applied.

All the column are required and therefore have the `NOT NULL` constraint.

I decided to create a joint `PRIMARY KEY` constraint with the column `application_id` and `status_id` for two reasons :
    1. An application cant go through the same status twice, to avoid duplicate status entries.
    2. It avoids adding an uncessary `id` column.

### Relationships

You can find below the entity relationship diagram describing the relationships between the entities on the database.

![ER Diagram](diagramat.png)

Each single application has a unique id with the following relationships :
* Applications-platforms is a one-to-many relationship.
Each application is related to a single platform, whereas a platform can have many applications.
* Applications-companies is a one-to-many relationship.
Each application is sent to one company, while a company can receive multiple applications. A user can submit multiple applications to the same company and as such, each application will receive its own unique ID.
* Applications-countries is a one-to-many relationship.
Each application is related to one country, whereas a country can be related to multiple applications.
* Applications-tracking steps is a one-to-many-relationship
An application can appear on multiple rows in the  `tracking_steps` but each row in `tracking_steps` corresponds to only one application.
This table tracks all the applications overall.
* Tracking steps-status is a one-to-many relationship.
Each row in the `tracking_steps` table is related to only one status, while a status can be related to multiple rows across the `tracking_steps`table.


## Optimizations

I decided to create the following optimizations :

### Views

* daily_board view
To save the user time and avoid daily queries with multiple join, I decided to create a view called "daily_board" which contains the following informations : submission date, job title, company'sname, current application status, the last date where the status has been updated and the platform where the application was submitted.

### Indexes
Because users usually type daily filter queries by company's name, status or platform's name, I decided to create the following two indexes in order to speed up searches:
* company_name_search index
* status_name_search index
* platform_name_search index

### Trigger
* tracking trigger
To save user time and protect data integrity, I decided to create the "tracking trigger" which automatically insert a new row into the `tracking_steps` table for each new row added to `applications` table.

## Limitations

My design focuses more on tracking applications than on recruiters contact or job description.
Moreover, it does not enforce chronological order or status transition rules on its own.
For exemple, an application can go from "rejected" to "interview" without having a constraint error.
As another exemple, if a user enters "sent" on March 15th and later enters "rejected" on March 5th (as a mistake), the database will not reject it.
Finally, even if deletions from the `tracking_steps` table are discouraged (in order to get back the full history), a user can still execute a DELETE command.
