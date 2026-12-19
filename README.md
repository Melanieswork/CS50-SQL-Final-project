# CS50-SQL-Final-project
SQLite database to track job applications, their statuses and history (CS50 SQL final project).

## Files
- `schema.sql`: creates the tables, indexes and views
- `queries.sql`: typical queries (add an application, update a status...)
- `DESIGN.md`: design choices and entity relationship diagram
- `diagramat.png`: the entity relationship diagram of the database
  ![Entity relationship diagram](diagramat.png)

## Main tables
- `applications`: each job application
- `companies`, `platforms`, `countries`: where and to whom I applied
- `status`: the possible statuses (sent, interview, rejected...)
- `tracking_steps`: history of the statuses of each application
- `daily_board` (view): the current status of every application

## Usage
Open the database with `sqlite3 job_tracker.db`, then run the queries from `queries.sql`.
