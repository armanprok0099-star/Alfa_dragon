# ALFA DRAGON — ChatGPT command bridge

## Purpose
This bridge uses a private GitHub issue as a relay between the ChatGPT GitHub connector and the existing Supabase Edge Function. It does not use a browser session and does not change Supabase RLS.

## Current phase
Read-only prototype. The workflow accepts only an issue opened by the repository owner account `armanprok0099-star` with a title matching `[ALFA-DRAGON] READ <request-name>`. The issue body must be a strict JSON read request. Writes, SQL, arbitrary URLs, arbitrary code, and arbitrary API routes are rejected.

**Activation constraint:** GitHub only runs an `issues` workflow from the repository's default branch. This PR must be reviewed and merged before opening a test issue can trigger the workflow. It has not been merged or deployed.

## Required repository configuration
Set these GitHub Actions values in the private repository:
- Repository variable `SUPABASE_URL`: `https://lfzpyxfpktkpoemsivyj.supabase.co`
- Repository secret `SUPABASE_PUBLISHABLE_KEY`: the project's publishable key
- Repository secret `SUPABASE_USER_ACCESS_TOKEN`: a short-lived access token issued to the user's own Supabase session

Never put tokens in issue titles/bodies, comments, source files, commit messages, or logs. Do not send a token to ChatGPT.

## Important token lifecycle limitation
A Supabase access token expires. This prototype deliberately does not collect refresh tokens or store them. Therefore it is suitable only for a short controlled test after the secret is populated, not as a durable always-on connection. A production bridge needs a dedicated OAuth authorization-code + PKCE callback and a server-side token broker that securely stores and rotates the user's refresh token. That broker is not implemented in this phase.

## Test request
After the PR is merged and repository configuration is complete, create a GitHub issue titled `[ALFA-DRAGON] READ taj.crm cafes` and use this exact JSON body:

```json
{
  "action": "read",
  "module_key": "taj.crm",
  "table": "cafes",
  "limit": 10,
  "offset": 0
}
```

The workflow posts the result as an issue comment. The ChatGPT GitHub connector can then retrieve that comment. An empty result is not proof of a broken connection; inspect the API/RLS response and bootstrap state.

## Not yet enabled
- No create/update/delete operation.
- No CRM commit RPC.
- No automatic OAuth consent flow.
- No automatic token refresh.
- No production readiness claim.

## Security invariants
- User JWT is required by the existing API.
- RLS remains authoritative.
- No service-role key is sent to the runner or client.
- No anon access or `verify_jwt=false` bypass.
- No writes until preview/explicit confirmation/readback is implemented and tested.
