-- Restrict direct execution of the SECURITY DEFINER trigger function.
-- The function is attached only to public.cafes as a trigger; keep service_role access.
revoke execute on function public.assign_taj_cafe_code() from public;
