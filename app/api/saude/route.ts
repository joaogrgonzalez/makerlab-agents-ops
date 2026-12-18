import { getSql } from "@/lib/db";

export const dynamic = "force-dynamic";

export async function GET() {
  const sql = getSql();
  if (!sql) return Response.json({ banco: "sem DATABASE_URL" }, { status: 503 });
  try {
    await sql`select 1`;
    return Response.json({ banco: "ok" });
  } catch {
    return Response.json({ banco: "erro" }, { status: 503 });
  }
}
