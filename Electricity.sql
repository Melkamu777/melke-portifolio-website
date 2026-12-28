/*====================================================
 ELECTRICITY BILLING SYSTEM 
====================================================*/

CREATE TABLE Customer (
    CustomerID NUMBER PRIMARY KEY,
    FullName   VARCHAR2(100),
    Address    VARCHAR2(100),
    Phone      VARCHAR2(20)
);


DESC Customer;


------------------------------------------------------

CREATE TABLE MeterReading (
    ReadingID        NUMBER PRIMARY KEY,
    CustomerID       NUMBER,
    MeterNumber      VARCHAR2(30),
    PreviousReading  NUMBER,
    CurrentReading   NUMBER,
    ReadingDate      DATE,
    CONSTRAINT fk_reading_customer
        FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);


DESC MeterReading;


CREATE TABLE Bill (
    BillID        NUMBER PRIMARY KEY,
    CustomerID    NUMBER,
    ReadingID     NUMBER,
    UnitsConsumed NUMBER,
    Amount        NUMBER(10,2),
    BillDate      DATE,
    Status        VARCHAR2(20),
    CONSTRAINT fk_bill_customer
        FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    CONSTRAINT fk_bill_reading
        FOREIGN KEY (ReadingID) REFERENCES MeterReading(ReadingID)
);


DESC Bill;

CREATE TABLE Payment (
    PaymentID   NUMBER PRIMARY KEY,
    BillID      NUMBER,
    PaymentDate DATE,
    AmountPaid  NUMBER(10,2),
    CONSTRAINT fk_payment_bill
        FOREIGN KEY (BillID) REFERENCES Bill(BillID)
);

DESC Payment;

CREATE TABLE Users (
    UserID       NUMBER PRIMARY KEY,
    Username     VARCHAR2(50),
    UserPassword VARCHAR2(50),
    UserRole     VARCHAR2(20)
);

DESC Users;

INSERT INTO Customer VALUES (101,'Abebe Kebede','Addis Ababa','0911111111');
INSERT INTO Customer VALUES (102,'Meron Desta','Adama','0922222222');
INSERT INTO Customer VALUES (103,'Samuel Bekele','Bahir Dar','0933333333');
INSERT INTO Customer VALUES (104,'Helen Tadesse','Hawassa','0944444444');
INSERT INTO Customer VALUES (105,'Dawit Alemu','Dire Dawa','0955555555');

COMMIT;

SELECT * FROM Customer;

INSERT INTO MeterReading VALUES (201,101,'M1001',1000,1200,SYSDATE);
INSERT INTO MeterReading VALUES (202,102,'M1002',800,950,SYSDATE);
INSERT INTO MeterReading VALUES (203,103,'M1003',500,750,SYSDATE);
INSERT INTO MeterReading VALUES (204,104,'M1004',1200,1400,SYSDATE);
INSERT INTO MeterReading VALUES (205,105,'M1005',900,1150,SYSDATE);

COMMIT;

SELECT * FROM MeterReading;

INSERT INTO Bill VALUES (301,101,201,200,1000,SYSDATE,'UNPAID');
INSERT INTO Bill VALUES (302,102,202,150,750,SYSDATE,'PAID');
INSERT INTO Bill VALUES (303,103,203,250,1250,SYSDATE,'UNPAID');
INSERT INTO Bill VALUES (304,104,204,200,1000,SYSDATE,'PAID');
INSERT INTO Bill VALUES (305,105,205,250,1250,SYSDATE,'UNPAID');

COMMIT;

SELECT * FROM Bill;

INSERT INTO Payment VALUES (401,302,SYSDATE,750);
INSERT INTO Payment VALUES (402,304,SYSDATE,1000);
INSERT INTO Payment VALUES (403,301,SYSDATE,1000);

COMMIT;

SELECT * FROM Payment;

INSERT INTO Users VALUES (1,'admin','admin123','ADMIN');
INSERT INTO Users VALUES (2,'officer','bill123','OFFICER');

COMMIT;

SELECT * FROM Users;

CREATE OR REPLACE VIEW CustomerBillView AS
SELECT
    c.CustomerID,
    c.FullName,
    b.BillID,
    b.UnitsConsumed,
    b.Amount,
    b.Status
FROM Customer c
JOIN Bill b ON c.CustomerID = b.CustomerID;

SELECT * FROM CustomerBillView;

CREATE OR REPLACE PROCEDURE Add_Customer (
    p_id NUMBER,
    p_name VARCHAR2,
    p_address VARCHAR2,
    p_phone VARCHAR2
)
AS
BEGIN
    INSERT INTO Customer VALUES (p_id, p_name, p_address, p_phone);
    COMMIT;
END;
/

BEGIN
    Add_Customer(106,'Kebede Tola','Gondar','0999999999');
END;
/

SELECT * FROM Customer;

CREATE OR REPLACE PROCEDURE Update_Customer (
    p_id NUMBER,
    p_phone VARCHAR2
)
AS
BEGIN
    UPDATE Customer
    SET Phone = p_phone
    WHERE CustomerID = p_id;

    COMMIT;
END;
/

BEGIN
    Update_Customer(101,'0912345678');
END;
/

SELECT * FROM Customer;

CREATE OR REPLACE PROCEDURE Delete_Customer (
    p_id NUMBER
)
AS
BEGIN
    DELETE FROM Customer WHERE CustomerID = p_id;
    COMMIT;
END;
/

BEGIN
    Delete_Customer(105);
END;
/

SELECT * FROM Customer;


------------------------------------------------------

CREATE OR REPLACE PROCEDURE Add_Payment (
    p_paymentid NUMBER,
    p_billid NUMBER,
    p_amount NUMBER
)
AS
BEGIN
    INSERT INTO Payment VALUES (p_paymentid, p_billid, SYSDATE, p_amount);
    COMMIT;
END;
/

BEGIN
    Add_Payment(500,303,1250);
END;
/

SELECT * FROM Payment;

CREATE OR REPLACE TRIGGER Payment_Trigger
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    UPDATE Bill
    SET Status = 'PAID'
    WHERE BillID = :NEW.BillID;
END;
/

BEGIN
    Add_Payment(501,305,1250);
END;
/

SELECT * FROM Bill WHERE BillID = 305;

SAVEPOINT sp1;

UPDATE Bill
SET Amount = Amount + 100
WHERE BillID = 301;

SELECT * FROM Bill WHERE BillID = 301;

ROLLBACK TO sp1;

COMMIT;


CREATE USER billing_user IDENTIFIED BY bill123;

GRANT CONNECT, RESOURCE TO billing_user;

GRANT SELECT, INSERT, UPDATE ON Customer TO billing_user;
GRANT SELECT, INSERT, UPDATE ON Bill TO billing_user;


-- LOCKING
SELECT * FROM Bill WHERE BillID = 301 FOR UPDATE;

-- UPDATE TEST
UPDATE Bill SET Amount = 1200 WHERE BillID = 301;
COMMIT;

-- DIRTY / ROLLBACK
UPDATE Bill SET Amount = 1500 WHERE BillID = 301;
ROLLBACK;

-- NON-REPEATABLE READ TEST
SELECT Amount FROM Bill WHERE BillID = 301;
SELECT Amount FROM Bill WHERE BillID = 301;

CREATE OR REPLACE PROCEDURE Process_Payment_Concurrent (
    p_paymentid NUMBER,
    p_billid NUMBER,
    p_amount NUMBER
)
AS
    v_billid NUMBER;
BEGIN
    SELECT BillID
    INTO v_billid
    FROM Bill
    WHERE BillID = p_billid
    FOR UPDATE;

    INSERT INTO Payment VALUES (p_paymentid, p_billid, SYSDATE, p_amount);

    UPDATE Bill
    SET Status = 'PAID'
    WHERE BillID = p_billid;

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
END;
/

BEGIN
    Process_Payment_Concurrent(600,305,1250);
END;
/

SELECT * FROM Payment;
SELECT * FROM Bill;