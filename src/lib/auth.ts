export async function completeSession(accessToken: string, admin = false) {
  const response = await fetch(admin ? "/api/auth/admin/complete" : "/api/auth/complete", {
    method: "POST",
    headers: { Authorization: `Bearer ${accessToken}` },
  });
  const result = await response.json();
  if (!response.ok) throw new Error(result.error ?? "Akun ini belum mendapat akses aktif.");
}
