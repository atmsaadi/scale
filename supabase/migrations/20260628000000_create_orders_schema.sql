-- Create orders table
CREATE TABLE IF NOT EXISTS public.orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id UUID NOT NULL REFERENCES public.stores(id) ON DELETE CASCADE,
    product_name VARCHAR NOT NULL,
    product_image_url TEXT,
    variant_details VARCHAR,
    customer_name VARCHAR NOT NULL,
    customer_phone VARCHAR NOT NULL,
    city VARCHAR NOT NULL,
    total_price DECIMAL(10,2) NOT NULL DEFAULT 0,
    status VARCHAR NOT NULL DEFAULT 'En attente', -- En attente, Confirmée, Livrée, Annulée
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Enable RLS
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

-- RLS Policies
DROP POLICY IF EXISTS "Users can manage orders for their own store" ON public.orders;
CREATE POLICY "Users can manage orders for their own store"
    ON public.orders FOR ALL
    USING (EXISTS (
        SELECT 1 FROM public.stores
        WHERE id = orders.store_id
        AND user_id = auth.uid()
    ));

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_orders_store_id ON public.orders(store_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON public.orders(status);
