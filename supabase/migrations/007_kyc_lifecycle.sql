-- ============================================================================
-- Margly Platform — Migration 007: Full Sequenced KYC Lifecycle
-- Flow: pending -> changes_requested -> resubmitted -> verified | rejected
-- Supports per-document re-upload requests (e.g. Live Selfie, Aadhaar Back)
-- for both Drivers and Mechanics with strict RLS and immutable audit logging.
-- ============================================================================

SET search_path TO public, extensions;

-- 1. Expand users.kyc_status to include changes_requested & resubmitted
ALTER TABLE public.users
  DROP CONSTRAINT IF EXISTS users_kyc_status_check;

ALTER TABLE public.users
  ADD CONSTRAINT users_kyc_status_check
    CHECK (kyc_status IN ('pending', 'changes_requested', 'resubmitted', 'verified', 'rejected')),
  ADD COLUMN IF NOT EXISTS kyc_note TEXT,
  ADD COLUMN IF NOT EXISTS kyc_updated_at TIMESTAMPTZ NOT NULL DEFAULT now();

-- 2. Per-document review metadata on mechanic_documents
ALTER TABLE public.mechanic_documents
  ADD COLUMN IF NOT EXISTS review_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (review_status IN ('pending', 'verified', 'reupload_required', 'rejected')),
  ADD COLUMN IF NOT EXISTS issue_note TEXT,
  ADD COLUMN IF NOT EXISTS reviewed_by UUID REFERENCES public.users(id),
  ADD COLUMN IF NOT EXISTS reviewed_at TIMESTAMPTZ;

-- 3. Unified driver_documents table (DL Front, Selfie, Masked Aadhaar Front/Back)
CREATE TABLE IF NOT EXISTS public.driver_documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  driver_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  doc_type TEXT NOT NULL CHECK (doc_type IN ('dl_front', 'live_selfie', 'aadhaar_front', 'aadhaar_back')),
  storage_path TEXT NOT NULL,
  review_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (review_status IN ('pending', 'verified', 'reupload_required', 'rejected')),
  issue_note TEXT,
  reviewed_by UUID REFERENCES public.users(id),
  reviewed_at TIMESTAMPTZ,
  uploaded_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (driver_id, doc_type)
);

ALTER TABLE public.driver_documents ENABLE ROW LEVEL SECURITY;

CREATE POLICY driver_docs_read ON public.driver_documents FOR SELECT TO authenticated
  USING (driver_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'kyc_officer']));

CREATE POLICY driver_docs_insert ON public.driver_documents FOR INSERT TO authenticated
  WITH CHECK (driver_id = auth.uid());

CREATE POLICY driver_docs_update_owner ON public.driver_documents FOR UPDATE TO authenticated
  USING (driver_id = auth.uid() AND review_status IN ('reupload_required', 'pending'))
  WITH CHECK (driver_id = auth.uid());

CREATE POLICY driver_docs_update_admin ON public.driver_documents FOR UPDATE TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'kyc_officer']));

-- 4. RPC: Admin/KYC Officer requests specific document re-upload(s)
CREATE OR REPLACE FUNCTION public.admin_request_kyc_reupload(
  p_user_id UUID,
  p_doc_types TEXT[],
  p_note TEXT
) RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_role TEXT;
BEGIN
  IF NOT public.has_admin_role(ARRAY['super_admin', 'kyc_officer']) THEN
    RAISE EXCEPTION 'KYC Officer or Super Admin access required';
  END IF;
  IF COALESCE(trim(p_note), '') = '' THEN
    RAISE EXCEPTION 'A clear re-upload reason is mandatory';
  END IF;

  SELECT role INTO v_role FROM public.users WHERE id = p_user_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'User not found'; END IF;

  UPDATE public.users SET
    kyc_status = 'changes_requested',
    kyc_note = left(trim(p_note), 300),
    kyc_updated_at = now()
  WHERE id = p_user_id;

  IF v_role = 'mechanic' THEN
    UPDATE public.mechanic_documents SET
      review_status = 'reupload_required',
      issue_note = left(trim(p_note), 240),
      reviewed_by = auth.uid(),
      reviewed_at = now()
    WHERE mechanic_id = p_user_id
      AND doc_type = ANY(p_doc_types);
  ELSE
    UPDATE public.driver_documents SET
      review_status = 'reupload_required',
      issue_note = left(trim(p_note), 240),
      reviewed_by = auth.uid(),
      reviewed_at = now()
    WHERE driver_id = p_user_id
      AND doc_type = ANY(p_doc_types);
  END IF;

  PERFORM public.write_audit_log(
    'kyc_changes_requested', v_role, p_user_id::text,
    NULL,
    jsonb_build_object('doc_types', p_doc_types, 'note', left(trim(p_note), 240)),
    left(trim(p_note), 240),
    NULL
  );

  RETURN jsonb_build_object('ok', true, 'kyc_status', 'changes_requested');
END;
$$;

-- 5. RPC: Driver / Mechanic re-uploads a flagged document & resubmits
CREATE OR REPLACE FUNCTION public.user_resubmit_kyc_doc(
  p_doc_type TEXT,
  p_storage_path TEXT
) RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_role TEXT;
  v_remaining INT := 0;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Authentication required'; END IF;
  SELECT role INTO v_role FROM public.users WHERE id = v_uid;

  IF v_role = 'mechanic' THEN
    UPDATE public.mechanic_documents SET
      storage_path = p_storage_path,
      review_status = 'pending',
      issue_note = NULL,
      uploaded_at = now()
    WHERE mechanic_id = v_uid AND doc_type = p_doc_type;

    SELECT COUNT(*) INTO v_remaining
    FROM public.mechanic_documents
    WHERE mechanic_id = v_uid AND review_status = 'reupload_required';
  ELSE
    INSERT INTO public.driver_documents (driver_id, doc_type, storage_path, review_status)
    VALUES (v_uid, p_doc_type, p_storage_path, 'pending')
    ON CONFLICT (driver_id, doc_type) DO UPDATE SET
      storage_path = EXCLUDED.storage_path,
      review_status = 'pending',
      issue_note = NULL,
      uploaded_at = now();

    SELECT COUNT(*) INTO v_remaining
    FROM public.driver_documents
    WHERE driver_id = v_uid AND review_status = 'reupload_required';
  END IF;

  IF v_remaining = 0 THEN
    UPDATE public.users SET
      kyc_status = 'resubmitted',
      kyc_note = 'Applicant re-uploaded requested documents',
      kyc_updated_at = now()
    WHERE id = v_uid;
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'remaining_reuploads', v_remaining,
    'kyc_status', CASE WHEN v_remaining = 0 THEN 'resubmitted' ELSE 'changes_requested' END
  );
END;
$$;
