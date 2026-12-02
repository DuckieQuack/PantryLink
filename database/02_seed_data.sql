INSERT INTO organizations (id, parent_id, type, name, ein_or_tax_id, address_line1, city, state, zip_code, location, lat, lng, current_pin_status, operating_hours, requires_refrigeration_fleet, is_verified)
VALUES
(
    '11111111-1111-1111-1111-111111111101',
    NULL,
    'regional_hub',
    'Southern Tier Regional Hub',
    '16-1000001',
    '100 Main St', 'Binghamton', 'NY', '13905',
    ST_SetSRID(ST_MakePoint(-75.9175, 42.0998), 4326)::geography,
    42.0998, -75.9175,
    'open_stock',
    '{"mon_sat": "08:00-18:00"}'::jsonb,
    TRUE, TRUE
),
(
    '11111111-1111-1111-1111-111111111102',
    '11111111-1111-1111-1111-111111111101',
    'church_pantry',
    'Trinity Memorial Church Pantry',
    '16-1000002',
    '44 Main St', 'Binghamton', 'NY', '13905',
    ST_SetSRID(ST_MakePoint(-75.9221, 42.0992), 4326)::geography,
    42.0992, -75.9221,
    'open_stock',
    '{"tue_thu": "10:00-17:30"}'::jsonb,
    FALSE, TRUE
),
(
    '11111111-1111-1111-1111-111111111103',
    '11111111-1111-1111-1111-111111111101',
    'church_pantry',
    'East Side Grace Community Closet',
    '16-1000003',
    '212 Court St', 'Binghamton', 'NY', '13901',
    ST_SetSRID(ST_MakePoint(-75.8980, 42.1005), 4326)::geography,
    42.1005, -75.8980,
    'low_stock',
    '{"wed_fri": "12:00-19:00"}'::jsonb,
    FALSE, TRUE
),
(
    '11111111-1111-1111-1111-111111111104',
    NULL,
    'commercial_donor',
    'Riverside Artisan Bakery & Cafe',
    '27-4491021',
    '85 Washington St', 'Binghamton', 'NY', '13901',
    ST_SetSRID(ST_MakePoint(-75.9130, 42.0975), 4326)::geography,
    42.0975, -75.9130,
    'urgent_rescue',
    '{"daily_pickup": "18:00-19:30"}'::jsonb,
    FALSE, TRUE
),
(
    '11111111-1111-1111-1111-111111111105',
    NULL,
    'commercial_donor',
    'Valley Fresh Grocers (3rd Party)',
    '27-8832190',
    '310 Vestal Pkwy E', 'Binghamton', 'NY', '13903',
    ST_SetSRID(ST_MakePoint(-75.9155, 42.0890), 4326)::geography,
    42.0890, -75.9155,
    'urgent_rescue',
    '{"daily_pickup": "16:00-18:30"}'::jsonb,
    TRUE, TRUE
),
(
    '11111111-1111-1111-1111-111111111106',
    '11111111-1111-1111-1111-111111111102',
    'community_dropbox',
    'West Side 24/7 Smart Blessing Box',
    NULL,
    '145 Leroy St', 'Binghamton', 'NY', '13905',
    ST_SetSRID(ST_MakePoint(-75.9340, 42.0945), 4326)::geography,
    42.0945, -75.9340,
    'open_stock',
    '{"24_7": "00:00-23:59"}'::jsonb,
    FALSE, TRUE
);

INSERT INTO users (id, org_id, role, full_name, phone_number, email, anonymous_pass_code, vehicle_capacity, is_verified_driver)
VALUES
(
    '22222222-2222-2222-2222-222222222201',
    '11111111-1111-1111-1111-111111111101',
    'hub_admin',
    'Marcus Vance', '607-555-0101', 'marcus@southerntierhub.org',
    NULL, NULL, FALSE
),
(
    '22222222-2222-2222-2222-222222222202',
    NULL,
    'volunteer_driver',
    'Elena Rostova', '607-555-0144', 'elena.driver@example.com',
    NULL, 'suv', TRUE
),
(
    '22222222-2222-2222-2222-222222222203',
    NULL,
    'resident',
    'Jordan Taylor', '607-555-0199', 'jordan.resident@example.com',
    'PL-8492-X', NULL, FALSE
);

INSERT INTO resident_delivery_profiles (user_id, household_size, dietary_notes, delivery_address, delivery_location, masked_zone_label)
VALUES
(
    '22222222-2222-2222-2222-222222222203',
    4,
    ARRAY['nut_allergy'],
    '78 Walnut St, Apt 2B, Binghamton, NY 13905',
    ST_SetSRID(ST_MakePoint(-75.9260, 42.0980), 4326)::geography,
    'West Side / Walnut St Corridor'
);

INSERT INTO inventory_items (id, org_id, source_org_id, category, item_name, quantity, unit, requires_cold_chain, expires_at, status)
VALUES
(
    '33333333-3333-3333-3333-333333333301',
    '11111111-1111-1111-1111-111111111101',
    '11111111-1111-1111-1111-111111111105',
    'produce', 'NY State Apples & Mixed Greens', 420, 'lbs', FALSE,
    NOW() + INTERVAL '5 days', 'available'
),
(
    '33333333-3333-3333-3333-333333333302',
    '11111111-1111-1111-1111-111111111102',
    '11111111-1111-1111-1111-111111111104',
    'bakery', 'Artisan Sourdough Loaves', 45, 'loaves', FALSE,
    NOW() + INTERVAL '2 days', 'available'
),
(
    '33333333-3333-3333-3333-333333333303',
    '11111111-1111-1111-1111-111111111105',
    '11111111-1111-1111-1111-111111111105',
    'dairy', 'Whole Milk & Farm Eggs', 12, 'crates', TRUE,
    NOW() + INTERVAL '4 days', 'available'
),
(
    '33333333-3333-3333-3333-333333333304',
    '11111111-1111-1111-1111-111111111106',
    '11111111-1111-1111-1111-111111111102',
    'canned', 'Shelf-Stable Family Meal Boxes', 24, 'boxes', FALSE,
    NOW() + INTERVAL '180 days', 'available'
);

INSERT INTO transfers (id, from_org_id, to_org_id, pickup_window_start, pickup_window_end, status)
VALUES
(
    '44444444-4444-4444-4444-444444444401',
    '11111111-1111-1111-1111-111111111105',
    '11111111-1111-1111-1111-111111111103',
    NOW() + INTERVAL '1 hour',
    NOW() + INTERVAL '3 hours',
    'posted'
);

INSERT INTO transfer_items (transfer_id, inventory_item_id, quantity_moved)
VALUES
(
    '44444444-4444-4444-4444-444444444401',
    '33333333-3333-3333-3333-333333333303',
    12
);
