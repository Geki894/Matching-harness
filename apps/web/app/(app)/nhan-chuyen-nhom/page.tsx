import { ClaimLeadershipForm } from "../../../src/ui/story-s04_3/claim-leadership-form";
export default async function NhanChuyenNhomPage({
  searchParams,
}: {
  searchParams: Promise<{ transfer?: string }>;
}) {
  return (
    <main className="auth-shell">
      <ClaimLeadershipForm transferId={(await searchParams).transfer ?? ""} />
    </main>
  );
}
