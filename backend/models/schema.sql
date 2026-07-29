-- Renewly — PostgreSQL schema (via Sub0)
-- Relational data: needs referential integrity between users, categories,
-- their reminder schedules, and the items tracked under them.

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id),
    name VARCHAR(100) NOT NULL,
    icon_symbol VARCHAR(50) NOT NULL,
    is_system BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

-- The core of the "declarative rule" claim: the reminder schedule is DATA
-- a user can redefine per category, not a hardcoded threshold in code.
CREATE TABLE reminder_schedules (
    category_id UUID PRIMARY KEY REFERENCES categories(id),
    days_before INT[] NOT NULL DEFAULT '{30,7,1}'
);

CREATE TABLE trackable_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id),
    category_id UUID REFERENCES categories(id),
    title VARCHAR(255) NOT NULL,
    due_date DATE NOT NULL,
    encrypted_identifier_number TEXT,
    photo_url VARCHAR(500),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'resolved', 'archived')),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- One row per user's currently-registered device — upsert on every
-- registerForRemoteNotifications callback, so re-login/reinstall just
-- overwrites the stale token instead of accumulating dead ones.
CREATE TABLE device_tokens (
    user_id UUID PRIMARY KEY REFERENCES users(id),
    apns_token TEXT NOT NULL,
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Four system categories seeded on signup so a new account isn't empty.
-- INSERT INTO categories (id, user_id, name, icon_symbol, is_system) VALUES
--   (gen_random_uuid(), $1, 'Kendaraan', 'car.fill', TRUE),
--   (gen_random_uuid(), $1, 'Identitas', 'person.text.rectangle.fill', TRUE),
--   (gen_random_uuid(), $1, 'Garansi', 'shippingbox.fill', TRUE),
--   (gen_random_uuid(), $1, 'Langganan', 'arrow.triangle.2.circlepath', TRUE);
