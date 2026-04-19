CREATE TABLE events (
    id INT PRIMARY KEY,
    event_name VARCHAR(255),
    event_date DATE,
    event_time TIME,
    event_description TEXT
);

CREATE TABLE event_listeners (
    id INT PRIMARY KEY,
    listener_name VARCHAR(255),
    listener_email VARCHAR(255)
);

CREATE TABLE event_listener_assignments (
    event_id INT,
    listener_id INT,
    FOREIGN KEY (event_id) REFERENCES events(id),
    FOREIGN KEY (listener_id) REFERENCES event_listeners(id)
);

CREATE TABLE event_notifications (
    id INT PRIMARY KEY,
    event_id INT,
    listener_id INT,
    notification_date DATE,
    notification_time TIME,
    notification_message TEXT,
    FOREIGN KEY (event_id) REFERENCES events(id),
    FOREIGN KEY (listener_id) REFERENCES event_listeners(id)
);

CREATE PROCEDURE add_event(
    IN p_event_name VARCHAR(255),
    IN p_event_date DATE,
    IN p_event_time TIME,
    IN p_event_description TEXT
)
BEGIN
    INSERT INTO events (event_name, event_date, event_time, event_description)
    VALUES (p_event_name, p_event_date, p_event_time, p_event_description);
END;

CREATE PROCEDURE add_event_listener(
    IN p_listener_name VARCHAR(255),
    IN p_listener_email VARCHAR(255)
)
BEGIN
    INSERT INTO event_listeners (listener_name, listener_email)
    VALUES (p_listener_name, p_listener_email);
END;

CREATE PROCEDURE assign_event_listener(
    IN p_event_id INT,
    IN p_listener_id INT
)
BEGIN
    INSERT INTO event_listener_assignments (event_id, listener_id)
    VALUES (p_event_id, p_listener_id);
END;

CREATE PROCEDURE notify_event_listeners(
    IN p_event_id INT
)
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE listener_id INT;
    DECLARE listener_email VARCHAR(255);
    DECLARE cur1 CURSOR FOR SELECT listener_id, listener_email FROM event_listener_assignments WHERE event_id = p_event_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN cur1;

    read_loop: LOOP
        FETCH cur1 INTO listener_id, listener_email;
        IF done THEN
            LEAVE read_loop;
        END IF;
        INSERT INTO event_notifications (event_id, listener_id, notification_date, notification_time, notification_message)
        VALUES (p_event_id, listener_id, CURDATE(), CURTIME(), CONCAT('Event ', p_event_id, ' has occurred'));
    END LOOP;

    CLOSE cur1;
END;

CREATE TRIGGER tr_event_insert AFTER INSERT ON events
FOR EACH ROW
BEGIN
    CALL notify_event_listeners(NEW.id);
END; 

INSERT INTO events (id, event_name, event_date, event_time, event_description)
VALUES (1, 'Event 1', '2024-01-01', '12:00:00', 'Event 1 description');

INSERT INTO event_listeners (id, listener_name, listener_email)
VALUES (1, 'Listener 1', 'listener1@example.com'),
       (2, 'Listener 2', 'listener2@example.com');

INSERT INTO event_listener_assignments (event_id, listener_id)
VALUES (1, 1),
       (1, 2);

CALL notify_event_listeners(1);