-- ==============================================================================
-- SUPABASE AUTHENTICATION SCHEMA FOR SADIA FITNESS ZONE
-- ==============================================================================
-- This script sets up the complete authentication system with profiles,
-- email verification, and secure RLS policies.
-- ==============================================================================

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ==============================================================================
-- 1. PROFILES TABLE
-- ==============================================================================
-- This table extends the auth.users table with additional user information
-- ==============================================================================

CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT,
    avatar_url TEXT,
    address TEXT,
    age INTEGER,
    health_condition TEXT,
    wakeup_time TEXT,
    user_level INTEGER DEFAULT 1,
    is_email_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create index on email for faster lookups
CREATE INDEX IF NOT EXISTS idx_profiles_email ON public.profiles(email);

-- Function to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-update updated_at
CREATE TRIGGER on_profiles_updated
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ==============================================================================
-- 2. AUTOMATIC PROFILE CREATION TRIGGER
-- ==============================================================================
-- This trigger automatically creates a profile when a new user signs up
-- ==============================================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, full_name, avatar_url, is_email_verified)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'full_name', ''),
        COALESCE(NEW.raw_user_meta_data->>'avatar_url', ''),
        NEW.email_confirmed_at IS NOT NULL
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Drop existing trigger if exists
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Create the trigger
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

-- ==============================================================================
-- 3. UPDATE PROFILE ON EMAIL VERIFICATION
-- ==============================================================================
-- This trigger updates the is_email_verified flag when user confirms email
-- ==============================================================================

CREATE OR REPLACE FUNCTION public.handle_email_verification()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE public.profiles
    SET is_email_verified = TRUE,
        updated_at = NOW()
    WHERE id = NEW.id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Drop existing trigger if exists
DROP TRIGGER IF EXISTS on_auth_user_updated ON auth.users;

-- Create the trigger
CREATE TRIGGER on_auth_user_updated
    AFTER UPDATE OF email_confirmed_at ON auth.users
    FOR EACH ROW
    WHEN (OLD.email_confirmed_at IS NULL AND NEW.email_confirmed_at IS NOT NULL)
    EXECUTE FUNCTION public.handle_email_verification();

-- ==============================================================================
-- 4. STORAGE BUCKET FOR AVATARS
-- ==============================================================================
-- Create a storage bucket for user avatars
-- ==============================================================================

-- Insert storage bucket (run this in Supabase dashboard or use SQL editor)
-- If bucket doesn't exist, you'll need to create it via dashboard
-- Bucket name: avatars
-- Public: true

-- ==============================================================================
-- 5. ROW LEVEL SECURITY (RLS) POLICIES
-- ==============================================================================

-- Enable RLS on profiles table
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Policy: Anyone can view profiles (public profiles)
CREATE POLICY "Profiles are viewable by everyone"
    ON public.profiles FOR SELECT
    USING (true);

-- Policy: Users can insert their own profile (handled by trigger, but policy for safety)
CREATE POLICY "Users can insert their own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = id);

-- Policy: Users can update their own profile
CREATE POLICY "Users can update own profile"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = id);

-- Policy: Users can delete their own profile
CREATE POLICY "Users can delete own profile"
    ON public.profiles FOR DELETE
    USING (auth.uid() = id);

-- ==============================================================================
-- 6. HELPER FUNCTIONS
-- ==============================================================================

-- Function to get current user profile
CREATE OR REPLACE FUNCTION public.get_current_user_profile()
RETURNS TABLE (
    id UUID,
    email TEXT,
    full_name TEXT,
    avatar_url TEXT,
    address TEXT,
    age INTEGER,
    health_condition TEXT,
    wakeup_time TEXT,
    user_level INTEGER,
    is_email_verified BOOLEAN,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
) AS $$
BEGIN
    RETURN QUERY
    SELECT p.*
    FROM public.profiles p
    WHERE p.id = auth.uid();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to check if email is verified
CREATE OR REPLACE FUNCTION public.is_email_verified()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.profiles
        WHERE id = auth.uid() AND is_email_verified = TRUE
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ==============================================================================
-- 7. DELETE ACCOUNT FUNCTION
-- ==============================================================================
-- Security definer function to allow users to delete their own account
-- ==============================================================================

CREATE OR REPLACE FUNCTION public.delete_user_account()
RETURNS void AS $$
BEGIN
    -- Delete from profiles (cascade will handle related data)
    DELETE FROM public.profiles WHERE id = auth.uid();
    -- Delete from auth.users
    DELETE FROM auth.users WHERE id = auth.uid();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ==============================================================================
-- 8. CLEANUP EXISTING DATA (OPTIONAL - USE WITH CAUTION)
-- ==============================================================================
-- Uncomment the following lines if you need to reset the database
-- DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
-- DROP TRIGGER IF EXISTS on_auth_user_updated ON auth.users;
-- DROP TRIGGER IF EXISTS on_profiles_updated ON public.profiles;
-- DROP FUNCTION IF EXISTS public.handle_new_user();
-- DROP FUNCTION IF EXISTS public.handle_email_verification();
-- DROP FUNCTION IF EXISTS public.handle_updated_at();
-- DROP TABLE IF EXISTS public.profiles CASCADE;
-- ==============================================================================

-- ==============================================================================
-- SETUP INSTRUCTIONS
-- ==============================================================================
-- 1. Run this SQL script in your Supabase project's SQL Editor
-- 2. Create a storage bucket named 'avatars' in Supabase Dashboard
--    - Make it public
--    - Enable RLS on the bucket
-- 3. Configure email templates in Supabase Dashboard > Authentication > Email Templates
-- 4. Enable email confirmation in Supabase Dashboard > Authentication > Providers > Email
-- ==============================================================================
