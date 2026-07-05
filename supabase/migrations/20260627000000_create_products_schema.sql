-- Create products table
CREATE TABLE IF NOT EXISTS public.products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id UUID NOT NULL REFERENCES public.stores(id) ON DELETE CASCADE,
    name VARCHAR NOT NULL,
    category VARCHAR,
    description TEXT,
    price DECIMAL(10,2) NOT NULL DEFAULT 0,
    image_url TEXT,
    is_available BOOLEAN DEFAULT TRUE,
    colors_count INTEGER DEFAULT 0,
    sizes_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Enable RLS
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

-- RLS Policies
DROP POLICY IF EXISTS "Users can manage products for their own store" ON public.products;
CREATE POLICY "Users can manage products for their own store"
    ON public.products FOR ALL
    USING (EXISTS (
        SELECT 1 FROM public.stores
        WHERE id = products.store_id
        AND user_id = auth.uid()
    ));

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_products_store_id ON public.products(store_id);
