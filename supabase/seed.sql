-- Seed data for development/testing

-- Note: Replace 'YOUR_USER_ID' with an actual user ID from auth.users
-- You can get this after creating a test user in Supabase Auth

-- Sample expenses
INSERT INTO expenses (id, user_id, amount, category, date, note) VALUES
    (gen_random_uuid(), 'YOUR_USER_ID', 250.00, 'Food', NOW() - INTERVAL '1 day', 'Grocery shopping'),
    (gen_random_uuid(), 'YOUR_USER_ID', 50.00, 'Transport', NOW() - INTERVAL '2 days', 'Uber ride'),
    (gen_random_uuid(), 'YOUR_USER_ID', 1200.00, 'Shopping', NOW() - INTERVAL '3 days', 'New phone'),
    (gen_random_uuid(), 'YOUR_USER_ID', 500.00, 'Entertainment', NOW() - INTERVAL '5 days', 'Concert tickets'),
    (gen_random_uuid(), 'YOUR_USER_ID', 150.00, 'Health', NOW() - INTERVAL '7 days', 'Pharmacy');

-- Sample LendBorrows
INSERT INTO LendBorrows (id, user_id, person_name, amount, type, status, date, note) VALUES
    (gen_random_uuid(), 'YOUR_USER_ID', 'John Doe', 5000.00, 'lent', 'pending', NOW() - INTERVAL '10 days', 'Emergency loan'),
    (gen_random_uuid(), 'YOUR_USER_ID', 'Jane Smith', 2000.00, 'borrowed', 'pending', NOW() - INTERVAL '15 days', 'Rent help'),
    (gen_random_uuid(), 'YOUR_USER_ID', 'Bob Wilson', 1000.00, 'lent', 'settled', NOW() - INTERVAL '30 days', 'Dinner money');
