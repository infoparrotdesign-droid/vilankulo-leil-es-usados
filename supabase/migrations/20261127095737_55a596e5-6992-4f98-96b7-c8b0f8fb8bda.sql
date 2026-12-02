-- Reconstructed from the exact statement recorded in the linked Supabase project.
-- This migration was already applied remotely; restoring its source keeps GitHub
-- and the remote migration ledger aligned without replaying or broadening the change.
DROP POLICY IF EXISTS "marketplace_photos_read_active" ON storage.objects;
