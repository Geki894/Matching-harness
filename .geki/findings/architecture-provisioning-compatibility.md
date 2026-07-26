# Correct Course — Geki 0.1 provisioning compatibility

- Severity: High, workflow-blocking
- Status: correction applied; pending independent review/readiness
- Evidence:
  - `.geki/distribution/src/architecture.mjs` chỉ chấp nhận Node backend khi `framework=nestjs`.
  - `frontend.surface` chỉ chấp nhận `web|frontend|fullstack|spa|dashboard|landing|product-ui`.
  - approved PostgreSQL metadata yêu cầu một giá trị `orm`; JSON `null` làm validation fail dù kiến trúc chủ ý không dùng ORM.
  - machine Architecture trước correction dùng `backend.framework=Next.js App Router`, `frontend.surface=desktop-web-1366-plus`, `database.orm=null`, nên `geki sync` chắc chắn fail.
- Affected artifacts:
  - `_bmad-output/architecture.md`
  - `.geki/architecture.json`
  - downstream Epic/Story source hashes
- Smallest correction:
  - giữ nguyên Next.js/Supabase runtime và mọi product/security/NFR decision;
  - biểu diễn provisioning là `frontend.surface=fullstack`, Next.js frontend framework, không chọn backend module riêng;
  - biểu diễn “không ORM” bằng string `none`;
  - thêm ADR-008 và revalidate downstream hashes/contracts.
- Product/scope/cost impact: none; ngân sách 0 đồng và all integration gates không đổi.
- Rejected alternative: đổi sang NestJS + frontend riêng chỉ để thỏa enum Geki; tăng scope, deployment và context switching trái ADR-001.
