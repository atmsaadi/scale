-- 1. PROFILES TABLE
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    firstname VARCHAR NOT NULL,
    lastname VARCHAR NOT NULL,
    phone VARCHAR UNIQUE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT chk_firstname_not_empty CHECK (char_length(trim(firstname)) > 0),
    CONSTRAINT chk_lastname_not_empty CHECK (char_length(trim(lastname)) > 0),
    CONSTRAINT chk_phone_not_empty CHECK (char_length(trim(phone)) > 0)
);

-- Index for phone lookups
CREATE INDEX IF NOT EXISTS idx_profiles_phone ON public.profiles(phone);


-- 2. STORES TABLE
CREATE TABLE IF NOT EXISTS public.stores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    name VARCHAR NOT NULL,
    slug VARCHAR UNIQUE NOT NULL,
    description TEXT,
    phone VARCHAR,
    whatsapp VARCHAR,
    wilaya VARCHAR,
    daira VARCHAR,
    commune VARCHAR,
    address TEXT,
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    logo_url TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT chk_name_not_empty CHECK (char_length(trim(name)) > 0),
    CONSTRAINT chk_slug_not_empty CHECK (char_length(trim(slug)) > 0)
);

-- Indices for stores table
CREATE INDEX IF NOT EXISTS idx_stores_user_id ON public.stores(user_id);
CREATE INDEX IF NOT EXISTS idx_stores_slug ON public.stores(slug);


-- 3. ENABLE ROW LEVEL SECURITY
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stores ENABLE ROW LEVEL SECURITY;


-- 4. RLS POLICIES FOR PROFILES
DROP POLICY IF EXISTS "Users can view their own profile" ON public.profiles;
CREATE POLICY "Users can view their own profile"
    ON public.profiles FOR SELECT
    USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;
CREATE POLICY "Users can update their own profile"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "Users can insert their own profile" ON public.profiles;
CREATE POLICY "Users can insert their own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = id);


-- 5. RLS POLICIES FOR STORES
DROP POLICY IF EXISTS "Users can view their own store" ON public.stores;
CREATE POLICY "Users can view their own store"
    ON public.stores FOR SELECT
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own store" ON public.stores;
CREATE POLICY "Users can update their own store"
    ON public.stores FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own store" ON public.stores;
CREATE POLICY "Users can insert their own store"
    ON public.stores FOR INSERT
    WITH CHECK (auth.uid() = user_id);


-- 6. AUTOMATIC TRIGGER FUNCTION ON USER REGISTRATION
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
    v_firstname VARCHAR;
    v_lastname VARCHAR;
    v_store_name VARCHAR;
    v_address VARCHAR;
    v_phone VARCHAR;
    v_base_slug VARCHAR;
    v_slug VARCHAR;
    v_counter INTEGER := 1;
BEGIN
    -- Check if profile already exists to prevent duplicate runs
    IF EXISTS (SELECT 1 FROM public.profiles WHERE id = NEW.id) THEN
        RETURN NEW;
    END IF;

    -- Check if the user is confirmed (either phone, email, or general confirmation)
    IF NEW.phone_confirmed_at IS NULL AND NEW.email_confirmed_at IS NULL AND NEW.confirmed_at IS NULL THEN
        RETURN NEW;
    END IF;

    -- Extract values from user_metadata JSON
    v_firstname := NEW.raw_user_meta_data->>'firstname';
    v_lastname := NEW.raw_user_meta_data->>'lastname';
    v_store_name := NEW.raw_user_meta_data->>'store_name';
    v_address := NEW.raw_user_meta_data->>'address';
    
    -- Supabase Auth phone field might be populated, or we look in metadata
    v_phone := COALESCE(NEW.phone, NEW.raw_user_meta_data->>'phone');

    -- Safety fallbacks if the user is registered directly through another channel without metadata
    v_firstname := COALESCE(v_firstname, 'Mohamed');
    v_lastname := COALESCE(v_lastname, 'Amine');
    v_store_name := COALESCE(v_store_name, 'Sneakers DZ');
    v_phone := COALESCE(v_phone, '0000000000');

    -- Insert Profile
    INSERT INTO public.profiles (id, firstname, lastname, phone, created_at, updated_at)
    VALUES (NEW.id, v_firstname, v_lastname, v_phone, now(), now())
    ON CONFLICT (id) DO UPDATE
    SET firstname = EXCLUDED.firstname,
        lastname = EXCLUDED.lastname,
        phone = EXCLUDED.phone,
        updated_at = now();

    -- Generate Slug
    -- Replace non-alphanumeric characters with hyphens, lowercase it
    v_base_slug := lower(regexp_replace(v_store_name, '[^a-zA-Z0-9]+', '-', 'g'));
    -- Trim leading and trailing hyphens
    v_base_slug := regexp_replace(v_base_slug, '^-+|-+$', '', 'g');
    
    -- Fallback slug if store name became empty
    IF v_base_slug = '' THEN
        v_base_slug := 'store';
    END IF;
    v_slug := v_base_slug;

    -- Collision resolution loop
    WHILE EXISTS (SELECT 1 FROM public.stores WHERE slug = v_slug) LOOP
        v_counter := v_counter + 1;
        v_slug := v_base_slug || '-' || v_counter;
    END LOOP;

    -- Insert Store
    INSERT INTO public.stores (
        id, user_id, name, slug, address, is_active, created_at, updated_at
    )
    VALUES (
        gen_random_uuid(), NEW.id, v_store_name, v_slug, v_address, true, now(), now()
    );

    RETURN NEW;
EXCEPTION WHEN OTHERS THEN
    -- Prevent failed transaction from silent failure
    RAISE EXCEPTION 'Failed to create profile or store for user: %', SQLERRM;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- 7. TRIGGER LINKING
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT OR UPDATE ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
