# Pulse University Music Festival Database

## Overview

This repository contains a MySQL database project developed for the 6th semester
Database Systems course at the School of Electrical and Computer Engineering,
NTUA, during the 2024-2025 academic year.

The project models the data and business rules of a fictional music festival
organization, Pulse University. It is designed as a relational database system
for managing festivals, stages, performers, staff, tickets, resale workflows,
visitor attendance, and post-event ratings.

The implementation is not limited to table creation. A significant part of the
project is implemented through relational constraints, indexes, lookup tables,
and triggers that enforce scheduling, ticketing, staffing, resale, and rating
rules directly inside the database.

## Project Scope

The database supports the following core areas:

- Festival planning across years, locations, stages, and event days
- Artist and band management, including genres, subgenres, and band membership
- Performance scheduling with duration limits, breaks, and overlap prevention
- Stage equipment and personnel assignment
- Visitor registration, ticket ownership, ticket scanning, and payment tracking
- Sold-out event handling through ticket resale and buyer interest queues
- Visitor ratings for attended performances
- Analytical SQL queries for revenue, participation, staffing, attendance, and
  genre trends

## Repository Structure

```text
.
|-- diagrams/
|   |-- er.pdf              # Entity-relationship diagram
|   `-- relational.pdf      # Relational schema diagram
|-- docs/
|   `-- report.docx         # Full project report and design rationale
|-- sql/
|   |-- install.sql         # Schema, constraints, indexes, and triggers
|   |-- load.sql            # Sample data population script
|   |-- Q01.sql ... Q15.sql # Analytical queries
|   `-- Q01_out.txt ...     # Expected query outputs
`-- README.md
```

## Database Design

The schema is centered on festivals and their scheduled events. Each festival
has a location, a year, a start date, and a duration in days. Events take place
on stages, and each event contains one or more performances. Performances are
linked to artists or bands through an associative table.

The model separates stable reference data into lookup tables instead of relying
only on hard-coded enumerations. Examples include:

- `EquipmentCategory`
- `PersonnelCategory`
- `ExperienceLevel`
- `Genre`
- `SubGenre`
- `PerformanceType`
- `TicketCategory`
- `PaymentMethod`

This design makes the schema easier to extend. New personnel categories, payment
methods, music genres, or ticket types can be inserted as data without changing
the table definitions.

## Main Entities

### Festival, Location, Stage, and Event

The festival subsystem stores where and when each festival takes place. Stages
belong to locations and define capacity limits that are later used by ticketing
and staffing rules. Events connect festivals to stages on specific dates.

Important modeled rules include:

- A festival is associated with a location and year.
- Event dates must fall inside the festival date range.
- Stage capacity controls maximum ticket sales.
- VIP ticket sales are limited to a percentage of stage capacity.

### Artists, Bands, Genres, and Performances

Artists and bands are stored in the `Artist` table, with `is_band` identifying
band records. Band membership is represented through `BandMember`, which links
band artists to individual artist members.

Genre information is normalized through `Genre`, `SubGenre`, `Artist_Genre`,
and `Artist_SubGenre`. A trigger prevents assigning a subgenre to an artist
unless that subgenre belongs to one of the artist's registered main genres.

Performances are scheduled inside events and include:

- Start and end timestamps
- Calculated duration
- Mandatory break time
- Performance type, such as warm-up or regular appearance
- A one-to-one assignment between a performance and its performing artist or band

### Personnel and Equipment

Personnel records describe staff members, their roles, categories, and
experience levels. Staff are assigned to events through `Event_Personnel`.

The database enforces minimum staffing requirements based on stage capacity:

- Security staff: at least 5% of stage capacity
- Support staff: at least 2% of stage capacity
- Technical staffing is also analyzed by query logic

Equipment is categorized and assigned to stages, allowing each stage to maintain
its own technical setup.

### Tickets, Visitors, Resales, and Ratings

Visitors can purchase tickets for events. Tickets include an EAN-13 code, ticket
category, payment method, cost, purchase date, and scan status.

The resale subsystem is modeled with two tables:

- `ResaleQueue`: tickets listed for resale
- `BuyerInterest`: visitors waiting for tickets, either for a specific ticket or
  for an event/category combination

Ratings are stored per visitor and performance. Each rating includes separate
scores for artist performance, sound and lighting, stage presence, organization,
and overall impression.

## Integrity Rules and Trigger Logic

The project uses foreign keys, unique constraints, check constraints, indexes,
and triggers to protect the consistency of the database. The trigger layer is
one of the most important parts of the implementation.

### Scheduling Rules

The database prevents inconsistent festival and performance schedules:

- Events must be scheduled within the festival's active date range.
- Performances must occur on the same date as their event.
- Performances cannot extend beyond the event day.
- Performance duration must match the difference between start and end time.
- Performances are limited to a maximum duration of 180 minutes.
- Breaks must be between 5 and 30 minutes.
- Performances on the same stage and date cannot overlap.
- The same artist cannot be assigned to overlapping performances.
- Artists cannot repeatedly appear in the same festival beyond the configured
  consecutive-year restriction.

### Ticketing Rules

Ticket behavior is controlled by capacity, category, pricing, and immutability
rules:

- Ticket sales cannot exceed stage capacity.
- VIP tickets cannot exceed 10% of stage capacity.
- A visitor can own only one ticket for the same event.
- Ticket prices must remain consistent for the same event and ticket category.
- Ticket prices must differ across different days of the same festival.
- Tickets cannot be deleted.
- After scanning, ticket data is locked.
- Future event tickets cannot be scanned before the event date.
- Only limited fields, such as `visitor_id` and `is_scanned`, may be updated
  before a ticket is activated.

### Resale and Buyer Interest Rules

The resale workflow is implemented as a controlled queue mechanism:

- Tickets can enter the resale queue only after the event is sold out.
- Buyer interest can be registered only for sold-out events.
- Used or scanned tickets cannot be resold.
- A visitor who already owns a ticket for an event cannot register buyer
  interest for that event.
- Buyer interest and resale queue entries are matched in FIFO order.
- When a match is found, ticket ownership is reassigned automatically.
- Resale queue rows cannot be updated after insertion.
- Buyer interest rows cannot be updated after insertion.

### Rating Rules

Ratings are tied to real attendance:

- A visitor can rate a performance only if they have a scanned ticket for the
  event containing that performance.
- Each visitor can rate a performance only once.
- Rating scores are constrained to the range 1-5.

## Sample Data

The included load script populates the database with a substantial sample
dataset. The original project data set includes:

- 10 festivals
- 30 stages
- 60 artists and bands
- 260 performances
- 800 tickets

The data is inserted in a dependency-aware order so that foreign keys and
triggers are respected during loading.

## Analytical Queries

The repository includes 15 SQL query files and their expected outputs. These
queries demonstrate reporting and analysis over the relational model.

| File | Purpose |
| --- | --- |
| `Q01.sql` | Calculates festival income by payment method and total income. |
| `Q02.sql` | Checks whether artists of a selected genre participated in a selected year. |
| `Q03.sql` | Finds artists with more than two warm-up performances in the same festival. |
| `Q04.sql` | Computes average performance and overall impression scores for a selected artist. |
| `Q04_alternative.sql` | Provides an alternative execution plan for Query 4 using optimizer settings and index hints. |
| `Q05.sql` | Finds young artists with the highest number of festival participations. |
| `Q06.sql` | Lists ratings for performances watched by a selected visitor. |
| `Q07.sql` | Finds the festival with the lowest average technical staff experience level. |
| `Q08.sql` | Lists support personnel available on a selected date. |
| `Q09.sql` | Finds visitor pairs with the same attendance count in the same festival year. |
| `Q10.sql` | Finds the three most common pairs of genres appearing together in performances. |
| `Q11.sql` | Finds artists with significantly fewer participations than the most active artist. |
| `Q12.sql` | Calculates required staff counts per event date based on stage capacity. |
| `Q13.sql` | Finds artists who have performed in at least three continents. |
| `Q14.sql` | Finds genres with the same number of appearances in consecutive years. |
| `Q15.sql` | Returns the top visitor-artist rating totals. |

Some queries contain inline constants, such as a selected year, genre,
`artist_id`, or `visitor_id`. These can be edited directly in the query files
before execution.

## Requirements

- MySQL 8.0 or later
- A MySQL user with privileges to create databases, create tables, create
  triggers, insert data, and run queries

## Installation and Usage

From the repository root, run the schema installation script:

```bash
mysql -u root -p < sql/install.sql
```

Load the sample data:

```bash
mysql -u root -p pulse_university < sql/load.sql
```

Run an example query:

```bash
mysql -u root -p pulse_university < sql/Q05.sql
```

Save a query result to a file:

```bash
mysql -u root -p pulse_university < sql/Q05.sql > sql/Q05_out.txt
```

## Recommended Execution Order

1. Run `sql/install.sql` to create the `pulse_university` database, tables,
   indexes, constraints, and triggers.
2. Run `sql/load.sql` to insert the lookup data and sample records.
3. Run `sql/Q01.sql` through `sql/Q15.sql` to reproduce the analytical outputs.
4. Compare generated outputs with the included `Q*_out.txt` files.

## Design Assumptions

- Lookup tables are preferred over static enum-like constraints for values that
  may need future extension.
- Bands and solo artists are represented in the same `Artist` table.
- A band is treated as a performer independently from its members.
- Ticket cancellation is not supported; resale is the intended ownership
  transfer mechanism.
- Resale and buyer interest queues become available only after an event is sold
  out.
- Scanned tickets represent activated attendance and cannot be freely modified.
- Ratings are valid only from visitors who actually attended the relevant event.
- Several entities include `image_link` and `image_description` columns so media
  references can be stored without embedding binary files in the database.

## Documentation

Additional project documentation is available in:

- `docs/report.docx`
- `diagrams/er.pdf`
- `diagrams/relational.pdf`

The report contains the full design rationale, assumptions, schema explanation,
and supporting diagrams.

## Notes for GitHub

GitHub displays `README.md` automatically on the repository front page. After
editing this file, commit and push it with:

```bash
git add README.md
git commit -m "Improve project README"
git push
```
