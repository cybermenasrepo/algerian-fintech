-- ─── SELEK Cash — Demo Seed Data ─────────────────────────────────────────────
-- Runs automatically on first docker compose up.
-- Creates 4 demo users, their wallets, and sample transactions.
-- ──────────────────────────────────────────────────────────────────────────────

-- Wait for tables to be created by TypeORM sync (this runs after init)
-- We use INSERT ... ON CONFLICT DO NOTHING so re-runs are safe.

-- ── Demo Users ─────────────────────────────────────────────────────────────────
-- All use phone-based login. PIN is not set for demo (PIN flow skipped).
-- Login with any of these phones + OTP code: 123456

INSERT INTO users (
  id, phone, full_name, is_active, is_phone_verified,
  kyc_status, kyc_level, preferred_lang, created_at, updated_at
) VALUES
  (
    'a1000000-0000-0000-0000-000000000001',
    '+213550000001',
    'Amine Meziane',
    true, true, 'approved', 2, 'fr',
    NOW(), NOW()
  ),
  (
    'a1000000-0000-0000-0000-000000000002',
    '+213550000002',
    'Yacine Benali',
    true, true, 'approved', 2, 'fr',
    NOW(), NOW()
  ),
  (
    'a1000000-0000-0000-0000-000000000003',
    '+213550000003',
    'Sara Mammeri',
    true, true, 'submitted', 1, 'ar',
    NOW(), NOW()
  ),
  (
    'a1000000-0000-0000-0000-000000000004',
    '+213550000004',
    'Karim Aït Ouali',
    true, true, 'pending', 1, 'fr',
    NOW(), NOW()
  )
ON CONFLICT (id) DO NOTHING;

-- ── Demo Wallets ──────────────────────────────────────────────────────────────
-- balance stored in centimes: 24750 DZD = 2,475,000 centimes

INSERT INTO wallets (
  id, user_id, balance, currency, status,
  daily_spent, daily_limit, card_number, created_at, updated_at
) VALUES
  (
    'b2000000-0000-0000-0000-000000000001',
    'a1000000-0000-0000-0000-000000000001',
    2475000,   -- 24,750 DZD
    'DZD', 'active', 0, 20000000, '4291',
    NOW(), NOW()
  ),
  (
    'b2000000-0000-0000-0000-000000000002',
    'a1000000-0000-0000-0000-000000000002',
    850000,    -- 8,500 DZD
    'DZD', 'active', 0, 20000000, '7732',
    NOW(), NOW()
  ),
  (
    'b2000000-0000-0000-0000-000000000003',
    'a1000000-0000-0000-0000-000000000003',
    120000,    -- 1,200 DZD
    'DZD', 'active', 0, 20000000, '5518',
    NOW(), NOW()
  ),
  (
    'b2000000-0000-0000-0000-000000000004',
    'a1000000-0000-0000-0000-000000000004',
    320000,    -- 3,200 DZD
    'DZD', 'active', 0, 20000000, '9043',
    NOW(), NOW()
  )
ON CONFLICT (id) DO NOTHING;

-- ── Demo Transactions ─────────────────────────────────────────────────────────
-- Realistic transaction history for Amine's wallet

INSERT INTO transactions (
  id, wallet_id, type, category, amount, fee,
  balance_before, balance_after, reference, description,
  status, metadata, created_at
) VALUES
  -- Received from Yacine
  (
    'c3000000-0000-0000-0000-000000000001',
    'b2000000-0000-0000-0000-000000000001',
    'credit', 'p2p_receive',
    500000, 0,                              -- 5,000 DZD received
    1975000, 2475000,
    'TXN-2026-DEMO01',
    'Reçu de Yacine Benali',
    'completed',
    '{"from_phone": "+213550000002", "note": "Remboursement"}',
    NOW() - INTERVAL '2 hours'
  ),
  -- Sonelgaz bill
  (
    'c3000000-0000-0000-0000-000000000002',
    'b2000000-0000-0000-0000-000000000001',
    'debit', 'bill',
    324000, 1000,                           -- 3,240 DZD + 10 DZD fee
    2300000, 1975000,
    'TXN-2026-DEMO02',
    'Facture Sonelgaz',
    'completed',
    '{"provider": "sonelgaz", "contract_ref": "0034521890"}',
    NOW() - INTERVAL '1 day'
  ),
  -- Vignette auto
  (
    'c3000000-0000-0000-0000-000000000003',
    'b2000000-0000-0000-0000-000000000001',
    'debit', 'bill',
    250000, 1000,                           -- 2,500 DZD
    2551000, 2300000,
    'TXN-2026-DEMO03',
    'Vignette Auto',
    'completed',
    '{"provider": "vignette", "contract_ref": "16-123-45"}',
    NOW() - INTERVAL '3 days'
  ),
  -- Djezzy recharge
  (
    'c3000000-0000-0000-0000-000000000004',
    'b2000000-0000-0000-0000-000000000001',
    'debit', 'bill',
    100000, 1000,                           -- 1,000 DZD
    2652000, 2551000,
    'TXN-2026-DEMO04',
    'Recharge Djezzy',
    'completed',
    '{"provider": "djezzy", "contract_ref": "0550000001"}',
    NOW() - INTERVAL '4 days'
  ),
  -- Sent to Sara
  (
    'c3000000-0000-0000-0000-000000000005',
    'b2000000-0000-0000-0000-000000000001',
    'debit', 'p2p_send',
    350000, 1000,                           -- 3,500 DZD sent
    3003000, 2652000,
    'TXN-2026-DEMO05',
    'Envoi à Sara Mammeri',
    'completed',
    '{"to_phone": "+213550000003", "note": "Loyer"}',
    NOW() - INTERVAL '5 days'
  ),
  -- ADE water bill
  (
    'c3000000-0000-0000-0000-000000000006',
    'b2000000-0000-0000-0000-000000000001',
    'debit', 'bill',
    87000, 1000,                            -- 870 DZD
    3091000, 3003000,
    'TXN-2026-DEMO06',
    'Facture ADE',
    'completed',
    '{"provider": "ade", "contract_ref": "ADE-00891234"}',
    NOW() - INTERVAL '7 days'
  )
ON CONFLICT (id) DO NOTHING;
