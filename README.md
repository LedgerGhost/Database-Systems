Pulse University Music Festival Database
========================================

Overview
--------
This MySQL database was developed for the “Databases” course (6th semester, School of ECE, NTUA, 2024–2025).  
It models music festivals for the fictional company Pulse University, covering:
  • Festivals, locations, stages, events & performances  
  • Artists (solo & bands) and genres/sub-genres  
  • Staff, equipment & personnel assignments  
  • Visitors, tickets, resales & interest queues  
  • Ratings and feedback  
Business rules are enforced via foreign-key constraints and triggers.

Repository Structure
--------------------
/diagrams  
  er.pdf           E/R diagram  
  relational.pdf   Relational schema diagram  

/ sql  
  install.sql      Schema & trigger creation  
  load.sql         Sample data load  
  Q01.sql–Q15.sql  Example queries  
  Q01_out.txt–Q15_out.txt  Query results  
/ docs  
  report.pdf       Detailed report 

Data & Dependencies
-------------------
• 10 festivals, 30 stages, 60 artists/bands, 260 performances, 800 tickets  
• Lookup tables (e.g. genres, ticket categories, payment methods, staff roles) replace CHECK constraints to allow dynamic additions  
• Data must be inserted in a specific order to respect FK and trigger dependencies (see flow diagram inside doc)  

Quick Start
-----------  
1. Create schema & triggers  
   mysql -u root -p < sql/install.sql  

2. Load sample data  
   mysql -u root -p pulse_university < sql/load.sql  

3. Run an example query  
   mysql -u root -p pulse_university < sql/Q05.sql  

Assumptions & Notes
-------------------
• Lookup tables replace static CHECK constraints for flexibility  
• Minimum security/support staff set to 5%/2% of stage capacity  
• Bands and individual artists treated as separate performers  
• Tickets can’t be canceled or edited, only resold via FIFO queue after full sell-out  \
• Ticket `visitor_id` may only be changed if `is_scanned = FALSE`; once scanned, visitor info is locked  
• Resale & interest queues open only when event is sold out
• Several entities (e.g., Visitor, Artist, Ticket) include `image_link` and `image_description` attributes to store media references and descriptive text    
• See report.docx for full design rationale, assumptions and technical details  

Requirements
------------
• MySQL 8.0 or later  
• User with CREATE/INSERT/ALTER privileges

