# CAD Request Tracker

A request and escalation tracker for internal teams, built with Ruby on Rails for my Cloud Application Development project (BSc in Computing, National College of Ireland).

Live app: https://cad-request-tracker-85ca1739c23b.herokuapp.com/

GitHub: https://github.com/lmadandrade/cad-request-tracker

## What the app does

An employee raises a ticket (a request or an escalation) for a department: IT, HR, Finance, Operations or Compliance. Each ticket has a title, description, category and severity (Low, Normal, High or Critical).

- Full CRUD on tickets, with validations so incomplete tickets or values outside the allowed lists are refused.
- Statuses: Open, In progress, Pending, Resolved and Rejected. Rejecting a ticket needs a reason, and the reason is also added to the conversation.
- Claim: a reviewer claims an open ticket, which saves their name and moves it to In progress.
- Conversation: requester and reviewer send messages on the ticket. A reviewer reply moves it to Pending, and a requester reply moves it back to In progress or reopens a closed ticket.
- Status history: every status change is saved with the old status, the new status and the reason. This uses the Observer pattern: the ticket tells its observers when the status changes, and the StatusHistory class saves the history line.
- Role menu: the navbar has a Reviewer / Requester menu. A requester types their name, which is saved on the tickets they submit, and reviewer actions are blocked for them. This is a simulated role kept in the session, there is no real login.

## My own gem: deadline_clock

The gem lives in `gems/deadline_clock` and is loaded from the Gemfile with a path. It works out when a ticket is due counting only working hours (Monday to Friday, 9:00 to 17:00), so nights and weekends do not use up any time. Each severity gets a number of working hours (Critical 4, High 8, Normal 24, Low 40). The gem also gives the deadline status at a given time: On track, At risk (less than a quarter of the time left) or Overdue.

## Tech stack

- Ruby 4.0.10
- Rails 8.1.4.1
- PostgreSQL
- Bootstrap 5.3 (from the CDN), with layouts and partials
- Minitest for the tests, RuboCop for the style check
- GitHub Actions for CI, Heroku for deployment

## Running it locally

You need Ruby 4.0.10 and PostgreSQL running. From the project folder:

```bash
bundle install
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed
bin/rails server
```

Then open http://localhost:3000. The seed adds demo tickets for every department, severity and status.

## Tests and style check

```bash
bin/rails test
bin/rubocop
```

There are 104 tests: unit tests for the gem and the models, controller tests and integration tests for the full ticket flow and the roles.

## CI/CD

Every push to `main` runs the GitHub Actions workflow in `.github/workflows/ci.yml`: security scans (Brakeman, bundler-audit, importmap audit), the RuboCop lint, the tests and the system tests. Heroku is connected to the GitHub repo and deploys `main` automatically only after CI passes. The release step runs the database migrations on each deploy.

## Known limitations

- Roles are simulated with a menu, there is no real login or user accounts.
- The deadline clock does not know about bank holidays.
- A Pending ticket shows as Paused, but the due date does not stop moving yet (the pause rule is not built).
- Departments and categories are fixed lists in the code, not database tables.

## Project structure

- `app/models`: Ticket, Message, StatusChange and StatusHistory (the observer)
- `app/controllers`: tickets, messages and roles
- `app/views`: the layout, navbar, flash and ticket partials
- `gems/deadline_clock`: my own gem for the working hours due date
- `db/seeds.rb`: demo tickets
- `test`: model, gem, controller and integration tests
- `.github/workflows/ci.yml`: the CI pipeline
