-- Dedicated, atomic customer-profile registration without creating a visit report.
-- Uses the authenticated caller's RLS context and the existing TAJ CRM write gate.

CREATE OR REPLACE FUNCTION public.alfa_dragon_create_customer_profile(
  p_organization_id uuid,
  p_cafe jsonb,
  p_contact jsonb DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
DECLARE
  v_actor uuid := auth.uid();
  v_org uuid := p_organization_id;
  v_cafe_id uuid;
  v_contact_id uuid;
  v_name text;
  v_territory_id uuid;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'AUTH_REQUIRED' USING errcode='28000';
  END IF;
  PERFORM set_config('app.taj_crm_write','on',true);
  IF v_org IS NULL OR NOT private.can_write_taj_crm_org(v_org) THEN
    RAISE EXCEPTION 'ORG_WRITE_FORBIDDEN' USING errcode='42501';
  END IF;
  IF p_cafe IS NULL OR jsonb_typeof(p_cafe) <> 'object' THEN
    RAISE EXCEPTION 'CAFE_REQUIRED' USING errcode='22023';
  END IF;

  v_name := nullif(btrim(p_cafe->>'name'),'');
  IF v_name IS NULL THEN
    RAISE EXCEPTION 'CAFE_NAME_REQUIRED' USING errcode='22023';
  END IF;

  v_territory_id := nullif(p_cafe->>'territory_id','')::uuid;
  IF v_territory_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM public.territories t
    WHERE t.id=v_territory_id AND t.organization_id=v_org
  ) THEN
    RAISE EXCEPTION 'TERRITORY_NOT_FOUND' USING errcode='P0002';
  END IF;

  INSERT INTO public.cafes(
    name,territory_id,address,neighborhood,city,phone,needs_summary,
    monthly_consumption_kg,current_supplier,notes,organization_id,
    cooperation_status,cooperation_status_updated_at
  )
  VALUES(
    v_name,v_territory_id,nullif(btrim(p_cafe->>'address'),''),
    nullif(btrim(p_cafe->>'neighborhood'),''),
    coalesce(nullif(btrim(p_cafe->>'city'),''),'تهران'),
    nullif(btrim(p_cafe->>'phone'),''),
    nullif(btrim(p_cafe->>'needs_summary'),''),
    nullif(p_cafe->>'monthly_consumption_kg','')::numeric,
    nullif(btrim(p_cafe->>'current_supplier'),''),
    nullif(btrim(p_cafe->>'notes'),''),
    v_org,
    coalesce(nullif(p_cafe->>'cooperation_status',''),'negotiation'),
    now()
  )
  RETURNING id INTO v_cafe_id;

  IF p_contact IS NOT NULL
     AND jsonb_typeof(p_contact)='object'
     AND nullif(btrim(p_contact->>'full_name'),'') IS NOT NULL THEN
    INSERT INTO public.customer_contacts(
      cafe_id,full_name,role_title,phone,contact_role,is_primary,
      is_decision_maker,notes,organization_id,created_by,updated_by
    )
    VALUES(
      v_cafe_id,btrim(p_contact->>'full_name'),
      nullif(btrim(p_contact->>'role_title'),''),
      coalesce(nullif(btrim(p_contact->>'phone'),''),nullif(btrim(p_cafe->>'phone'),'')),
      coalesce(nullif(btrim(p_contact->>'contact_role'),''),'purchasing'),
      true,coalesce((p_contact->>'is_decision_maker')::boolean,false),
      nullif(btrim(p_contact->>'notes'),''),v_org,v_actor,v_actor
    )
    RETURNING id INTO v_contact_id;
  END IF;

  RETURN jsonb_build_object(
    'saved',true,
    'cafe_id',v_cafe_id,
    'contact_id',v_contact_id,
    'organization_id',v_org
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.alfa_dragon_create_customer_profile(uuid,jsonb,jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.alfa_dragon_create_customer_profile(uuid,jsonb,jsonb) TO authenticated;

COMMENT ON FUNCTION public.alfa_dragon_create_customer_profile(uuid,jsonb,jsonb) IS
'Atomically creates one TAJ customer profile and its primary contact using the authenticated caller JWT, RLS, and the controlled CRM write authorization gate. Does not create a visit report.';
