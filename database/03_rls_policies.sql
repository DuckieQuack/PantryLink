-- Enable Row-Level Security across all tables
ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE resident_delivery_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE transfers ENABLE ROW LEVEL SECURITY;
ALTER TABLE transfer_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE resident_claims ENABLE ROW LEVEL SECURITY;

-- 1. Public Map Pins: Anyone can view verified pantries, 3rd-party donors & drop-boxes
CREATE POLICY "Public can view verified organizations"
ON organizations FOR SELECT
USING (is_verified = TRUE);

-- 2. Public Stock Feed: Anyone can see available inventory at public nodes
CREATE POLICY "Public can view available inventory"
ON inventory_items FOR SELECT
USING (status = 'available');

-- 3. Staff & Hub Admins can manage inventory for their own organization
CREATE POLICY "Org staff can manage own inventory"
ON inventory_items FOR ALL
USING (
    org_id IN (
        SELECT org_id FROM users WHERE id = auth.uid()
    )
);

-- 4. Users can only view and update their own user record
CREATE POLICY "Users manage own profile"
ON users FOR ALL
USING (id = auth.uid());

-- 5. Strict Privacy: Only the resident themselves can see their exact home delivery address
CREATE POLICY "Residents manage own delivery profile"
ON resident_delivery_profiles FOR ALL
USING (user_id = auth.uid());

-- 6. Transfers: Verified drivers & org staff can view open/claimed rescue transfers
CREATE POLICY "Authenticated users view active transfers"
ON transfers FOR SELECT
USING (auth.role() = 'authenticated');

-- 7. Verified drivers can claim open 3rd-party rescues or update their assigned deliveries
CREATE POLICY "Drivers can claim and update rescues"
ON transfers FOR UPDATE
USING (
    status = 'posted' OR driver_user_id = auth.uid()
);

-- 8. Residents can create and confirm their own pickup passes & delivery claims
CREATE POLICY "Residents manage own claims"
ON resident_claims FOR ALL
USING (resident_id = auth.uid());
