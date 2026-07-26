# Architecture closure stop — security/auth mail

- **Artifact:** `_bmad-output/architecture.md`
- **Artifact SHA-256:** `df4e76a0917671c5ba621c9ecff9728dfee4d950088541b104e1872a29a6ea8b`
- **Packet:** `.geki/review/spec/architecture.md-security-auth-mail-closure.json`
- **Packet hash:** `fcfd64cbccadb6c212ae86effa2e0fd957e12d51726b1f524f796a4c3a2946cc`
- **Lens:** `security-auth-mail-closure`
- **Closure result:** **PASS — direct Auth mail bypass is closed at Architecture contract level**

No material regression was found in the requested closure scope.

Evidence:

- Section 6.1 makes OTP initiation server-only, requires a short-lived `auth_mail_reservation`, binds its nonce to an allowlisted `redirect_to`, and forbids Supabase URL/publishable key/Auth SDK in the browser bundle.
- Sections 8.4 and 17.18 require Supabase Send Email Hook to verify its signed invocation and atomically consume the exact unexpired reservation before any Brevo request. Missing, invalid, wrong-purpose/destination, or replayed reservations fail generically without sending.
- Section 17.18 requires both a client-bundle/source-map scan and a hosted direct-Auth negative test proving that missing/invalid reservations produce no provider request or unreserved quota consumption.

This PASS does not assert zero implementation/provider risk. It is conditional on `GATE-MAIL-01` producing the specified deployed negative-test evidence; failure of the hook, reservation-consumption contract, or direct-endpoint test reopens the stop.
