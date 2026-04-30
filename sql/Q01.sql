-- --------------------------------------------------------------------------------
-- QUERY 1:

WITH AllPaymentMethods AS (
    SELECT DISTINCT method_name 
    FROM paymentmethod
),

CreditCardIncome AS (
    SELECT 
        F.festival_id,
        F.year,
        PM.method_name,
        SUM(T.cost) AS income
    FROM AllPaymentMethods APM
    LEFT JOIN PaymentMethod PM ON APM.method_name = PM.method_name
    LEFT JOIN Ticket T ON PM.payment_method_id = T.payment_method_id
    LEFT JOIN Event E ON T.event_id = E.event_id
    LEFT JOIN Festival F ON E.festival_id = F.festival_id
    WHERE APM.method_name = 'Credit Card'
    GROUP BY F.festival_id, F.year, PM.method_name
),

DebitCardIncome AS (
    SELECT 
        F.festival_id,
        F.year,
        PM.method_name,
        SUM(T.cost) AS income
    FROM AllPaymentMethods APM
    LEFT JOIN PaymentMethod PM ON APM.method_name = PM.method_name
    LEFT JOIN Ticket T ON PM.payment_method_id = T.payment_method_id
    LEFT JOIN Event E ON T.event_id = E.event_id
    LEFT JOIN Festival F ON E.festival_id = F.festival_id
    WHERE APM.method_name = 'Debit Card'
    GROUP BY F.festival_id, F.year, PM.method_name
),

BankTransferIncome AS (
    SELECT 
        F.festival_id,
        F.year,
        PM.method_name,
        SUM(T.cost) AS income
    FROM AllPaymentMethods APM
    LEFT JOIN PaymentMethod PM ON APM.method_name = PM.method_name
    LEFT JOIN Ticket T ON PM.payment_method_id = T.payment_method_id
    LEFT JOIN Event E ON T.event_id = E.event_id
    LEFT JOIN Festival F ON E.festival_id = F.festival_id
    WHERE APM.method_name = 'Bank Transfer'
    GROUP BY F.festival_id, F.year, PM.method_name
),

TotalIncome AS (
    SELECT 
        F.festival_id,
        F.year,
        SUM(T.cost) AS total_income
    FROM Ticket T
    LEFT JOIN Event E ON T.event_id = E.event_id
    LEFT JOIN Festival F ON E.festival_id = F.festival_id
    GROUP BY F.festival_id, F.year
)

SELECT 
    TI.festival_id,
    TI.year,
    COALESCE(CCI.income, 0) AS credit_card_income,
    COALESCE(DCI.income, 0) AS debit_card_income,
    COALESCE(BTI.income, 0) AS bank_transfer_income,
    TI.total_income
FROM TotalIncome TI
LEFT JOIN CreditCardIncome CCI ON TI.festival_id = CCI.festival_id AND TI.year = CCI.year
LEFT JOIN DebitCardIncome DCI ON TI.festival_id = DCI.festival_id AND TI.year = DCI.year
LEFT JOIN BankTransferIncome BTI ON TI.festival_id = BTI.festival_id AND TI.year = BTI.year
ORDER BY TI.festival_id;
-- --------------------------------------------------------------------------------