
CREATE DATABASE RealEstateDB;
USE RealEstateDB;


CREATE TABLE Agents (
    agent_id INT AUTO_INCREMENT PRIMARY KEY,
    agent_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    commission_rate DECIMAL(5,2) DEFAULT 2.00
);


CREATE TABLE Clients (
    client_id INT AUTO_INCREMENT PRIMARY KEY,
    client_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100)
);


CREATE TABLE Properties (
    property_id INT AUTO_INCREMENT PRIMARY KEY,
    address VARCHAR(200),
    city VARCHAR(100),
    price DECIMAL(12,2),
    status ENUM('Available', 'Sold') DEFAULT 'Available',
    agent_id INT,
    FOREIGN KEY (agent_id) REFERENCES Agents(agent_id)
);


CREATE TABLE Transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    property_id INT,
    client_id INT,
    agent_id INT,
    sale_price DECIMAL(12,2),
    commission_amount DECIMAL(12,2),
    sale_date DATE,
    FOREIGN KEY (property_id) REFERENCES Properties(property_id),
    FOREIGN KEY (client_id) REFERENCES Clients(client_id),
    FOREIGN KEY (agent_id) REFERENCES Agents(agent_id)
);





INSERT INTO Agents (agent_name, phone, email, commission_rate) VALUES
('Ravi Kumar', '9876543210', 'ravi@example.com', 2.5),
('Priya Singh', '9988776655', 'priya@example.com', 3.0),
('John Mathew', '9090909090', 'john@example.com', 2.0),
('Sneha Verma', '9812345678', 'sneha@example.com', 2.5),
('Karthik Iyer', '9876102345', 'karthik@example.com', 3.5),
('Meena Nair', '9988771122', 'meena@example.com', 2.8),
('Vikram Joshi', '8899776655', 'vikram@example.com', 3.2),
('Rohit Das', '9099988776', 'rohit@example.com', 2.0);

select * from Agents;


INSERT INTO Clients (client_name, phone, email) VALUES
('Amit Sharma', '9123456789', 'amit@example.com'),
('Neha Reddy', '9988123456', 'neha@example.com'),
('Raj Patel', '9876001234', 'raj@example.com'),
('Deepak Kumar', '9123456701', 'deepak@example.com'),
('Anjali Menon', '9112233445', 'anjali@example.com'),
('Varun Gupta', '9988997766', 'varun@example.com'),
('Sana Ali', '9090901234', 'sana@example.com'),
('Harish Babu', '9001112233', 'harish@example.com');

select * from Clients;



INSERT INTO Properties (address, city, price, status, agent_id) VALUES
('123 MG Road', 'Chennai', 5500000, 'Available', 1),
('45 Anna Nagar', 'Chennai', 7500000, 'Available', 2),
('99 Park Street', 'Bangalore', 9000000, 'Sold', 3),
('21 Green Park', 'Delhi', 8500000, 'Available', 4),
('78 Indira Nagar', 'Bangalore', 9500000, 'Available', 5),
('5 Ameerpet Road', 'Hyderabad', 6200000, 'Available', 6),
('34 T Nagar', 'Chennai', 7000000, 'Sold', 2),
('10 MG Road', 'Pune', 8100000, 'Available', 7),
('99 Lake View', 'Kolkata', 5400000, 'Available', 8),
('12 Gandhi Street', 'Mumbai', 12000000, 'Available', 1),
('45 Nehru Road', 'Coimbatore', 4300000, 'Available', 2);

select * from Properties;

-- -----------------------------------------------------
-- TRIGGER: Automatically calculate agent commission after sale
-- -----------------------------------------------------
DELIMITER //
CREATE TRIGGER after_transaction_insert
BEFORE INSERT ON Transactions
FOR EACH ROW
BEGIN
    DECLARE commissionRate DECIMAL(5,2);
    SELECT commission_rate INTO commissionRate FROM Agents WHERE agent_id = NEW.agent_id;
    SET NEW.commission_amount = (NEW.sale_price * commissionRate) / 100;

    -- Mark the property as sold
    UPDATE Properties SET status = 'Sold' WHERE property_id = NEW.property_id;
END //
DELIMITER ;

SELECT property_id, status FROM Properties;

-- -----------------------------------------------------
-- INSERT TRANSACTIONS (Trigger will calculate commissions)
-- -----------------------------------------------------
INSERT INTO Transactions (property_id, client_id, agent_id, sale_price, sale_date)
VALUES 
(1, 1, 1, 5600000, '2025-10-10'),
(2, 3, 2, 7550000, '2025-08-10'),
(3, 2, 3, 9100000, '2025-07-15'),
(4, 4, 2, 7050000, '2025-06-18'),
(5, 5, 4, 8300000, '2025-05-20'),
(6, 1, 5, 5500000, '2025-09-10'),
(7, 2, 6, 12500000, '2025-10-05'),
(8, 3, 7, 4400000, '2025-04-25'),
(9, 4, 8, 5400000, '2025-02-14');

select * from Transactions;

-- -----------------------------------------------------
-- VIEW: Combine property, agent, and transaction info
-- ------------------------------------------------------
CREATE VIEW PropertySalesView AS
SELECT 
    t.transaction_id,
    p.address,
    p.city,
    c.client_name,
    a.agent_name,
    t.sale_price,
    t.commission_amount,
    t.sale_date
FROM Transactions t
JOIN Properties p ON t.property_id = p.property_id
JOIN Clients c ON t.client_id = c.client_id
JOIN Agents a ON t.agent_id = a.agent_id;

-- -----------------------------------------------------
-- SUBQUERY: Fetch agents who sold properties above average sale price
-- -----------------------------------------------------
SELECT agent_name
FROM Agents
WHERE agent_id IN (
    SELECT agent_id 
    FROM Transactions 
    WHERE sale_price > (SELECT AVG(sale_price) FROM Transactions)
);

CALL GetSoldPropertyCount();
-- -----------------------------------------------------
-- STORED PROCEDURE: Count total sold properties
-- -----------------------------------------------------
DELIMITER //
CREATE PROCEDURE GetSoldPropertyCount()
BEGIN
    SELECT COUNT(*) AS Total_Sold_Properties FROM Properties WHERE status = 'Sold';
END //
DELIMITER ;

-- -----------------------------------------------------
-- CALL THE STORED PROCEDURE
-- -----------------------------------------------------
CALL GetSoldPropertyCount();

-- -----------------------------------------------------
-- TEST THE VIEW
-- -----------------------------------------------------
SELECT * FROM PropertySalesView;



