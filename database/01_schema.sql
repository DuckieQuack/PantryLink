CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TYPE node_type AS ENUM (
    'regional_hub',
    'church_pantry',
    'satellite_closet',
    'commercial_donor',
    'community_dropbox'
);

CREATE TYPE user_role AS ENUM (
    'super_admin',
    'hub_admin',
    'pantry_staff',
    'commercial_rep',
    'volunteer_driver',
    'resident'
);

CREATE TYPE pin_status AS ENUM ('open_stock', 'low_stock', 'urgent_rescue', 'closed');
CREATE TYPE item_status AS ENUM ('available', 'reserved', 'in_transit', 'distributed', 'expired');
CREATE TYPE transfer_status AS ENUM ('posted', 'claimed', 'picked_up', 'delivered', 'confirmed', 'cancelled');
CREATE TYPE fulfillment_type AS ENUM ('walk_in', 'reserved_pickup', 'home_delivery');

CREATE TABLE organizations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    parent_id UUID REFERENCES organizations(id) ON DELETE SET NULL,
    type node_type NOT NULL,
    name TEXT NOT NULL,
    ein_or_tax_id TEXT,
    address_line1 TEXT NOT NULL,
    city TEXT NOT NULL,
    state TEXT NOT NULL,
    zip_code TEXT NOT NULL,
    location GEOGRAPHY(Point, 4326) NOT NULL,
    lat DOUBLE PRECISION NOT NULL,
    lng DOUBLE PRECISION NOT NULL,
    current_pin_status pin_status DEFAULT 'closed',
    operating_hours JSONB,
    requires_refrigeration_fleet BOOLEAN DEFAULT FALSE,
    is_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_org_location ON organizations USING GIST (location);
CREATE INDEX idx_org_parent ON organizations (parent_id);

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID REFERENCES organizations(id) ON DELETE SET NULL,
    role user_role NOT NULL,
    full_name TEXT NOT NULL,
    phone_number TEXT,
    email TEXT UNIQUE NOT NULL,
    anonymous_pass_code VARCHAR(12) UNIQUE,
    vehicle_capacity TEXT,
    is_verified_driver BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE resident_delivery_profiles (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    household_size INT DEFAULT 1,
    dietary_notes TEXT[],
    delivery_address TEXT,
    delivery_location GEOGRAPHY(Point, 4326),
    masked_zone_label TEXT
);

CREATE TABLE inventory_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    source_org_id UUID REFERENCES organizations(id) ON DELETE SET NULL,
    source_resident_id UUID REFERENCES users(id) ON DELETE SET NULL,
    category TEXT NOT NULL,
    item_name TEXT NOT NULL,
    quantity NUMERIC(10, 2) NOT NULL,
    unit TEXT NOT NULL,
    requires_cold_chain BOOLEAN DEFAULT FALSE,
    expires_at TIMESTAMPTZ,
    status item_status DEFAULT 'available',
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_inventory_org_status ON inventory_items (org_id, status);

CREATE TABLE transfers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    from_org_id UUID REFERENCES organizations(id),
    from_user_id UUID REFERENCES users(id),
    to_org_id UUID REFERENCES organizations(id),
    to_resident_id UUID REFERENCES users(id),
    driver_user_id UUID REFERENCES users(id),
    pickup_window_start TIMESTAMPTZ NOT NULL,
    pickup_window_end TIMESTAMPTZ NOT NULL,
    status transfer_status DEFAULT 'posted',
    proof_pickup_photo_url TEXT,
    proof_dropoff_photo_url TEXT,
    tax_receipt_generated BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE transfer_items (
    transfer_id UUID REFERENCES transfers(id) ON DELETE CASCADE,
    inventory_item_id UUID REFERENCES inventory_items(id) ON DELETE CASCADE,
    quantity_moved NUMERIC(10, 2) NOT NULL,
    PRIMARY KEY (transfer_id, inventory_item_id)
);

CREATE TABLE resident_claims (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    resident_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    org_id UUID NOT NULL REFERENCES organizations(id),
    transfer_id UUID REFERENCES transfers(id),
    type fulfillment_type NOT NULL,
    scheduled_slot TIMESTAMPTZ,
    checked_in_at TIMESTAMPTZ,
    receipt_confirmed_at TIMESTAMPTZ,
    feedback_rating INT CHECK (feedback_rating BETWEEN 1 AND 5)
);

CREATE INDEX idx_claims_resident_date ON resident_claims (resident_id, checked_in_at);
