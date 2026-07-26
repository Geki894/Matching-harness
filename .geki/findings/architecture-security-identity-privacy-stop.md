# Architecture stop recheck — security, identity, privacy

- **Artifact:** `_bmad-output/architecture.md`
- **Artifact SHA-256:** `69175232f853b87d8279e1af5443f4c56484d907c329e2c2677b7648bcfadb25`
- **Packet:** `.geki/review/spec/architecture.md-security-identity-privacy-stop.json`
- **Packet hash:** `0d2368a1e2f87727a09ca2bb3bc822ed9174634191771e3bb7c48e5b6c6601f8`
- **Lens:** `security-identity-privacy-stop`
- **Stop result:** **NOT PASS — 1 material unresolved finding**

## SEC-STOP-01 — Direct Supabase Auth calls can bypass the application OTP gate

- **Severity:** High
- **Requirement:** Every ordinary OTP initiation must pass the same authoritative rate, destination, risk, egress-allowlist, and mail-quota admission checks before Supabase sends mail.
- **Evidence:** Section 6.1 says the web server initiates Supabase email OTP. Sections 17.9 and 17.18 make the application PostgreSQL limiter/quota reservation the enforcement point and say Auth initiation passes through that gate. Section 14 still exposes `NEXT_PUBLIC_SUPABASE_ANON_KEY`; the architecture does not prohibit browser Supabase Auth calls or define a Supabase-side control that makes direct `/auth/v1/otp` initiation equivalent to the application gate. The built-in Supabase SMTP limit in Section 3.1 is a coarse provider limit, not the account/destination/purpose policy in 17.9.
- **Risk:** Anyone who obtains the public project URL/key can call the Auth endpoint outside the Next.js gateway, trigger OTP mail to known cohort addresses, consume Brevo/Auth rate capacity without the reservation ledger, and bypass the course allowlist/risk policy. This can deny login/recovery to legitimate users and makes the claimed authoritative quota/privacy controls false.
- **Recommendation:** Make the Auth exposure contract explicit and prove it in a deployed negative test. If no browser Supabase access is needed, remove the `NEXT_PUBLIC` Auth configuration from the client bundle, keep the publishable credential server-only, and deny all client SDK Auth paths by policy/test. Independently configure the strongest Supabase-side CAPTCHA/rate controls available and reconcile direct Auth usage. If the Supabase Auth endpoint cannot be constrained to the required gate, replace ordinary OTP initiation with a server-controlled identity-proof flow whose mail dispatch consumes the application reservation before send.
- **User decision required:** No.
- **Confidence:** High
