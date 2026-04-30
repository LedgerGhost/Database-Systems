
Create Database IF NOT EXISTS pulse_university;
USE pulse_university;
-- Location table (τοποθεσία)
CREATE TABLE Location (
    location_id INT PRIMARY KEY AUTO_INCREMENT,
    address VARCHAR(255) NOT NULL,
    geographical_latitude DECIMAL(9,6),
    geographical_longitude DECIMAL(9,6),
    city VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL,
    continent VARCHAR(100) NOT NULL
);

-- Festival table (φεστιβάλ)
CREATE TABLE Festival (
    festival_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    year INT NOT NULL, -- pay attention here
    location_id INT NOT NULL,
    festival_start_date DATE NOT NULL,
    days_count INT NOT NULL,
    image_link VARCHAR(255),
    image_description TEXT,
    FOREIGN KEY (location_id) REFERENCES Location(location_id),
    UNIQUE (name, year, location_id)
);

-- Building/Stage table (κτίριο/σκηνή)
CREATE TABLE Stage (
    stage_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    capacity INT NOT NULL,
    location_id INT,
    image_link VARCHAR(255),
    image_description TEXT,
    FOREIGN KEY (location_id) REFERENCES Location(location_id)
);


-- Event table (παραστάσεις)
CREATE TABLE Event (
    event_id INT PRIMARY KEY AUTO_INCREMENT,
    festival_id INT NOT NULL,
    stage_id INT NOT NULL,
    event_date DATE NOT NULL,
    tickets_sold INT DEFAULT 0,
    vip_tickets_sold INT DEFAULT 0,
    FOREIGN KEY (festival_id) REFERENCES Festival(festival_id),
    FOREIGN KEY (stage_id) REFERENCES Stage(stage_id),
    INDEX idx_event_festival (festival_id) -- this index is added so we clarify the name because we had a UNIQUE() before
                                           -- and we needed to drop that since it was incorrect
);

CREATE TABLE EquipmentCategory (
  category_id   INT AUTO_INCREMENT PRIMARY KEY,
  category_key  VARCHAR(50) NOT NULL UNIQUE
);



-- Equipment table (τεχνικό εξοπλισμό)
CREATE TABLE Equipment (
    equipment_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    category_id INT NOT NULL,
    description TEXT,
    quantity INT NOT NULL,
    stage_id INT NOT NULL,
    image_link VARCHAR(255),
    image_description TEXT,
    FOREIGN KEY (category_id) REFERENCES EquipmentCategory(category_id),
    FOREIGN KEY (stage_id) REFERENCES Stage(stage_id)
);

-- Personnel Categories (Enum-like table)
CREATE TABLE PersonnelCategory (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) UNIQUE NOT NULL
);



-- Experience Level (Enum-like table)
CREATE TABLE ExperienceLevel (
    level_id INT PRIMARY KEY AUTO_INCREMENT,
    level_name VARCHAR(50) UNIQUE NOT NULL,
    level_order INT NOT NULL
);


-- Personnel table (προσωπικό)
CREATE TABLE Personnel (
    personnel_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    age INT,
    role VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    experience_level_id INT NOT NULL,
    image_link VARCHAR(255),
    image_description TEXT,
    FOREIGN KEY (category_id) REFERENCES PersonnelCategory(category_id),
    FOREIGN KEY (experience_level_id) REFERENCES ExperienceLevel(level_id)
);

-- Personnel assignment to events
CREATE TABLE Event_Personnel (
    event_id INT NOT NULL,
    personnel_id INT NOT NULL,
    PRIMARY KEY (event_id, personnel_id),
    FOREIGN KEY (event_id) REFERENCES Event(event_id),
    FOREIGN KEY (personnel_id) REFERENCES Personnel(personnel_id)
);

-- Music Genre (μουσικά είδη)
CREATE TABLE Genre (
    genre_id INT PRIMARY KEY AUTO_INCREMENT,
    genre_name VARCHAR(100) UNIQUE NOT NULL
);

-- Music SubGenre (μουσικά υποείδη)
CREATE TABLE SubGenre (
    subgenre_id INT PRIMARY KEY AUTO_INCREMENT,
    subgenre_name VARCHAR(100) NOT NULL,
    genre_id INT NOT NULL,
    FOREIGN KEY (genre_id) REFERENCES Genre(genre_id),
    UNIQUE (subgenre_name, genre_id)
);

-- Artist/Band table (καλλιτέχνες/συγκροτήματα)
CREATE TABLE Artist (
    artist_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    is_band BOOLEAN NOT NULL DEFAULT FALSE,
    artist_username VARCHAR(255) UNIQUE,
    date_of_birth DATE,
    webpage VARCHAR(255),
    instagram_link VARCHAR(255),
    image_link VARCHAR(255),
    image_description TEXT
    );

-- Band members (for bands)
CREATE TABLE BandMember (
    band_id INT NOT NULL,
    member_id INT NOT NULL,
    joined_date DATE,
    left_date DATE,
    PRIMARY KEY (band_id, member_id),
    FOREIGN KEY (band_id) REFERENCES Artist(artist_id),
    FOREIGN KEY (member_id) REFERENCES Artist(artist_id),
    CHECK (band_id != member_id)
);

-- Artist Genres
CREATE TABLE Artist_Genre (
    artist_id INT NOT NULL,
    genre_id INT NOT NULL,
    PRIMARY KEY (artist_id, genre_id),
    FOREIGN KEY (artist_id) REFERENCES Artist(artist_id),
    FOREIGN KEY (genre_id) REFERENCES Genre(genre_id)
);

-- Artist SubGenres
CREATE TABLE Artist_SubGenre (
    artist_id INT NOT NULL,
    subgenre_id INT NOT NULL,
    PRIMARY KEY (artist_id, subgenre_id),
    FOREIGN KEY (artist_id) REFERENCES Artist(artist_id),
    FOREIGN KEY (subgenre_id) REFERENCES SubGenre(subgenre_id)
);

-- Performance types (Enum-like table)
CREATE TABLE PerformanceType (
    type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(50) UNIQUE NOT NULL
);



-- Performance table (εμφανίσεις)
CREATE TABLE Performance (
    performance_id INT PRIMARY KEY AUTO_INCREMENT,
    event_id INT NOT NULL,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL,
    duration_minutes INT NOT NULL,
    break INT NOT NULL DEFAULT 5, -- the query for this is below the table too
    type_id INT NOT NULL,
    FOREIGN KEY (event_id) REFERENCES Event(event_id),
    FOREIGN KEY (type_id) REFERENCES PerformanceType(type_id),
    CHECK (duration_minutes = TIMESTAMPDIFF(MINUTE, start_time, end_time) AND duration_minutes <= 180 AND end_time> start_time), -- Max performance duration is 3 hours
    UNIQUE(event_id , start_time), -- this change was made with the query below
    CONSTRAINT check_break_in_bounds CHECK(break>=5 AND break<=30)
);


-- important for the trigger of the seriality of the performances and the breaks :)
    CREATE INDEX idx_performance_event_times ON Performance(event_id, start_time, end_time);
    CREATE INDEX idx_perf_event_start  ON Performance (event_id , start_time);
    CREATE INDEX idx_perf_event_end    ON Performance (event_id , end_time);

-- Artist Performance (linking artists to performances)
CREATE TABLE Artist_Performance (
    artist_id INT NOT NULL,
    performance_id INT NOT NULL,
    PRIMARY KEY (artist_id, performance_id),
    UNIQUE (performance_id),
    FOREIGN KEY (artist_id) REFERENCES Artist(artist_id),
    FOREIGN KEY (performance_id) REFERENCES Performance(performance_id)
);

-- Visitor/Customer table (επισκέπτες)
CREATE TABLE Visitor (
    visitor_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(255) NOT NULL,
    last_name VARCHAR(255) NOT NULL,
    age INT,
    email VARCHAR(255),
    phone_number VARCHAR(20),
    image_link VARCHAR(255),
    image_description TEXT
);

-- Ticket categories (Enum-like table)
CREATE TABLE TicketCategory (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(50) UNIQUE NOT NULL
);

-- Payment Methods (instead of ENUM)
CREATE TABLE PaymentMethod (
    payment_method_id INT PRIMARY KEY AUTO_INCREMENT,
    method_name VARCHAR(50) UNIQUE NOT NULL
);

-- Ticket table (εισιτήρια)
CREATE TABLE Ticket (
    ticket_id INT PRIMARY KEY AUTO_INCREMENT,
    ean13_code VARCHAR(13) UNIQUE NOT NULL,
    event_id INT NOT NULL,
    visitor_id INT NOT NULL,
    category_id INT NOT NULL,
    purchase_date DATE NOT NULL,
    cost DECIMAL(10,2) NOT NULL,
    payment_method_id INT NOT NULL,
    is_scanned BOOLEAN DEFAULT FALSE,
    image_link VARCHAR(255),
    image_description TEXT,
    FOREIGN KEY (event_id) REFERENCES Event(event_id),
    FOREIGN KEY (visitor_id) REFERENCES Visitor(visitor_id),
    FOREIGN KEY (category_id) REFERENCES TicketCategory(category_id),
    FOREIGN KEY (payment_method_id) REFERENCES PaymentMethod(payment_method_id)
);

-- Resale Queue table (ουρά μεταπώλησης)
CREATE TABLE ResaleQueue (
    queue_id INT PRIMARY KEY AUTO_INCREMENT,
    ticket_id INT UNIQUE NOT NULL,
    listed_date DATETIME NOT NULL,
    original_price DECIMAL(10,2) NOT NULL,
    is_sold BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (ticket_id) REFERENCES Ticket(ticket_id)
);

-- Buyer Interest table (ενδιαφερόμενοι αγοραστές)
CREATE TABLE BuyerInterest (
    interest_id INT PRIMARY KEY AUTO_INCREMENT,
    visitor_id INT NOT NULL,
    event_id INT,
    ticket_category_id INT,
    specific_ticket_id INT,
    interest_date DATETIME NOT NULL,
    additional_notes TEXT,
    FOREIGN KEY (visitor_id) REFERENCES Visitor(visitor_id),
    FOREIGN KEY (event_id) REFERENCES Event(event_id),
    FOREIGN KEY (ticket_category_id) REFERENCES TicketCategory(category_id),
    FOREIGN KEY (specific_ticket_id) REFERENCES Ticket(ticket_id),
    CHECK ((event_id IS NOT NULL AND ticket_category_id IS NOT NULL) OR specific_ticket_id IS NOT NULL)
);

-- Create the new Rating table with all criteria as columns
CREATE TABLE Rating (
    rating_id INT PRIMARY KEY AUTO_INCREMENT,
    visitor_id INT NOT NULL,
    performance_id INT NOT NULL,
    artist_performance_score INT NOT NULL CHECK (artist_performance_score >= 1 AND artist_performance_score <= 5),
    sound_lighting_score INT NOT NULL CHECK (sound_lighting_score >= 1 AND sound_lighting_score <= 5),
    stage_presence_score INT NOT NULL CHECK (stage_presence_score >= 1 AND stage_presence_score <= 5),
    organization_score INT NOT NULL CHECK (organization_score >= 1 AND organization_score <= 5),
    overall_impression_score INT NOT NULL CHECK(overall_impression_score >=1 AND overall_impression_score <=5),
    comment TEXT,
    rating_timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (visitor_id) REFERENCES Visitor(visitor_id),
    FOREIGN KEY (performance_id) REFERENCES Performance(performance_id),
    UNIQUE (visitor_id, performance_id)
);

CREATE TABLE EventTicketPricing (
    pricing_id INT PRIMARY KEY AUTO_INCREMENT,
    event_id INT NOT NULL,
    ticket_category_id INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (event_id) REFERENCES Event(event_id),
    FOREIGN KEY (ticket_category_id) REFERENCES TicketCategory(category_id),
    UNIQUE (event_id, ticket_category_id)
);


USE pulse_university;

DROP TRIGGER IF EXISTS prevent_duplicate_festivals_in_the_same_year;
DELIMITER //

CREATE TRIGGER prevent_duplicate_festivals_in_the_same_year
BEFORE INSERT ON Festival
FOR EACH ROW
BEGIN

    IF EXISTS (
        SELECT 1
        FROM Festival
        WHERE year = NEW.year
        OR location_id = NEW.location_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A festival with the same name, year, and location already exists.';
    END IF;
END;
//
DELIMITER ;

DROP TRIGGER IF EXISTS prevent_four_consecutive_years;
DELIMITER //

CREATE TRIGGER prevent_four_consecutive_years
BEFORE INSERT ON Artist_Performance
FOR EACH ROW
BEGIN
    DECLARE v_fest_year  INT;
    DECLARE v_fest_name  VARCHAR(255);
    DECLARE v_prev_count INT;


    SELECT f.`year`,
           f.`name`
      INTO v_fest_year,
           v_fest_name
      FROM Festival  AS f
      JOIN Event     AS e ON e.festival_id   = f.festival_id
      JOIN Performance AS p ON p.event_id    = e.event_id
     WHERE p.performance_id = NEW.performance_id
     LIMIT 1;


    SELECT COUNT(DISTINCT f2.`year`)
      INTO v_prev_count
      FROM Artist_Performance ap
      JOIN Performance  p2 ON p2.performance_id = ap.performance_id
      JOIN Event        e2 ON e2.event_id       = p2.event_id
      JOIN Festival     f2 ON f2.festival_id    = e2.festival_id
     WHERE ap.artist_id = NEW.artist_id
       AND f2.`name`    = v_fest_name
       AND f2.`year`    IN (v_fest_year - 1,
                            v_fest_year - 2,
                            v_fest_year - 3);


    IF v_prev_count = 3 THEN
        SIGNAL SQLSTATE '45000'
               SET MESSAGE_TEXT =
               'Artist cannot perform at the same festival three consecutive years';
    END IF;
END
//
DELIMITER ;


DROP TRIGGER IF EXISTS prevent_four_consecutive_years_update;
DELIMITER //

CREATE TRIGGER prevent_four_consecutive_years_update
BEFORE UPDATE ON Artist_Performance
FOR EACH ROW
BEGIN
        DECLARE v_fest_year  INT;
        DECLARE v_fest_name  VARCHAR(255);
        DECLARE v_prev_count INT;


    IF NEW.artist_id != OLD.artist_id OR NEW.performance_id != OLD.performance_id THEN


        SELECT f.`year`, f.`name`
        INTO v_fest_year, v_fest_name
        FROM Festival AS f
        JOIN Event AS e ON e.festival_id = f.festival_id
        JOIN Performance AS p ON p.event_id = e.event_id
        WHERE p.performance_id = NEW.performance_id
        LIMIT 1;

        SELECT COUNT(DISTINCT f2.`year`)
        INTO v_prev_count
        FROM Artist_Performance ap
        JOIN Performance p2 ON p2.performance_id = ap.performance_id
        JOIN Event e2 ON e2.event_id = p2.event_id
        JOIN Festival f2 ON f2.festival_id = e2.event_id
        WHERE ap.artist_id = NEW.artist_id
        AND f2.`name` = v_fest_name
        AND f2.`year` IN (v_fest_year - 1,
                          v_fest_year - 2,
                          v_fest_year - 3);

        IF v_prev_count = 3 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Artist cannot perform at the same festival three consecutive years';
        END IF;
    END IF;
END;
//
DELIMITER ;

DROP TRIGGER IF EXISTS chk_event_within_festival;
DELIMITER //

CREATE TRIGGER chk_event_within_festival
BEFORE INSERT ON Event
FOR EACH ROW
BEGIN
    DECLARE fest_start DATE;
    DECLARE fest_days  INT;
    DECLARE fest_last  DATE;


    SELECT f.festival_start_date, f.days_count
      INTO fest_start, fest_days
      FROM Festival f
     WHERE f.festival_id = NEW.festival_id;

    IF fest_start IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid festival_id: festival not found.';
    END IF;


    SET fest_last = DATE_ADD(fest_start, INTERVAL (fest_days - 1) DAY);


    IF NEW.event_date < fest_start OR NEW.event_date > fest_last THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Event date must fall within the festival dates.';
    END IF;
END;
//
DELIMITER ;

DROP TRIGGER IF EXISTS prevent_performance_overlap;
DELIMITER //

CREATE TRIGGER prevent_performance_overlap
BEFORE INSERT ON Performance
FOR EACH ROW
BEGIN

    DECLARE new_occ_end DATETIME;
    DECLARE new_stage_id INT;
    DECLARE new_event_date DATE;
    
    SET new_occ_end = DATE_ADD(NEW.end_time, INTERVAL NEW.break MINUTE);

    SELECT stage_id, event_date
      INTO new_stage_id, new_event_date
      FROM Event
     WHERE event_id = NEW.event_id;
    
    IF DATE(NEW.start_time) <> new_event_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Performance start_time must fall on the same day as the event.';
    END IF;

    IF new_occ_end >= DATE_ADD(DATE(NEW.start_time), INTERVAL 1 DAY) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Performance may not extend past 23:59 of the same day.';
    END IF;


    IF EXISTS (
        SELECT 1
        FROM   Performance p
        JOIN   Event e ON e.event_id = p.event_id
        WHERE  e.stage_id   = new_stage_id
          AND  e.event_date = new_event_date
          AND  NEW.start_time < DATE_ADD(p.end_time, INTERVAL p.break MINUTE)
          AND  new_occ_end  > p.start_time
    ) THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Timing conflict: new performance overlaps an existing one.';
    END IF;
END;
//
DELIMITER ;


DROP TRIGGER IF EXISTS prevent_overlap_on_performance_update;

DELIMITER //

CREATE TRIGGER prevent_overlap_on_performance_update
BEFORE UPDATE ON Performance
FOR EACH ROW
BEGIN

    DECLARE new_occ_end DATETIME;
    DECLARE new_stage_id INT;
    DECLARE event_day   DATE;
    SET new_occ_end = DATE_ADD(NEW.end_time, INTERVAL NEW.break MINUTE);

    SELECT e.event_date, e.stage_id
      INTO event_day, new_stage_id
      FROM Event e
     WHERE e.event_id = NEW.event_id;

    IF DATE(NEW.start_time) <> event_day THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Performance start_time must fall on the same day as the event.';
    END IF;

    IF new_occ_end >= DATE_ADD(DATE(NEW.start_time), INTERVAL 1 DAY) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Performance may not extend past 23:59 of the same day.';
    END IF;

    IF EXISTS (
  SELECT 1
  FROM Performance p
  JOIN Event       e  ON e.event_id = p.event_id
  WHERE e.stage_id = new_stage_id
  AND p.performance_id != NEW.performance_id
    AND (
      NEW.start_time BETWEEN p.start_time AND DATE_ADD(p.end_time, INTERVAL p.break MINUTE)
      OR new_occ_end BETWEEN p.start_time AND DATE_ADD(p.end_time, INTERVAL p.break MINUTE)
      OR p.start_time BETWEEN NEW.start_time AND new_occ_end
    )
) THEN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Timing conflict: new performance overlaps or spans an existing one.';
END IF;
END;
//
DELIMITER ;


DROP trigger IF EXISTS validate_ticket_for_resale ;

DELIMITER //

CREATE TRIGGER validate_ticket_for_resale
BEFORE INSERT ON ResaleQueue
FOR EACH ROW
BEGIN
    DECLARE ticket_scanned BOOLEAN;
    DECLARE ticket_exists INT;


    SELECT COUNT(*) INTO ticket_exists
    FROM ResaleQueue
    WHERE ticket_id = NEW.ticket_id;


    SELECT is_scanned INTO ticket_scanned
    FROM Ticket
    WHERE ticket_id = NEW.ticket_id;


    IF ticket_scanned = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot resell a ticket that has already been scanned/used';
    END IF;


    IF NEW.listed_date IS NULL THEN
        SET NEW.listed_date = NOW();
    END IF;


    SET NEW.original_price = (
        SELECT cost
        FROM Ticket
        WHERE ticket_id = NEW.ticket_id
    );
END
//
DELIMITER ;

DROP trigger IF EXISTS trg_buyerinterest_match_before_insert;

DELIMITER //

CREATE TRIGGER trg_buyerinterest_match_before_insert
BEFORE INSERT ON BuyerInterest
FOR EACH ROW
BEGIN
    DECLARE resale_queue_id INT;
    DECLARE resale_ticket_id INT;
    DECLARE buyer_visitor_id INT;


    SET buyer_visitor_id = NEW.visitor_id;


    IF NEW.specific_ticket_id IS NOT NULL THEN


        SELECT queue_id, ticket_id
        INTO resale_queue_id, resale_ticket_id
        FROM ResaleQueue
        WHERE ticket_id = NEW.specific_ticket_id
          AND is_sold = FALSE
        ORDER BY queue_id ASC
        LIMIT 1;


        IF resale_queue_id IS NOT NULL THEN

            UPDATE Ticket
            SET visitor_id = buyer_visitor_id
            WHERE ticket_id = resale_ticket_id;


            DELETE FROM ResaleQueue
            WHERE queue_id = resale_queue_id;


            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Specific ticket interest matched in ResaleQueue. Ticket ownership updated and ticket removed from resale queue.';
        END IF;

    ELSE

        SELECT R.queue_id, R.ticket_id
        INTO resale_queue_id, resale_ticket_id
        FROM ResaleQueue R
        INNER JOIN Ticket T ON T.ticket_id = R.ticket_id
        WHERE T.event_id = NEW.event_id
          AND T.category_id = NEW.ticket_category_id
          AND R.is_sold = FALSE
        ORDER BY R.queue_id ASC
        LIMIT 1;


        IF resale_queue_id IS NOT NULL THEN

            UPDATE Ticket
            SET visitor_id = buyer_visitor_id
            WHERE ticket_id = resale_ticket_id;


            DELETE FROM ResaleQueue
            WHERE queue_id = resale_queue_id;


            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Event and category interest matched in ResaleQueue. Ticket ownership updated and ticket removed from resale queue.';
        END IF;

    END IF;

END;
//
DELIMITER ;

DROP trigger IF EXISTS trg_resalequeue_before_insert;
DELIMITER //

CREATE TRIGGER trg_resalequeue_before_insert
BEFORE INSERT ON ResaleQueue
FOR EACH ROW
BEGIN
    DECLARE buyer_interest_id INT;
    DECLARE buyer_visitor_id INT;
    DECLARE ticket_event_id INT;
    DECLARE ticket_category_id INT;


    SELECT event_id, category_id
    INTO ticket_event_id, ticket_category_id
    FROM Ticket
    WHERE ticket_id = NEW.ticket_id;


    SELECT interest_id, visitor_id
    INTO buyer_interest_id, buyer_visitor_id
    FROM BuyerInterest
    WHERE
        (specific_ticket_id = NEW.ticket_id)
        OR
        (event_id = ticket_event_id
         AND ticket_category_id = ticket_category_id
         AND specific_ticket_id IS NULL)
    ORDER BY interest_id ASC
    LIMIT 1;


    IF buyer_interest_id IS NOT NULL THEN

        UPDATE Ticket
        SET visitor_id = buyer_visitor_id
        WHERE ticket_id = NEW.ticket_id;


        DELETE FROM BuyerInterest WHERE interest_id = buyer_interest_id;


        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A buyer interest was matched. Ticket ownership updated, interest record removed.';
    END IF;

END;
//

DELIMITER ;

DROP trigger IF EXISTS trg_resalequeue_before_insert_sold_out;
DELIMITER //

CREATE TRIGGER trg_resalequeue_before_insert_sold_out
BEFORE INSERT ON ResaleQueue
FOR EACH ROW
BEGIN
    DECLARE current_tickets_sold INT;
    DECLARE stage_capacity INT;


    SELECT tickets_sold INTO current_tickets_sold
    FROM Event
    WHERE event_id = (SELECT event_id FROM Ticket WHERE ticket_id = NEW.ticket_id);


    SELECT capacity INTO stage_capacity
    FROM Stage S
    JOIN Event E ON S.stage_id = E.stage_id
    WHERE E.event_id = (SELECT event_id FROM Ticket WHERE ticket_id = NEW.ticket_id);


    IF current_tickets_sold < stage_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event is not sold out yet. Cannot add ticket to resale queue.';
    END IF;
END;
//

DELIMITER ;

DROP trigger IF EXISTS trg_buyerinterest_before_insert_buyers_queue_enable;
DELIMITER //

CREATE TRIGGER trg_buyerinterest_before_insert_buyers_queue_enable
BEFORE INSERT ON BuyerInterest
FOR EACH ROW
BEGIN
    DECLARE current_tickets_sold INT;
    DECLARE stage_capacity INT;
    DECLARE ticket_event_id INT;


    IF NEW.specific_ticket_id IS NOT NULL THEN

        SELECT event_id INTO ticket_event_id
        FROM Ticket
        WHERE ticket_id = NEW.specific_ticket_id;


        SELECT tickets_sold INTO current_tickets_sold
        FROM Event
        WHERE event_id = ticket_event_id;

    ELSE

        SELECT tickets_sold INTO current_tickets_sold
        FROM Event
        WHERE event_id = NEW.event_id;


        SET ticket_event_id = NEW.event_id;
    END IF;


    SELECT capacity INTO stage_capacity
    FROM Stage S
    JOIN Event E ON S.stage_id = E.stage_id
    WHERE E.event_id = ticket_event_id;


    IF current_tickets_sold < stage_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event is not sold out yet. Cannot add buyer interest.';
    END IF;

END;
//

DELIMITER ;

DROP trigger IF EXISTS trg_prevent_update_after_insert;
DELIMITER //

CREATE TRIGGER trg_prevent_update_after_insert
BEFORE UPDATE ON buyerinterest
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Updates are not allowed after insert.';
END;
//

DELIMITER ;

DROP TRIGGER IF EXISTS trg_ticket_or_VIP_sold_before_insert_sold_out;
DELIMITER //

CREATE TRIGGER trg_ticket_or_VIP_sold_before_insert_sold_out
BEFORE INSERT ON Ticket
FOR EACH ROW
BEGIN
    DECLARE stage_capacity INT;
    DECLARE current_tickets_sold INT;
    DECLARE current_vip_tickets_sold INT;
    DECLARE vip_category_id INT;


    SELECT capacity INTO stage_capacity
    FROM Stage S
    JOIN Event E ON S.stage_id = E.stage_id
    WHERE E.event_id = NEW.event_id;


    SELECT tickets_sold INTO current_tickets_sold
    FROM Event
    WHERE event_id = NEW.event_id;


    SELECT vip_tickets_sold INTO current_vip_tickets_sold
    FROM Event
    WHERE event_id = NEW.event_id;


    SELECT category_id INTO vip_category_id
    FROM TicketCategory
    WHERE category_name = 'VIP';


    IF NEW.category_id = vip_category_id THEN

        IF (current_vip_tickets_sold + 1) > (stage_capacity * 0.1) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot add VIP ticket. Exceeds VIP ticket limit of 10% of stage capacity.';
        END IF;
    END IF;


    IF (current_tickets_sold + 1) > stage_capacity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot add ticket. Exceeds stage capacity.';
    END IF;

END;
//

DELIMITER ;


DROP TRIGGER IF EXISTS trg_event_personnel_before_delete;
DELIMITER //

CREATE TRIGGER trg_event_personnel_before_delete
BEFORE DELETE ON Event_Personnel
FOR EACH ROW
BEGIN
  DECLARE stage_cap    INT;
  DECLARE req_sec      INT;
  DECLARE req_sup      INT;
  DECLARE cnt_sec      INT DEFAULT 0;
  DECLARE cnt_sup      INT DEFAULT 0;


  SELECT S.capacity
    INTO stage_cap
    FROM Event E
    JOIN Stage S ON E.stage_id = S.stage_id
   WHERE E.event_id = OLD.event_id;


  SET req_sec = CEIL(stage_cap * 0.05);
  SET req_sup = CEIL(stage_cap * 0.02);


  SELECT
    SUM(CASE WHEN C.category_name = 'Security' THEN 1 ELSE 0 END),
    SUM(CASE WHEN C.category_name = 'Support'  THEN 1 ELSE 0 END)
  INTO
    cnt_sec,
    cnt_sup
  FROM Event_Personnel EP
  JOIN Personnel         P ON EP.personnel_id = P.personnel_id
  JOIN PersonnelCategory C ON P.category_id   = C.category_id
  WHERE
    EP.event_id = OLD.event_id
    AND EP.personnel_id <> OLD.personnel_id;


  IF cnt_sec < req_sec THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Cannot remove security staff: minimum coverage violated';
  END IF;

  IF cnt_sup < req_sup THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Cannot remove support staff: minimum coverage violated';
  END IF;
END;
//
DELIMITER ;


DROP TRIGGER IF EXISTS enforce_personnel_requirements;
DELIMITER //

CREATE TRIGGER enforce_personnel_requirements
BEFORE INSERT ON Event_Personnel
FOR EACH ROW
BEGIN
    DECLARE all_events_meet_requirements BOOLEAN DEFAULT TRUE;
    DECLARE stage_capacity INT;
    DECLARE required_security INT;
    DECLARE required_support INT;
    DECLARE current_security_count INT;
    DECLARE current_support_count INT;
    DECLARE new_personnel_category_name VARCHAR(100);

    SELECT s.capacity INTO stage_capacity
    FROM Event e
    JOIN Stage s ON e.stage_id = s.stage_id
    WHERE e.event_id = NEW.event_id;


    SET required_security = CEILING(stage_capacity * 0.05);
    SET required_support = CEILING(stage_capacity * 0.02);


    SELECT COUNT(*) INTO current_security_count
    FROM Event_Personnel ep
    JOIN Personnel p ON ep.personnel_id = p.personnel_id
    JOIN PersonnelCategory pc ON p.category_id = pc.category_id
    WHERE ep.event_id = NEW.event_id
    AND pc.category_name = 'Security';


    SELECT COUNT(*) INTO current_support_count
    FROM Event_Personnel ep
    JOIN Personnel p ON ep.personnel_id = p.personnel_id
    JOIN PersonnelCategory pc ON p.category_id = pc.category_id
    WHERE ep.event_id = NEW.event_id
    AND pc.category_name = 'Support';


    IF current_security_count < required_security OR current_support_count < required_support THEN



        SELECT pc.category_name INTO new_personnel_category_name
        FROM Personnel p
        JOIN PersonnelCategory pc ON p.category_id = pc.category_id
        WHERE p.personnel_id = NEW.personnel_id;


        IF current_security_count < required_security AND new_personnel_category_name != 'Security' THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Security personnel requirement must be met first (5% of stage capacity)';
        END IF;


        IF current_security_count >= required_security AND
           current_support_count < required_support AND
           new_personnel_category_name != 'Support' THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Support personnel requirement must be met next (2% of stage capacity)';
        END IF;
    ELSE

        IF EXISTS (
            SELECT 1
            FROM Event e
            JOIN Stage s ON e.stage_id = s.stage_id
            LEFT JOIN (
                -- Count security personnel per event
                SELECT
                    ep.event_id,
                    COUNT(*) AS security_count
                FROM
                    Event_Personnel ep
                JOIN
                    Personnel p ON ep.personnel_id = p.personnel_id
                JOIN
                    PersonnelCategory pc ON p.category_id = pc.category_id
                WHERE
                    pc.category_name = 'Security'
                GROUP BY
                    ep.event_id
            ) sec ON e.event_id = sec.event_id -- <---- difference
            LEFT JOIN (
                -- Count support personnel per event
                SELECT
                    ep.event_id,
                    COUNT(*) AS support_count
                FROM
                    Event_Personnel ep
                JOIN
                    Personnel p ON ep.personnel_id = p.personnel_id
                JOIN
                    PersonnelCategory pc ON p.category_id = pc.category_id
                WHERE
                    pc.category_name = 'Support'
                GROUP BY
                    ep.event_id
            ) sup ON e.event_id = sup.event_id -- <---- difference
            WHERE
                (COALESCE(sec.security_count, 0) < CEILING(s.capacity * 0.05) OR
                 COALESCE(sup.support_count, 0) < CEILING(s.capacity * 0.02))
                AND e.event_id != NEW.event_id
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot add personnel to this event until all other events meet security (5%) and support (2%) requirements';
        END IF;
    END IF;
END 
//

DELIMITER ;


DROP TRIGGER IF EXISTS trg_ticket_one_ticket_per_visitor_before_insert;
DELIMITER //

CREATE TRIGGER trg_ticket_one_ticket_per_visitor_before_insert
BEFORE INSERT ON Ticket
FOR EACH ROW
BEGIN
    DECLARE ticket_count INT;

    SELECT COUNT(*) INTO ticket_count
    FROM Ticket
    WHERE visitor_id = NEW.visitor_id
      AND event_id = NEW.event_id;

    IF ticket_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Visitor already has a ticket for this event on the same day.';
    END IF;

END;
//
DELIMITER ;

DROP TRIGGER IF EXISTS trg_buyerinterest_before_insert_same_ticket;
DELIMITER //

CREATE TRIGGER trg_buyerinterest_before_insert_same_ticket
BEFORE INSERT ON BuyerInterest
FOR EACH ROW
BEGIN
    DECLARE ticket_exists INT;
    DECLARE enticing_event_id INT;


    IF NEW.specific_ticket_id IS NOT NULL THEN
        SELECT event_id INTO enticing_event_id
        FROM Ticket
        WHERE ticket_id = NEW.specific_ticket_id;
    ELSE
        SET enticing_event_id = NEW.event_id;
    END IF;


    SELECT COUNT(*) INTO ticket_exists
    FROM Ticket
    WHERE visitor_id = NEW.visitor_id
      AND event_id = enticing_event_id;


    IF ticket_exists > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Visitor already owns a ticket for this event. Cannot express interest.';
    END IF;

END;
//

DELIMITER ;

DROP TRIGGER IF EXISTS trg_valid_rating_before_insert;
DELIMITER //

CREATE TRIGGER trg_valid_rating_before_insert
BEFORE INSERT ON Rating
FOR EACH ROW
BEGIN
    DECLARE event_id_for_performance INT;
    DECLARE has_scanned_ticket INT DEFAULT 0;


    SELECT event_id INTO event_id_for_performance
    FROM Performance
    WHERE performance_id = NEW.performance_id;


    SELECT COUNT(*) INTO has_scanned_ticket
    FROM Ticket
    WHERE visitor_id = NEW.visitor_id
    AND event_id = event_id_for_performance
    AND is_scanned = TRUE;


    IF has_scanned_ticket = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Visitor must have a scanned ticket for the event to rate the performance.';
    END IF;
END;
// 
DELIMITER ;

DROP TRIGGER IF EXISTS trg_update_ticket_VIP_sold_after_insert;
DELIMITER //

CREATE TRIGGER trg_update_ticket_VIP_sold_after_insert
AFTER INSERT ON Ticket
FOR EACH ROW
BEGIN
    DECLARE vip_category_id INT;


    SELECT category_id INTO vip_category_id
    FROM TicketCategory
    WHERE category_name = 'VIP';


    UPDATE Event
    SET tickets_sold = tickets_sold + 1
    WHERE event_id = NEW.event_id;


    IF NEW.category_id = vip_category_id THEN
        UPDATE Event
        SET vip_tickets_sold = vip_tickets_sold + 1
        WHERE event_id = NEW.event_id;
    END IF;
END;
//
DELIMITER ;

DROP TRIGGER IF EXISTS trg_artist_performance_check_overlap;
DELIMITER //

CREATE TRIGGER trg_artist_performance_check_overlap
BEFORE INSERT ON Artist_Performance
FOR EACH ROW
BEGIN
    DECLARE start_time_new DATETIME;
    DECLARE end_time_new DATETIME;


    SELECT start_time, end_time
    INTO start_time_new, end_time_new
    FROM Performance
    WHERE performance_id = NEW.performance_id;


    IF EXISTS (
        SELECT 1
        FROM Artist_Performance ap
        INNER JOIN Performance p ON ap.performance_id = p.performance_id
        WHERE ap.artist_id = NEW.artist_id
        AND (
            (start_time_new BETWEEN p.start_time AND p.end_time) OR
            (end_time_new BETWEEN p.start_time AND p.end_time) OR
            (p.start_time BETWEEN start_time_new AND end_time_new)
        )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Artist is already scheduled in another performance during this time.';
    END IF;
END;
//

DELIMITER ;

DROP TRIGGER IF EXISTS trg_artist_performance_check_overlap_update;
DELIMITER //

CREATE TRIGGER trg_artist_performance_check_overlap_update
BEFORE UPDATE ON Artist_Performance
FOR EACH ROW
BEGIN
    DECLARE start_time_new DATETIME;
    DECLARE end_time_new DATETIME;


    SELECT start_time, end_time INTO start_time_new, end_time_new
    FROM Performance
    WHERE performance_id = NEW.performance_id;


    IF EXISTS (
        SELECT 1
        FROM Artist_Performance ap
        INNER JOIN Performance p ON ap.performance_id = p.performance_id
        WHERE ap.artist_id = NEW.artist_id
        AND ap.performance_id != OLD.performance_id
        AND (
            (start_time_new BETWEEN p.start_time AND p.end_time) OR
            (end_time_new BETWEEN p.start_time AND p.end_time) OR
            (p.start_time BETWEEN start_time_new AND end_time_new)
        )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Artist is already scheduled in another performance during this time.';
    END IF;

END;
//
DELIMITER ;


DROP TRIGGER IF EXISTS trg_ticket_prevent_delete;

DELIMITER //

CREATE TRIGGER trg_ticket_prevent_delete
BEFORE DELETE ON Ticket
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Deletes are not allowed on the Ticket table.';
END;
//

DELIMITER ;

DROP TRIGGER IF EXISTS trg_resalequeue_prevent_update;

DELIMITER //

CREATE TRIGGER trg_resalequeue_prevent_update
BEFORE UPDATE ON ResaleQueue
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Updates are not allowed on the ResaleQueue table.';
END;
//

DELIMITER ;

DROP TRIGGER IF EXISTS trg_artist_validate_subgenre_before_insert;
DELIMITER //

CREATE TRIGGER trg_artist_validate_subgenre_before_insert
BEFORE INSERT ON Artist_SubGenre
FOR EACH ROW
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM Artist_Genre ag
        JOIN SubGenre sg ON sg.genre_id = ag.genre_id
        WHERE ag.artist_id = NEW.artist_id
        AND sg.subgenre_id = NEW.subgenre_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Subgenre not associated with artist genres';
    END IF;
END;
//

DELIMITER ;

DROP TRIGGER IF EXISTS trg_artist_validate_subgenre_before_update;
DELIMITER //

CREATE TRIGGER trg_artist_validate_subgenre_before_update
BEFORE UPDATE ON Artist_SubGenre
FOR EACH ROW
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM Artist_Genre ag
        JOIN SubGenre sg ON sg.genre_id = ag.genre_id
        WHERE ag.artist_id = NEW.artist_id
        AND sg.subgenre_id = NEW.subgenre_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Subgenre not associated with artist genres';
    END IF;
END;
//

DELIMITER ;

DROP TRIGGER IF EXISTS prevent_festival_updates;
DELIMITER //

CREATE TRIGGER prevent_festival_updates
BEFORE UPDATE ON Festival
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Updates are not allowed on the Festival table.';
END;
//

DELIMITER ;

DROP TRIGGER IF EXISTS prevent_festival_deletes;
DELIMITER //

CREATE TRIGGER prevent_festival_deletes
BEFORE DELETE ON Festival
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Deletes are not allowed on the Festival table.';
END;
//

DELIMITER ;

DROP TRIGGER IF EXISTS prevent_scanning_future_event_tickets;

DELIMITER //

CREATE TRIGGER prevent_scanning_future_event_tickets
BEFORE UPDATE ON Ticket
FOR EACH ROW
BEGIN
    DECLARE event_date DATE;

    IF NEW.is_scanned = TRUE AND OLD.is_scanned = FALSE THEN



        SELECT e.event_date INTO event_date
        FROM Event e
        WHERE e.event_id = NEW.event_id;


        IF event_date > CURDATE() THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot scan a ticket for a future event. Tickets can only be scanned on or after the event date.';
        END IF;
    END IF;
END ;
//
DELIMITER ;

Drop trigger if exists enforce_ticket_pricing ;

DELIMITER //

CREATE TRIGGER enforce_ticket_pricing
BEFORE INSERT ON Ticket
FOR EACH ROW
BEGIN
    DECLARE expected_price DECIMAL(10,2);
    DECLARE existing_event_price DECIMAL(10,2);
    DECLARE other_event_price DECIMAL(10,2);
    DECLARE fest_id INT;
    DECLARE event_day DATE;
    DECLARE other_event_day DATE;
    DECLARE other_event_id INT;


    SELECT festival_id, event_date
    INTO fest_id, event_day
    FROM Event
    WHERE event_id = NEW.event_id;


    SELECT price INTO expected_price
    FROM EventTicketPricing
    WHERE event_id = NEW.event_id AND ticket_category_id = NEW.category_id
    LIMIT 1;


    IF expected_price IS NULL THEN
        -- Insert the price into the pricing table
        INSERT INTO EventTicketPricing (event_id, ticket_category_id, price)
        VALUES (NEW.event_id, NEW.category_id, NEW.cost);


        SELECT e.event_id, e.event_date
        INTO other_event_id, other_event_day
        FROM Event e
        WHERE e.festival_id = fest_id
          AND e.event_id != NEW.event_id
        LIMIT 1;

        IF other_event_id IS NOT NULL THEN

            SELECT price INTO other_event_price
            FROM EventTicketPricing
            WHERE event_id = other_event_id AND ticket_category_id = NEW.category_id;


            IF other_event_price IS NOT NULL AND other_event_price = NEW.cost THEN
                SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Ticket prices must be different for different days of the same festival';
            END IF;
        END IF;
    ELSE
        
        IF NEW.cost != expected_price THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ticket prices must be consistent for the same event and category';
        END IF;
    END IF;
end;
// 
DELIMITER ;

Drop trigger if exists Ticket_Update_Restriction ;
DELIMITER //

CREATE TRIGGER Ticket_Update_Restriction
AFTER UPDATE ON Ticket
FOR EACH ROW
BEGIN
    -- If 'is_scanned' is TRUE, prevent any updates at all
    IF NEW.is_scanned = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot update any field when the ticket is activated.';
    ELSE
        -- Otherwise, allow only specific fields to be updated: visitor_id and is_scanned
        IF (
            OLD.ean13_code <> NEW.ean13_code OR
            OLD.event_id <> NEW.event_id OR
            OLD.category_id <> NEW.category_id OR
            OLD.purchase_date <> NEW.purchase_date OR
            OLD.cost <> NEW.cost OR
            OLD.payment_method_id <> NEW.payment_method_id OR
            OLD.image_link <> NEW.image_link OR
            OLD.image_description <> NEW.image_description
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only visitor_id and is_scanned fields can be updated.';
        END IF;
    END IF;
END;
//

DELIMITER ;
