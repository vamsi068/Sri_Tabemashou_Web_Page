-- ============================================================================
-- SRI TABEMASHOU — SUPABASE BACKEND SCHEMA & HARD SECURITY FIREWALL (RLS + WAF)
-- Run this script once in Supabase Dashboard -> SQL Editor
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 0. SECURITY HELPER FUNCTIONS (HTML/XSS SANITIZER + ANTI-FLOOD RATE LIMITER)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.sanitize_plain_text(input_text TEXT, max_len INT DEFAULT 300)
RETURNS TEXT
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
  cleaned TEXT;
BEGIN
  IF input_text IS NULL THEN
    RETURN '';
  END IF;
  -- Strip null bytes, HTML tags, javascript: protocol, and inline event handlers
  cleaned := regexp_replace(input_text, E'[\\x00-\\x08\\x0B\\x0C\\x0E-\\x1F\\x7F]', '', 'g');
  cleaned := regexp_replace(cleaned, '<[^>]*>', '', 'g');
  cleaned := regexp_replace(cleaned, '(?i)(javascript:|data:text/html|vbscript:|on[a-z]+\s*=)', '', 'g');
  cleaned := btrim(cleaned);
  IF length(cleaned) > max_len THEN
    cleaned := left(cleaned, max_len);
  END IF;
  RETURN cleaned;
END;
$$;

-- ----------------------------------------------------------------------------
-- 1. LOCK DOWN EXISTING `restaurants` TABLE (CRITICAL SECURITY FIX!)
--    Prevents public exposure of private owner details, bank/PAN/FSSAI, or passwords
--    stored in `review_count` or `offer`. Public frontend reads ONLY the safe view.
-- ----------------------------------------------------------------------------
ALTER TABLE IF EXISTS public.restaurants ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "public_read_restaurants" ON public.restaurants;
DROP POLICY IF EXISTS "anon_read_restaurants" ON public.restaurants;
DROP POLICY IF EXISTS "Enable read access for all users" ON public.restaurants;

-- Revoke direct anonymous access to raw sensitive columns on `restaurants`
REVOKE ALL ON TABLE public.restaurants FROM anon;
REVOKE ALL ON TABLE public.restaurants FROM PUBLIC;

-- Expose ONLY non-sensitive public storefront columns via a security-definer view
CREATE OR REPLACE VIEW public.public_restaurant_profile
WITH (security_invoker = false) AS
SELECT
  id,
  name,
  cuisines,
  rating,
  location,
  delivery_time,
  cost_for_two,
  image_url,
  is_open
FROM public.restaurants
WHERE is_open IS TRUE
LIMIT 1;

REVOKE ALL ON public.public_restaurant_profile FROM PUBLIC;
GRANT SELECT ON public.public_restaurant_profile TO anon, authenticated;

-- ----------------------------------------------------------------------------
-- 2. LOCK DOWN EXISTING `menu_items` TABLE (READ-ONLY FOR ANON)
-- ----------------------------------------------------------------------------
ALTER TABLE IF EXISTS public.menu_items ENABLE ROW LEVEL SECURITY;

-- Add optional presentation columns safely if missing
ALTER TABLE public.menu_items ADD COLUMN IF NOT EXISTS is_bestseller BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE public.menu_items ADD COLUMN IF NOT EXISTS badge TEXT NOT NULL DEFAULT '';
ALTER TABLE public.menu_items ADD COLUMN IF NOT EXISTS serves TEXT NOT NULL DEFAULT 'Serves 1-2';
ALTER TABLE public.menu_items ADD COLUMN IF NOT EXISTS spice_level INT NOT NULL DEFAULT 1;
ALTER TABLE public.menu_items ADD COLUMN IF NOT EXISTS sort_order INT NOT NULL DEFAULT 100;

REVOKE ALL ON TABLE public.menu_items FROM anon, PUBLIC;
GRANT SELECT ON TABLE public.menu_items TO anon, authenticated;

DROP POLICY IF EXISTS "anon_select_available_menu_items" ON public.menu_items;
CREATE POLICY "anon_select_available_menu_items"
  ON public.menu_items
  FOR SELECT
  TO anon, authenticated
  USING (is_available IS TRUE);

-- ----------------------------------------------------------------------------
-- 3. PUBLIC CATALOG TABLES (ALL READ-ONLY FOR ANON VIA RLS)
-- ----------------------------------------------------------------------------

-- 3A. Site Settings (Brand copy, hours, address, stats — zero hardcoded copy)
CREATE TABLE IF NOT EXISTS public.site_settings (
  id TEXT PRIMARY KEY DEFAULT 'default',
  brand_name TEXT NOT NULL,
  tagline TEXT NOT NULL,
  city TEXT NOT NULL,
  established_year TEXT NOT NULL DEFAULT '2018',
  address TEXT NOT NULL,
  open_hours TEXT NOT NULL,
  last_order_note TEXT NOT NULL DEFAULT 'Kitchen last order 10:30 PM',
  phone_primary TEXT NOT NULL,
  phone_secondary TEXT NOT NULL DEFAULT '',
  email_reservations TEXT NOT NULL,
  email_general TEXT NOT NULL DEFAULT '',
  hero_eyebrow TEXT NOT NULL,
  hero_subtitle TEXT NOT NULL,
  about_story TEXT NOT NULL,
  chef_name TEXT NOT NULL DEFAULT 'Chef Sri',
  chef_title TEXT NOT NULL DEFAULT 'EXECUTIVE CHEF & FOUNDER',
  guest_rating NUMERIC(2,1) NOT NULL DEFAULT 4.9,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3B. Hero Drop-Build Animations
-- Supports both 3-layer MP4 drop-build videos (remote HTTPS or bundled videos/ & assets/)
-- and animated plate photography (leave `build_video_url` as '' until you attach an MP4).
CREATE TABLE IF NOT EXISTS public.hero_animations (
  id TEXT PRIMARY KEY,
  tab_label TEXT NOT NULL,
  title TEXT NOT NULL,
  subtitle TEXT NOT NULL,
  size_label TEXT NOT NULL DEFAULT '',
  options JSONB NOT NULL DEFAULT '[]'::jsonb,
  start_still_url TEXT NOT NULL DEFAULT '' CHECK (
    start_still_url = ''
    OR start_still_url ~ '^https://'
    OR (start_still_url ~ '^(assets|videos)/[A-Za-z0-9_./-]+$' AND start_still_url NOT LIKE '%..%')
  ),
  build_video_url TEXT NOT NULL DEFAULT '' CHECK (
    build_video_url = ''
    OR build_video_url ~ '^https://'
    OR (build_video_url ~ '^(assets|videos)/[A-Za-z0-9_./-]+$' AND build_video_url NOT LIKE '%..%')
  ),
  end_plate_url TEXT NOT NULL DEFAULT '' CHECK (
    end_plate_url = ''
    OR end_plate_url ~ '^https://'
    OR (end_plate_url ~ '^(assets|videos)/[A-Za-z0-9_./-]+$' AND end_plate_url NOT LIKE '%..%')
  ),
  end_plate_alt TEXT NOT NULL DEFAULT '',
  reveal_seconds NUMERIC(4,2) NOT NULL DEFAULT 2.0,
  object_position TEXT NOT NULL DEFAULT '62% 50%',
  sort_order INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Idempotent migration for existing `hero_animations` tables
ALTER TABLE public.hero_animations ADD COLUMN IF NOT EXISTS size_label TEXT NOT NULL DEFAULT '';
ALTER TABLE public.hero_animations ADD COLUMN IF NOT EXISTS options JSONB NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE public.hero_animations DROP CONSTRAINT IF EXISTS hero_animations_start_still_url_check;
ALTER TABLE public.hero_animations DROP CONSTRAINT IF EXISTS hero_animations_build_video_url_check;
ALTER TABLE public.hero_animations DROP CONSTRAINT IF EXISTS hero_animations_end_plate_url_check;
ALTER TABLE public.hero_animations ADD CONSTRAINT hero_animations_start_still_url_check
  CHECK (
    start_still_url = ''
    OR start_still_url ~ '^https://'
    OR (start_still_url ~ '^(assets|videos)/[A-Za-z0-9_./-]+$' AND start_still_url NOT LIKE '%..%')
  );
ALTER TABLE public.hero_animations ADD CONSTRAINT hero_animations_build_video_url_check
  CHECK (
    build_video_url = ''
    OR build_video_url ~ '^https://'
    OR (build_video_url ~ '^(assets|videos)/[A-Za-z0-9_./-]+$' AND build_video_url NOT LIKE '%..%')
  );
ALTER TABLE public.hero_animations ADD CONSTRAINT hero_animations_end_plate_url_check
  CHECK (
    end_plate_url = ''
    OR end_plate_url ~ '^https://'
    OR (end_plate_url ~ '^(assets|videos)/[A-Za-z0-9_./-]+$' AND end_plate_url NOT LIKE '%..%')
  );

-- 3C. Gallery Items
CREATE TABLE IF NOT EXISTS public.gallery_items (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('Food', 'Interiors', 'Craft', 'Moments')),
  image_url TEXT NOT NULL,
  caption TEXT NOT NULL DEFAULT '',
  sort_order INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3D. Private Dining Packages
CREATE TABLE IF NOT EXISTS public.dining_packages (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  guests_label TEXT NOT NULL,
  description TEXT NOT NULL,
  features JSONB NOT NULL DEFAULT '[]'::jsonb,
  price_per_guest INT NOT NULL CHECK (price_per_guest > 0),
  image_url TEXT NOT NULL DEFAULT '',
  is_most_loved BOOLEAN NOT NULL DEFAULT FALSE,
  sort_order INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Apply strict Read-Only RLS to all catalog tables
DO $$
DECLARE
  tbl TEXT;
BEGIN
  FOREACH tbl IN ARRAY ARRAY['site_settings', 'hero_animations', 'gallery_items', 'dining_packages']
  LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', tbl);
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM anon, PUBLIC;', tbl);
    EXECUTE format('GRANT SELECT ON TABLE public.%I TO anon, authenticated;', tbl);
    EXECUTE format('DROP POLICY IF EXISTS "anon_read_%s" ON public.%I;', tbl, tbl);
    EXECUTE format(
      'CREATE POLICY "anon_read_%s" ON public.%I FOR SELECT TO anon, authenticated USING (is_active IS TRUE);',
      tbl, tbl
    );
  END LOOP;
END $$;

-- ----------------------------------------------------------------------------
-- 4. CUSTOMER SUBMISSION TABLES (WRITE-ONLY FOR ANON + DATABASE WAF TRIGGERS)
--    Anon can INSERT validated records only — ZERO SELECT / UPDATE / DELETE!
-- ----------------------------------------------------------------------------

-- 4A. Table Reservations
CREATE TABLE IF NOT EXISTS public.table_reservations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name TEXT NOT NULL CHECK (length(btrim(full_name)) BETWEEN 2 AND 80),
  phone TEXT NOT NULL CHECK (phone ~ '^[0-9+\-\s()]{7,20}$'),
  email TEXT NOT NULL DEFAULT '' CHECK (email = '' OR email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'),
  reservation_date DATE NOT NULL CHECK (reservation_date >= CURRENT_DATE),
  reservation_time TEXT NOT NULL CHECK (length(reservation_time) BETWEEN 3 AND 20),
  guests TEXT NOT NULL CHECK (length(guests) BETWEEN 1 AND 30),
  occasion TEXT NOT NULL DEFAULT '' CHECK (length(occasion) <= 60),
  special_requests TEXT NOT NULL DEFAULT '' CHECK (length(special_requests) <= 400),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status = 'pending'),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 4B. Private Dining Enquiries
CREATE TABLE IF NOT EXISTS public.private_dining_bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name TEXT NOT NULL CHECK (length(btrim(full_name)) BETWEEN 2 AND 80),
  contact TEXT NOT NULL CHECK (length(btrim(contact)) BETWEEN 6 AND 100),
  preferred_date DATE,
  guests TEXT NOT NULL CHECK (length(guests) BETWEEN 1 AND 40),
  package_name TEXT NOT NULL CHECK (length(package_name) BETWEEN 2 AND 100),
  notes TEXT NOT NULL DEFAULT '' CHECK (length(notes) <= 500),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status = 'pending'),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 4C. Online Food Orders (server-verified total price!)
CREATE TABLE IF NOT EXISTS public.food_orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_name TEXT NOT NULL CHECK (length(btrim(customer_name)) BETWEEN 2 AND 80),
  customer_phone TEXT NOT NULL CHECK (customer_phone ~ '^[0-9+\-\s()]{7,20}$'),
  items JSONB NOT NULL CHECK (jsonb_typeof(items) = 'array' AND jsonb_array_length(items) BETWEEN 1 AND 30),
  total_amount NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
  notes TEXT NOT NULL DEFAULT '' CHECK (length(notes) <= 300),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status = 'pending'),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 4D. Guest Suggestions (Contact Page — Write-Only RLS + WAF)
CREATE TABLE IF NOT EXISTS public.guest_suggestions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name TEXT NOT NULL CHECK (length(btrim(full_name)) BETWEEN 2 AND 80),
  phone TEXT NOT NULL CHECK (phone ~ '^[0-9+\-\s()]{7,20}$'),
  email TEXT NOT NULL CHECK (email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'),
  category TEXT NOT NULL CHECK (length(btrim(category)) BETWEEN 2 AND 40),
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  suggestion TEXT NOT NULL CHECK (length(btrim(suggestion)) BETWEEN 5 AND 1000),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status = 'pending'),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Strict Write-Only RLS on submission tables (anon CANNOT read/dump any customer data)
DO $$
DECLARE
  tbl TEXT;
BEGIN
  FOREACH tbl IN ARRAY ARRAY['table_reservations', 'private_dining_bookings', 'food_orders', 'guest_suggestions']
  LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', tbl);
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM anon, PUBLIC;', tbl);
    EXECUTE format('GRANT INSERT ON TABLE public.%I TO anon, authenticated;', tbl);
    EXECUTE format('DROP POLICY IF EXISTS "anon_insert_%s" ON public.%I;', tbl, tbl);
    EXECUTE format(
      'CREATE POLICY "anon_insert_%s" ON public.%I FOR INSERT TO anon, authenticated WITH CHECK (status = ''pending'');',
      tbl, tbl
    );
  END LOOP;
END $$;

-- ----------------------------------------------------------------------------
-- 5. DATABASE FIREWALL TRIGGERS (SANITIZATION + ANTI-SPAM + PRICE INTEGRITY)
-- ----------------------------------------------------------------------------

-- 5A. Table Reservations WAF Trigger (sanitize + max 3 bookings/phone/hour)
CREATE OR REPLACE FUNCTION public.waf_table_reservation()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  recent_count INT;
BEGIN
  NEW.full_name := public.sanitize_plain_text(NEW.full_name, 80);
  NEW.phone := public.sanitize_plain_text(NEW.phone, 20);
  NEW.email := lower(public.sanitize_plain_text(NEW.email, 120));
  NEW.occasion := public.sanitize_plain_text(NEW.occasion, 60);
  NEW.special_requests := public.sanitize_plain_text(NEW.special_requests, 400);
  NEW.status := 'pending';

  SELECT COUNT(*) INTO recent_count
  FROM public.table_reservations
  WHERE phone = NEW.phone
    AND created_at > now() - interval '1 hour';

  IF recent_count >= 3 THEN
    RAISE EXCEPTION 'Too many reservation requests. Please wait before trying again.'
      USING ERRCODE = 'P0001';
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_waf_table_reservation ON public.table_reservations;
CREATE TRIGGER trg_waf_table_reservation
  BEFORE INSERT ON public.table_reservations
  FOR EACH ROW EXECUTE FUNCTION public.waf_table_reservation();

-- 5B. Private Dining WAF Trigger (sanitize + max 3 enquiries/contact/hour)
CREATE OR REPLACE FUNCTION public.waf_private_dining()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  recent_count INT;
BEGIN
  NEW.full_name := public.sanitize_plain_text(NEW.full_name, 80);
  NEW.contact := public.sanitize_plain_text(NEW.contact, 100);
  NEW.package_name := public.sanitize_plain_text(NEW.package_name, 100);
  NEW.notes := public.sanitize_plain_text(NEW.notes, 500);
  NEW.status := 'pending';

  SELECT COUNT(*) INTO recent_count
  FROM public.private_dining_bookings
  WHERE contact = NEW.contact
    AND created_at > now() - interval '1 hour';

  IF recent_count >= 3 THEN
    RAISE EXCEPTION 'Too many enquiries submitted. Please try again later.'
      USING ERRCODE = 'P0001';
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_waf_private_dining ON public.private_dining_bookings;
CREATE TRIGGER trg_waf_private_dining
  BEFORE INSERT ON public.private_dining_bookings
  FOR EACH ROW EXECUTE FUNCTION public.waf_private_dining();

-- 5C. Food Orders WAF Trigger (sanitize + anti-flood + SERVER-SIDE PRICE CALCULATION)
CREATE OR REPLACE FUNCTION public.waf_food_order()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  recent_count INT;
  elem JSONB;
  item_id TEXT;
  qty INT;
  db_price NUMERIC(10,2);
  computed_total NUMERIC(10,2) := 0;
BEGIN
  NEW.customer_name := public.sanitize_plain_text(NEW.customer_name, 80);
  NEW.customer_phone := public.sanitize_plain_text(NEW.customer_phone, 20);
  NEW.notes := public.sanitize_plain_text(NEW.notes, 300);
  NEW.status := 'pending';

  SELECT COUNT(*) INTO recent_count
  FROM public.food_orders
  WHERE customer_phone = NEW.customer_phone
    AND created_at > now() - interval '1 hour';

  IF recent_count >= 5 THEN
    RAISE EXCEPTION 'Order rate limit exceeded. Please try again shortly.'
      USING ERRCODE = 'P0001';
  END IF;

  -- Recompute total authoritatively from `menu_items` so client cannot spoof prices
  FOR elem IN SELECT * FROM jsonb_array_elements(NEW.items)
  LOOP
    item_id := elem->>'id';
    qty := COALESCE((elem->>'qty')::INT, 0);
    IF qty < 1 OR qty > 25 THEN
      RAISE EXCEPTION 'Invalid item quantity.' USING ERRCODE = '22023';
    END IF;
    SELECT price INTO db_price
    FROM public.menu_items
    WHERE id = item_id AND is_available IS TRUE;

    IF db_price IS NULL THEN
      RAISE EXCEPTION 'Menu item % is unavailable.', item_id USING ERRCODE = '22023';
    END IF;
    computed_total := computed_total + (db_price * qty);
  END LOOP;

  NEW.total_amount := computed_total;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_waf_food_order ON public.food_orders;
CREATE TRIGGER trg_waf_food_order
  BEFORE INSERT ON public.food_orders
  FOR EACH ROW EXECUTE FUNCTION public.waf_food_order();

-- 5D. Guest Suggestions WAF Trigger (sanitize + max 5 suggestions/phone/hour)
CREATE OR REPLACE FUNCTION public.waf_guest_suggestion()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  recent_count INT;
BEGIN
  NEW.full_name := public.sanitize_plain_text(NEW.full_name, 80);
  NEW.phone := public.sanitize_plain_text(NEW.phone, 20);
  NEW.email := lower(public.sanitize_plain_text(NEW.email, 120));
  NEW.category := public.sanitize_plain_text(NEW.category, 40);
  NEW.suggestion := public.sanitize_plain_text(NEW.suggestion, 1000);
  NEW.status := 'pending';

  SELECT COUNT(*) INTO recent_count
  FROM public.guest_suggestions
  WHERE phone = NEW.phone
    AND created_at > now() - interval '1 hour';

  IF recent_count >= 5 THEN
    RAISE EXCEPTION 'Too many suggestions submitted. Please try again later.'
      USING ERRCODE = 'P0001';
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_waf_guest_suggestion ON public.guest_suggestions;
CREATE TRIGGER trg_waf_guest_suggestion
  BEFORE INSERT ON public.guest_suggestions
  FOR EACH ROW EXECUTE FUNCTION public.waf_guest_suggestion();

-- ----------------------------------------------------------------------------
-- 6. INITIAL SEED DATA (IDEMPOTENT — EDIT ANYTIME FROM SUPABASE TABLE EDITOR)
-- ----------------------------------------------------------------------------

INSERT INTO public.site_settings (
  id, brand_name, tagline, city, established_year, address, open_hours,
  phone_primary, phone_secondary, email_reservations, email_general,
  hero_eyebrow, hero_subtitle, about_story
) VALUES (
  'default',
  'SRI TABEMASHOU',
  'JAPANESE • THAI • INDO-CHINESE',
  'Vijayawada',
  '2018',
  'Shop 14, Main Road, Near Center, Vijayawada, Andhra Pradesh',
  'Open Daily  11 AM – 11 PM',
  '+91 88859 99948',
  '+91 866 245 6789',
  'sritabemashou@gmail.com',
  'hello@sritabemashou.com',
  'BURGER  •  SANDWICH  •  PIZZA  •  SHAWARMA  •  VEG FRIED SNACKS  •  INDO-CHINESE  •  FRIED CHICKEN  •  WAFFLES  •  MOCKTAILS  •  FALOODA  •  PLAIN SCOOPS  •  MILKSHAKES  •  THICKSHAKES',
  'An exquisite journey through Japanese precision, Thai soul and Indo-Chinese fire — crafted into unforgettable flavour, plated with grace.',
  'Born in the heart of Vijayawada, Sri Tabemashou began with a simple belief — that the finest dishes are born where cultures meet with respect. Our kitchen brings together Japanese precision, Thai soul and Indo-Chinese fire around a single table, where every guest becomes part of the story.'
) ON CONFLICT (id) DO UPDATE SET
  hero_eyebrow = EXCLUDED.hero_eyebrow;

INSERT INTO public.hero_animations (
  id, tab_label, title, subtitle, size_label, options, start_still_url, build_video_url, end_plate_url, end_plate_alt, reveal_seconds, object_position, sort_order
) VALUES
(
  'burger', 'BURGER', 'The Smash Burger', 'Double seared patty. Melted cheddar. House sauce.',
  'Brioche bun · Served hot', '["Classic Smash","Crispy Chicken","Peri-Peri Veg"]'::jsonb,
  '', 'videos/burger_build.mp4', '',
  'Double smash burger with melted cheddar', 6.2, '50% 50%', 1
),
(
  'sandwich', 'SANDWICH', 'The Pressed Melt', 'Toasted brioche. Melted cheddar. House slaw.',
  'Served warm', '["Classic Veg","Crispy Chicken","Club"]'::jsonb,
  '', '',
  'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&w=1400&q=85',
  'Grilled pressed sandwich', 2.0, '50% 50%', 2
),
(
  'pizza', 'PIZZA', 'The Fire Pizza', 'Charred crust. Sweet corn. Herb cheese.',
  '10 inch · 6 slices', '["Cheese & Herb","Sweet Corn","Spicy Paneer"]'::jsonb,
  '', 'videos/pizza_build.mp4', '',
  'Wood-fired cheese and sweet corn pizza', 4.2, '50% 50%', 3
),
(
  'shawarma', 'SHAWARMA', 'The Grill Shawarma', 'Char-grilled chicken. Creamy garlic toum. Warm pita.',
  'Served with garlic dip', '["Classic Chicken","Spicy Peri-Peri","Cheese Loaded"]'::jsonb,
  '', 'videos/shawarma_build.mp4', '',
  'Char-grilled chicken shawarma wrap with garlic dip', 6.0, '50% 50%', 4
),
(
  'noodles', 'NOODLES', 'The Wok Noodles', 'Soft noodles. Smoky wok toss. Scallions.',
  '', '["Veg Soft","Chicken Soft","Chili Garlic"]'::jsonb,
  '', 'videos/noodles_build.mp4', '',
  'Wok tossed soft noodles', 5.8, '50% 50%', 5
),
(
  'fried_rice', 'FRIED RICE', 'The Sizzling Fried Rice', 'Wok-seared grains. Soy garlic. Crisp veggies.',
  '', '["Veg Manchuria","Chicken Egg","Schezwan"]'::jsonb,
  '', 'videos/fried_rice_build.mp4', '',
  'Sizzling wok fried rice', 6.2, '50% 50%', 6
),
(
  'chicken', 'CHICKEN', 'The Crunch Bucket', 'Double fried. Sticky glaze. Sesame.',
  '8 pieces', '["Soy garlic","Yangnyeom","Honey butter"]'::jsonb,
  'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184626_0ba33727-a4ae-48c6-956b-b7b21f6a337d.png&w=1920&q=85',
  'https://d8j0ntlcm91z4.cloudfront.net/user_38xzZboKViGWJOttwIXH07lWA1P/hf_20261212_184718_b4dc50b9-9931-46a3-929a-765435f3cb91.mp4',
  'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184544_ef140212-c090-4256-a78a-b814a7214469.png&w=1920&q=85',
  'Korean fried chicken', 1.9, '62% 50%', 7
),
(
  'dumplings', 'DUMPLINGS', 'The Steamer', 'Pork and chive. Chili soy. Twelve pieces.',
  '', '[]'::jsonb,
  'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184624_3c9880c6-a7ed-4338-865e-1dee58fff0a8.png&w=1920&q=85',
  'https://d8j0ntlcm91z4.cloudfront.net/user_38xzZboKViGWJOttwIXH07lWA1P/hf_20261212_184714_1d925bed-7735-4b54-88fb-7e8dd1e6fd54.mp4',
  'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184537_8af92c4e-97aa-4845-a6ca-0ce8ff63b28f.png&w=1920&q=85',
  'Steamed dumplings', 2.2, '60% 50%', 8
),
(
  'fried_chicken', 'FRIED CHICKEN', 'The Crispy Fried Chicken', 'Golden crispy drumsticks. Fiery spice dust. House dip.',
  '6 pieces · Served hot', '["Classic Crispy","Peri-Peri","Smoky Garlic"]'::jsonb,
  '', 'videos/fried_chicken_build.mp4', '',
  'Crispy golden fried chicken bucket', 6.2, '50% 50%', 9
),
(
  'falooda', 'FALOODA', 'The Royal Falooda', 'Rose milk. Silky vermicelli. Sabja seeds & kulfi scoop.',
  '350 ml · Chilled', '["Royal Rose","Kesar Pista","Dry Fruit"]'::jsonb,
  '', '',
  'https://images.unsplash.com/photo-1551024709-8f23befc6f87?auto=format&fit=crop&w=1400&q=85',
  'Chilled royal rose falooda dessert', 2.0, '50% 45%', 10
),
(
  'milkshakes', 'MILKSHAKES', 'The Classic Shake', 'Chilled whole milk. Smooth scoop. Whipped cream.',
  '350 ml', '["Vanilla","Strawberry","Chocolate"]'::jsonb,
  '', 'videos/milkshakes_build.mp4', '',
  'Classic chocolate brownie milkshake', 6.2, '50% 45%', 11
),
(
  'thickshakes', 'THICKSHAKES', 'The Velvet Thickshake', 'Double scoop. Rich fudge. Crushed cookies.',
  '300 ml · Extra thick', '["Belgian Choco","Oreo Fudge","KitKat"]'::jsonb,
  '', '',
  'https://images.unsplash.com/photo-1563805042-7684c019e1cb?auto=format&fit=crop&w=1400&q=85',
  'Rich velvet thickshake', 2.0, '50% 50%', 12
),
(
  'bibimbap', 'BIBIMBAP', 'The Stone Bowl', 'Sizzling rice. Bulgogi beef. Gochujang.',
  '', '[]'::jsonb,
  'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184622_013f0a17-3d41-49a1-882a-6078dee5193c.png&w=1920&q=85',
  'https://d8j0ntlcm91z4.cloudfront.net/user_38xzZboKViGWJOttwIXH07lWA1P/hf_20261212_184711_d059fa76-242b-4d56-897a-73776729d4f7.mp4',
  'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184531_4c1d66bb-d81d-4b3f-a4df-5b0837613dc9.png&w=1920&q=85',
  'Stone pot bibimbap', 2.0, '62% 50%', 13
),
(
  'mojitos', 'MOJITOS', 'The Mint Mojito', 'Muddled mint. Fresh lime. Crushed ice fizz.',
  '400 ml · Chilled', '["Virgin Lime","Blue Curacao","Green Apple"]'::jsonb,
  '', '',
  'https://images.unsplash.com/photo-1551538827-9c037cb4f32a?auto=format&fit=crop&w=1400&q=85',
  'Fresh mint mojito', 2.0, '50% 45%', 14
) ON CONFLICT (id) DO UPDATE SET
  tab_label = EXCLUDED.tab_label,
  title = EXCLUDED.title,
  subtitle = EXCLUDED.subtitle,
  size_label = EXCLUDED.size_label,
  options = EXCLUDED.options,
  start_still_url = EXCLUDED.start_still_url,
  build_video_url = EXCLUDED.build_video_url,
  end_plate_url = EXCLUDED.end_plate_url,
  reveal_seconds = EXCLUDED.reveal_seconds,
  object_position = EXCLUDED.object_position,
  sort_order = EXCLUDED.sort_order,
  is_active = TRUE;

INSERT INTO public.dining_packages (
  id, name, guests_label, description, features, price_per_guest, image_url, is_most_loved, sort_order
) VALUES
(
  'intimate', 'The Intimate (8–16 Guests)', 'For 8 – 16 Guests',
  'A cosy private salon for family gatherings and close celebrations.',
  '["3-Course Signature Menu","Welcome Drink","Private Host & AV"]'::jsonb,
  1490, 'assets/pages/pkg_1_intimate.png', FALSE, 1
),
(
  'celebration', 'The Celebration (16–30 Guests)', 'For 16 – 30 Guests',
  'Perfect for birthdays, anniversaries and milestone celebrations.',
  '["4-Course Curated Menu","Signature Ramen & Sushi Platter","Decor & Floral Setup","Complimentary Cake"]'::jsonb,
  1990, 'assets/pages/pkg_2_celebration.png', TRUE, 2
),
(
  'corporate', 'The Corporate (20–40 Guests)', 'For 20 – 40 Guests',
  'Refined evenings for corporate dining, launches and executive hosting.',
  '["Bespoke Multi-Cuisine Menu","Premium Drinks Package","Projector & Sound System","Dedicated Event Manager"]'::jsonb,
  2490, 'assets/pages/pkg_3_corporate.png', FALSE, 3
) ON CONFLICT (id) DO NOTHING;

INSERT INTO public.gallery_items (id, title, category, image_url, caption, sort_order) VALUES
('g1',  'Signature Ramen',          'Food',      'assets/pages/gallery_1_ramen.png',          'Slow-simmered 12-hour broth lifted hot with hand-pulled wheat noodles.', 1),
('g2',  'Ramen & Sushi Signature',  'Food',      'assets/pages/gallery_2_sushi_platter.png',  'Hand-pressed salmon, tuna & ebi nigiri plated over dark basalt slate.', 2),
('g3',  'The Dining Room',          'Interiors', 'assets/pages/gallery_3_dining_room.png',    'Warm brass pendant lighting, emerald velvet seating & botanical arches.', 3),
('g4',  'Chef''s Craft',            'Craft',     'assets/pages/gallery_4_chef_craft.png',     'Every plate finished by hand at our open pass before reaching your table.', 4),
('g5',  'Fresh Nigiri',             'Food',      'assets/pages/gallery_5_fresh_nigiri.png',   'Daily sashimi-grade Norwegian salmon brushed with house nikiri.', 5),
('g6',  'An Evening at Tabemashou', 'Moments',   'assets/pages/gallery_6_evening.png',        'Candlelit dinners, warm tea service and unhurried conversation.', 6),
('g7',  'Signature Pour',           'Moments',   'assets/pages/gallery_7_signature_pour.png', 'Handcrafted botanical coolers with rosemary, fresh lime & chili.', 7),
('g8',  'At the Table',             'Moments',   'assets/pages/gallery_8_at_table.png',       'Shared platters designed for gathering around one table.', 8),
('g9',  'From Our Kitchen',         'Craft',     'assets/pages/gallery_9_from_kitchen.png',   'Ladling aromatic golden broth over wok-kissed aromatics.', 9),
('g10', 'Private Dining',           'Interiors', 'assets/pages/gallery_10_private_dining.png','Serene candlelit salon seating tailored for milestone evenings.', 10),
('g11', 'Plated to Perfection',     'Craft',     'assets/pages/gallery_11_plated.png',        'Crispy pan-seared mains accented with edible flowers and reduction glaze.', 11)
ON CONFLICT (id) DO NOTHING;

-- Optional: Seed signature Sri Tabemashou menu items (keeps existing rows intact!)
INSERT INTO public.menu_items (
  id, name, rating, review_count, price, description, image_url, is_veg, category, is_available, is_bestseller, badge, serves, spice_level, sort_order
) VALUES
('ITEM-SUSHI-01',   'Salmon Nigiri Set (8 pcs)',    4.9, '320+', 649, 'Fresh Norwegian salmon, sushi rice, wasabi, nikiri glaze.',                 'assets/menu/sushi.png',       FALSE, 'Japanese',     TRUE, TRUE,  'SIGNATURE',      'Serves 1-2', 1, 1),
('ITEM-RAMEN-02',   'Sri Tonkotsu Ramen',           4.8, '410+', 549, 'Rich 12-hour broth, seared chashu, ajitama egg, nori, spring onion.',       'assets/menu/ramen.png',       FALSE, 'Japanese',     TRUE, FALSE, 'CHEF''S PICK',   'Serves 1-2', 1, 2),
('ITEM-MOMOS-03',   'Steamed Chicken Momos (6 pcs)',4.7, '285+', 349, 'Hand-pleated dumplings with ginger-scallion filling and fiery red chutney.','assets/menu/momos.png',       FALSE, 'Indo-Chinese', TRUE, FALSE, 'POPULAR',        'Serves 1-2', 2, 3),
('ITEM-PADTHAI-04', 'Signature Pad Thai Prawn',     4.8, '360+', 449, 'Wok-tossed rice noodles, tamarind, egg, prawn and crushed peanuts.',        'assets/menu/pad_thai.png',    FALSE, 'Thai',         TRUE, FALSE, 'THAI FAVOURITE', 'Serves 1-2', 1, 4),
('ITEM-BIRYANI-05', 'Chicken Dum Biryani',          4.9, '520+', 499, 'Fragrant dum biryani layered with saffron, mint and raita.',                'assets/menu/biryani.png',     FALSE, 'Indo-Chinese', TRUE, FALSE, 'HOUSE SPECIAL',  'Serves 2',   2, 5),
('ITEM-HAKKA-06',   'Wok Hakka Noodles',            4.8, '310+', 399, 'Smoky wok noodles, crunchy exotic vegetables and burnt garlic-chilli oil.', 'assets/menu/noodles.png',     TRUE,  'Indo-Chinese', TRUE, FALSE, 'INDO-CHINESE',   'Serves 1-2', 2, 6),
('ITEM-CURRY-07',   'Thai Green Curry',             4.9, '240+', 499, 'Coconut green curry, Thai basil, bamboo shoot and jasmine rice.',           'assets/menu/green_curry.png', FALSE, 'Thai',         TRUE, FALSE, 'THAI CLASSIC',   'Serves 2',   2, 7),
('ITEM-MOJITO-08',  'Virgin Mojito',                4.9, '190+', 199, 'Fresh muddled mint, lime and sparkling soda, served chilled.',              'assets/menu/mojito.png',      TRUE,  'Beverages',    TRUE, FALSE, 'REFRESHER',      'Serves 1',   0, 8)
ON CONFLICT (id) DO NOTHING;
