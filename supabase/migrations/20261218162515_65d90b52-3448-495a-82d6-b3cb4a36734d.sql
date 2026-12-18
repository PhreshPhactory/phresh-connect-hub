-- affiliate_signups
DROP POLICY IF EXISTS "Anyone can submit affiliate signup" ON public.affiliate_signups;
CREATE POLICY "Anyone can submit affiliate signup" ON public.affiliate_signups
FOR INSERT TO public
WITH CHECK (
  email ~* '^[^\s@]+@[^\s@]+\.[^\s@]+$' AND length(email) <= 255
  AND length(btrim(full_name)) BETWEEN 1 AND 200
  AND length(coalesce(phone, '')) <= 50
  AND length(coalesce(whatsapp, '')) <= 50
  AND length(coalesce(text_contact, '')) <= 50
  AND length(coalesce(instagram, '')) <= 300
  AND length(coalesce(tiktok, '')) <= 300
  AND length(coalesce(youtube, '')) <= 300
  AND length(coalesce(facebook, '')) <= 300
  AND length(coalesce(twitter, '')) <= 300
  AND length(coalesce(paypal, '')) <= 255
  AND length(coalesce(country, '')) <= 100
  AND cardinality(product_categories) <= 50
);

-- holiday_sprint_applications
DROP POLICY IF EXISTS "Anyone can submit applications" ON public.holiday_sprint_applications;
CREATE POLICY "Anyone can submit applications" ON public.holiday_sprint_applications
FOR INSERT TO public
WITH CHECK (
  email ~* '^[^\s@]+@[^\s@]+\.[^\s@]+$' AND length(email) <= 255
  AND length(btrim(full_name)) BETWEEN 1 AND 200
  AND length(btrim(brand_name)) BETWEEN 1 AND 200
  AND length(coalesce(brand_website, '')) <= 2000
  AND length(coalesce(social_handle, '')) <= 300
  AND length(coalesce(affiliate_platform, '')) <= 300
  AND length(products_description) <= 50000
  AND length(desired_results) <= 100000
  AND length(biggest_challenge) <= 20000
  AND coalesce(cardinality(materials_urls), 0) <= 200
);

-- live_shopping_waitlist
DROP POLICY IF EXISTS "Anyone can join waitlist" ON public.live_shopping_waitlist;
CREATE POLICY "Anyone can join waitlist" ON public.live_shopping_waitlist
FOR INSERT TO public
WITH CHECK (
  email ~* '^[^\s@]+@[^\s@]+\.[^\s@]+$' AND length(email) <= 255
  AND length(btrim(name)) BETWEEN 1 AND 200
  AND cardinality(categories) <= 50
  AND length(coalesce(website, '')) <= 2000
  AND length(coalesce(phone, '')) <= 50
  AND length(coalesce(affiliate_program, '')) <= 300
);

-- newsletter_subscribers
DROP POLICY IF EXISTS "Anyone can subscribe to newsletter" ON public.newsletter_subscribers;
CREATE POLICY "Anyone can subscribe to newsletter" ON public.newsletter_subscribers
FOR INSERT TO public
WITH CHECK (
  email ~* '^[^\s@]+@[^\s@]+\.[^\s@]+$' AND length(email) <= 255
  AND length(coalesce(name, '')) <= 200
  AND length(btrim(source)) BETWEEN 1 AND 500
);

-- socially_selling_food_enrollments
DROP POLICY IF EXISTS "Anyone can submit enrollment" ON public.socially_selling_food_enrollments;
CREATE POLICY "Anyone can submit enrollment" ON public.socially_selling_food_enrollments
FOR INSERT TO public
WITH CHECK (
  email ~* '^[^\s@]+@[^\s@]+\.[^\s@]+$' AND length(email) <= 255
  AND length(google_email) <= 255
  AND length(coalesce(name, '')) <= 200
  AND length(coalesce(business_name, '')) <= 300
  AND length(business_city_state) <= 300
  AND length(business_website) <= 2000
  AND cardinality(selected_sessions) BETWEEN 1 AND 20
  AND confidence_level BETWEEN 1 AND 10
  AND length(coalesce(accommodations, '')) <= 2000
  AND payment_status = 'pending'
  AND stripe_session_id IS NULL
  AND coalesce(total_amount, 0) BETWEEN 0 AND 1000000
);

-- video_reel_submissions: rows are created only by the checkout function (service role)
DROP POLICY IF EXISTS "Anyone can create submissions" ON public.video_reel_submissions;

-- storage: remove anonymous uploads to video-reel-submissions
DROP POLICY IF EXISTS "Anyone can upload video reel submissions" ON storage.objects;

-- storage: bind holiday sprint uploads to the uploader
DROP POLICY IF EXISTS "Authenticated users can upload holiday sprint materials" ON storage.objects;
CREATE POLICY "Authenticated users can upload holiday sprint materials" ON storage.objects
FOR INSERT TO authenticated
WITH CHECK (
  bucket_id = 'holiday-sprint-materials'
  AND owner_id = (select auth.uid()::text)
);