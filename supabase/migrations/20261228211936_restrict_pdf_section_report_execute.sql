-- Keep section PDF export RPC callable only by authenticated users.
-- The function still enforces auth.uid(), organization membership, module allowlists,
-- and explicit final confirmation internally.
REVOKE ALL ON FUNCTION public.request_pdf_section_report(uuid,text,text,text,boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.request_pdf_section_report(uuid,text,text,text,boolean) TO authenticated;
