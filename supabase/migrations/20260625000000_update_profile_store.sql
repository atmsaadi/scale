-- Update profiles table
ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- Update stores table
ALTER TABLE public.stores
ADD COLUMN IF NOT EXISTS banner_url TEXT,
ADD COLUMN IF NOT EXISTS facebook_url TEXT,
ADD COLUMN IF NOT EXISTS instagram_url TEXT,
ADD COLUMN IF NOT EXISTS tiktok_url TEXT;

-- Create delivery_rates table
CREATE TABLE IF NOT EXISTS public.delivery_rates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id UUID NOT NULL REFERENCES public.stores(id) ON DELETE CASCADE,
    zone_name VARCHAR NOT NULL,
    price DECIMAL(10,2) NOT NULL DEFAULT 0,
    cities TEXT[] NOT NULL DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE(store_id, zone_name)
);

-- Enable RLS for delivery_rates
ALTER TABLE public.delivery_rates ENABLE ROW LEVEL SECURITY;

-- RLS Policies for delivery_rates
CREATE POLICY "Users can view delivery rates for their own store"
    ON public.delivery_rates FOR SELECT
    USING (EXISTS (
        SELECT 1 FROM public.stores
        WHERE id = delivery_rates.store_id
        AND user_id = auth.uid()
    ));

CREATE POLICY "Users can manage delivery rates for their own store"
    ON public.delivery_rates FOR ALL
    USING (EXISTS (
        SELECT 1 FROM public.stores
        WHERE id = delivery_rates.store_id
        AND user_id = auth.uid()
    ))
    WITH CHECK (EXISTS (
        SELECT 1 FROM public.stores
        WHERE id = delivery_rates.store_id
        AND user_id = auth.uid()
    ));
