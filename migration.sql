-- ====================================================================
-- RANGKI DATABASE MIGRATION SCRIPT (POSTGRESQL / NEON)
-- ====================================================================

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Table: users
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    display_name VARCHAR(100) NOT NULL,
    auth_user_id TEXT,
    telegram_user_id BIGINT UNIQUE,
    telegram_chat_id BIGINT,
    timezone VARCHAR(64) NOT NULL DEFAULT 'Asia/Jakarta',
    currency CHAR(3) NOT NULL DEFAULT 'IDR',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 2. Table: financial_profiles
CREATE TABLE IF NOT EXISTS financial_profiles (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    opening_balance BIGINT NOT NULL DEFAULT 0,
    tracking_start_date DATE NOT NULL DEFAULT CURRENT_DATE,
    next_income_date DATE,
    reserve_amount BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 3. Table: financial_accounts
CREATE TABLE IF NOT EXISTS financial_accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    account_name VARCHAR(100) NOT NULL,
    account_type VARCHAR(10) NOT NULL, -- cash, bank, e_wallet
    opening_balance BIGINT NOT NULL DEFAULT 0,
    opening_balance_date DATE NOT NULL DEFAULT CURRENT_DATE,
    is_default BOOLEAN NOT NULL DEFAULT false,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 4. Table: categories
CREATE TABLE IF NOT EXISTS categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(80) NOT NULL,
    transaction_type VARCHAR(10) NOT NULL, -- income, expense
    icon VARCHAR(16),
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 5. Table: transactions
CREATE TABLE IF NOT EXISTS transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    account_id UUID REFERENCES financial_accounts(id) ON DELETE SET NULL,
    transaction_date DATE NOT NULL DEFAULT CURRENT_DATE,
    transaction_type VARCHAR(10) NOT NULL, -- income, expense
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    amount BIGINT NOT NULL,
    subtotal_amount BIGINT,
    tax_amount BIGINT,
    service_charge_amount BIGINT,
    discount_amount BIGINT,
    other_adjustments_amount BIGINT,
    payment_method VARCHAR(24),
    payment_tendered BIGINT,
    change_amount BIGINT,
    merchant_name VARCHAR(160),
    description VARCHAR(240),
    source VARCHAR(32) NOT NULL DEFAULT 'telegram',
    external_event_id VARCHAR(180),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- 6. Table: transaction_items
CREATE TABLE IF NOT EXISTS transaction_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    transaction_id UUID NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    item_name VARCHAR(160) NOT NULL,
    quantity NUMERIC NOT NULL DEFAULT 1,
    unit_price BIGINT NOT NULL,
    line_total BIGINT,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 7. Table: account_transfers
CREATE TABLE IF NOT EXISTS account_transfers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    from_account_id UUID NOT NULL REFERENCES financial_accounts(id) ON DELETE CASCADE,
    to_account_id UUID NOT NULL REFERENCES financial_accounts(id) ON DELETE CASCADE,
    amount BIGINT NOT NULL,
    transfer_date DATE NOT NULL DEFAULT CURRENT_DATE,
    description VARCHAR(240),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- 8. Table: account_balance_adjustments
CREATE TABLE IF NOT EXISTS account_balance_adjustments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    account_id UUID NOT NULL REFERENCES financial_accounts(id) ON DELETE CASCADE,
    amount_delta BIGINT NOT NULL,
    adjustment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 9. Table: pending_transaction_actions
CREATE TABLE IF NOT EXISTS pending_transaction_actions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    telegram_chat_id BIGINT NOT NULL,
    action_type VARCHAR(32) NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'awaiting_selection',
    candidate_transaction_ids UUID[] NOT NULL DEFAULT ARRAY[]::uuid[],
    selected_transaction_id UUID REFERENCES transactions(id) ON DELETE SET NULL,
    proposed_changes JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT (now() + interval '10 minutes'),
    resolved_at TIMESTAMP WITH TIME ZONE
);

-- 10. Table: user_sessions
CREATE TABLE IF NOT EXISTS user_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    telegram_chat_id BIGINT NOT NULL,
    session_type VARCHAR(40) NOT NULL,
    current_step VARCHAR(60) NOT NULL,
    context JSONB NOT NULL DEFAULT '{}'::jsonb,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT (now() + interval '30 minutes'),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- ====================================================================
-- SEED DATA: CATEGORIES
-- ====================================================================
INSERT INTO categories (id, name, transaction_type, icon, is_active, created_at) VALUES
('e5e83f6e-2ffa-4dc2-95c9-59eef636be61', 'Uang saku', 'income', 'wallet', true, '2026-11-28 08:32:42.070866+00'),
('63bf0fd9-668b-4bcb-8622-247bb3e5f376', 'Kiriman orang tua', 'income', 'hand-coins', true, '2026-11-28 08:32:42.070866+00'),
('e36466fb-acb3-4c29-8620-3995d5cb446f', 'Beasiswa', 'income', 'graduation-cap', true, '2026-11-28 08:32:42.070866+00'),
('cd987db4-0346-490a-8059-e02da4b1221a', 'Gaji atau pekerjaan', 'income', 'briefcase', true, '2026-11-28 08:32:42.070866+00'),
('1c1cce6f-4154-4274-9960-29a2a61ee9f4', 'Freelance', 'income', 'laptop', true, '2026-11-28 08:32:42.070866+00'),
('081bd42c-6ad5-4f50-b5ef-0000a4746582', 'Hadiah', 'income', 'gift', true, '2026-11-28 08:32:42.070866+00'),
('ea248744-0c4a-4b24-bb40-74a582e8e3ab', 'Pemasukan lainnya', 'income', 'circle-plus', true, '2026-11-28 08:32:42.070866+00'),
('4babf860-94db-4eb6-b462-ddbb1b77f868', 'Makanan dan minuman', 'expense', 'utensils', true, '2026-11-28 08:32:42.070866+00'),
('2eb17977-c933-48bc-a266-f02c520b3c68', 'Transportasi', 'expense', 'bus', true, '2026-11-28 08:32:42.070866+00'),
('9e5ec438-88ff-4832-9e64-5fae08c068b3', 'Kos dan tempat tinggal', 'expense', 'house', true, '2026-11-28 08:32:42.070866+00'),
('744f57e2-fd00-4845-be58-f546175eec6f', 'Pendidikan', 'expense', 'book-open', true, '2026-11-28 08:32:42.070866+00'),
('5d458d8e-6707-479e-a569-b1d4f152d1c1', 'Internet dan komunikasi', 'expense', 'wifi', true, '2026-11-28 08:32:42.070866+00'),
('d8f4a984-85c8-4d67-96e2-d0f0e6687b4c', 'Hiburan', 'expense', 'gamepad-2', true, '2026-11-28 08:32:42.070866+00'),
('e46c33b4-133f-4bf2-bca6-94bcc8895ade', 'Belanja kebutuhan', 'expense', 'shopping-bag', true, '2026-11-28 08:32:42.070866+00'),
('d68cab45-4c3c-4786-abcc-5015604890f2', 'Kesehatan', 'expense', 'heart-pulse', true, '2026-11-28 08:32:42.070866+00'),
('25eb33ce-0c19-44db-89ab-63c8db27cda8', 'Sosial dan organisasi', 'expense', 'users', true, '2026-11-28 08:32:42.070866+00'),
('8c7a0db5-c64e-4d64-8627-af3a20659d3f', 'Pengeluaran lainnya', 'expense', 'receipt', true, '2026-11-28 08:32:42.070866+00')
ON CONFLICT (id) DO NOTHING;

-- ====================================================================
-- DATABASE VIEWS
-- ====================================================================
CREATE OR REPLACE VIEW v_account_balances AS
SELECT 
    fa.id AS account_id,
    fa.user_id,
    fa.account_name,
    fa.account_type,
    fa.opening_balance,
    fa.opening_balance_date,
    fa.is_default,
    fa.is_active,
    COALESCE(inc.total_income, 0) AS total_income,
    COALESCE(exp.total_expense, 0) AS total_expense,
    COALESCE(tr_in.total_transfer_in, 0) AS total_transfer_in,
    COALESCE(tr_out.total_transfer_out, 0) AS total_transfer_out,
    COALESCE(adj.total_adjustments, 0) AS total_adjustments,
    (
        fa.opening_balance 
        + COALESCE(inc.total_income, 0) 
        - COALESCE(exp.total_expense, 0) 
        + COALESCE(tr_in.total_transfer_in, 0) 
        - COALESCE(tr_out.total_transfer_out, 0) 
        + COALESCE(adj.total_adjustments, 0)
    ) AS current_balance
FROM financial_accounts fa
LEFT JOIN (
    SELECT account_id, SUM(amount) AS total_income
    FROM transactions
    WHERE transaction_type = 'income' AND deleted_at IS NULL
    GROUP BY account_id
) inc ON fa.id = inc.account_id
LEFT JOIN (
    SELECT account_id, SUM(amount) AS total_expense
    FROM transactions
    WHERE transaction_type = 'expense' AND deleted_at IS NULL
    GROUP BY account_id
) exp ON fa.id = exp.account_id
LEFT JOIN (
    SELECT to_account_id AS account_id, SUM(amount) AS total_transfer_in
    FROM account_transfers
    WHERE deleted_at IS NULL
    GROUP BY to_account_id
) tr_in ON fa.id = tr_in.account_id
LEFT JOIN (
    SELECT from_account_id AS account_id, SUM(amount) AS total_transfer_out
    FROM account_transfers
    WHERE deleted_at IS NULL
    GROUP BY from_account_id
) tr_out ON fa.id = tr_out.account_id
LEFT JOIN (
    SELECT account_id, SUM(amount_delta) AS total_adjustments
    FROM account_balance_adjustments
    GROUP BY account_id
) adj ON fa.id = adj.account_id;

CREATE OR REPLACE VIEW v_monthly_category_expenses AS
SELECT 
    t.user_id,
    date_trunc('month', t.transaction_date)::date AS month_start,
    c.id AS category_id,
    c.name AS category_name,
    SUM(t.amount) AS total_expense,
    COUNT(t.id) AS transaction_count
FROM transactions t
JOIN categories c ON t.category_id = c.id
WHERE t.transaction_type = 'expense' AND t.deleted_at IS NULL
GROUP BY t.user_id, date_trunc('month', t.transaction_date), c.id, c.name;

CREATE OR REPLACE VIEW v_monthly_transaction_summary AS
SELECT 
    user_id,
    date_trunc('month', transaction_date)::date AS month_start,
    SUM(CASE WHEN transaction_type = 'income' THEN amount ELSE 0 END) AS total_income,
    SUM(CASE WHEN transaction_type = 'expense' THEN amount ELSE 0 END) AS total_expense,
    SUM(CASE WHEN transaction_type = 'income' THEN amount ELSE -amount END) AS net_cashflow,
    COUNT(id) AS transaction_count
FROM transactions
WHERE deleted_at IS NULL
GROUP BY user_id, date_trunc('month', transaction_date);
