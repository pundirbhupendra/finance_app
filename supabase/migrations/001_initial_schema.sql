-- Create expenses table
CREATE TABLE IF NOT EXISTS expenses (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    amount DECIMAL(10, 2) NOT NULL,
    category TEXT NOT NULL,
    date TIMESTAMP WITH TIME ZONE NOT NULL,
    note TEXT,
    receipt_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    is_deleted BOOLEAN DEFAULT FALSE,
    is_synced BOOLEAN DEFAULT FALSE
);

-- Create index on user_id for faster queries
CREATE INDEX IF NOT EXISTS idx_expenses_user_id ON expenses(user_id);

-- Create index on date for date range queries
CREATE INDEX IF NOT EXISTS idx_expenses_date ON expenses(date DESC);

-- Create index on category for category filtering
CREATE INDEX IF NOT EXISTS idx_expenses_category ON expenses(category);

-- Enable Row Level Security
ALTER TABLE expenses ENABLE ROW LEVEL SECURITY;

-- Create policy: Users can only see their own expenses
CREATE POLICY "Users can view their own expenses"
    ON expenses FOR SELECT
    USING (auth.uid() = user_id);

-- Create policy: Users can insert their own expenses
CREATE POLICY "Users can insert their own expenses"
    ON expenses FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Create policy: Users can update their own expenses
CREATE POLICY "Users can update their own expenses"
    ON expenses FOR UPDATE
    USING (auth.uid() = user_id);

-- Create policy: Users can delete their own expenses
CREATE POLICY "Users can delete their own expenses"
    ON expenses FOR DELETE
    USING (auth.uid() = user_id);

-- Create LendBorrows table
CREATE TABLE IF NOT EXISTS LendBorrows (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    person_name TEXT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('lent', 'borrowed')),
    status TEXT NOT NULL CHECK (status IN ('pending', 'settled')),
    date TIMESTAMP WITH TIME ZONE NOT NULL,
    note TEXT,
    settled_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    is_deleted BOOLEAN DEFAULT FALSE,
    is_synced BOOLEAN DEFAULT FALSE
);

-- Create index on user_id for faster queries
CREATE INDEX IF NOT EXISTS idx_LendBorrows_user_id ON LendBorrows(user_id);

-- Create index on status for filtering
CREATE INDEX IF NOT EXISTS idx_LendBorrows_status ON LendBorrows(status);

-- Create index on type for filtering
CREATE INDEX IF NOT EXISTS idx_LendBorrows_type ON LendBorrows(type);

-- Enable Row Level Security
ALTER TABLE LendBorrows ENABLE ROW LEVEL SECURITY;

-- Create policy: Users can only see their own LendBorrows
CREATE POLICY "Users can view their own LendBorrows"
    ON LendBorrows FOR SELECT
    USING (auth.uid() = user_id);

-- Create policy: Users can insert their own LendBorrows
CREATE POLICY "Users can insert their own LendBorrows"
    ON LendBorrows FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Create policy: Users can update their own LendBorrows
CREATE POLICY "Users can update their own LendBorrows"
    ON LendBorrows FOR UPDATE
    USING (auth.uid() = user_id);

-- Create policy: Users can delete their own LendBorrows
CREATE POLICY "Users can delete their own LendBorrows"
    ON LendBorrows FOR DELETE
    USING (auth.uid() = user_id);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for expenses
CREATE TRIGGER update_expenses_updated_at
    BEFORE UPDATE ON expenses
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Create trigger for LendBorrows
CREATE TRIGGER update_LendBorrows_updated_at
    BEFORE UPDATE ON LendBorrows
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
