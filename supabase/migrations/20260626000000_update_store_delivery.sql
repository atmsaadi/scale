-- Add delivery settings to stores table
ALTER TABLE public.stores
ADD COLUMN IF NOT EXISTS is_delivery_enabled BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS is_free_delivery_enabled BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS delivery_notes TEXT;
