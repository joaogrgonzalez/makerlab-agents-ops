import { getSql } from "@/lib/db";

export const dynamic = "force-dynamic";

async function statusDoBanco(): Promise<{ ok: boolean; texto: string }> {
  const sql = getSql();
  if (!sql) return { ok: false, texto: "Banco ainda não ligado: instale o Neon pela aba Storage do Vercel." };
  try {
    const rows = (await sql`select count(*)::int as n from workspaces`) as { n: number }[];
    return { ok: true, texto: `Banco ligado. Produtos cadastrados: ${rows[0]?.n ?? 0}.` };
  } catch {
    return { ok: false, texto: "Banco ligado, mas as tabelas ainda não foram criadas." };
  }
}

export default async function Home() {
  const banco = await statusDoBanco();
  const ia = Boolean(process.env.ANTHROPIC_API_KEY);
  const itens = [
    { nome: "Banco de dados (Neon)", ok: banco.ok, texto: banco.texto },
    {
      nome: "API do Claude",
      ok: ia,
      texto: ia ? "Chave configurada." : "Falta colar a chave nas variáveis secretas do Vercel.",
    },
    { nome: "Telas do painel", ok: false, texto: "Em desenho no Pen.Dev." },
  ];
  return (
    <main style={{ maxWidth: 720, margin: "0 auto", padding: "64px 24px" }}>
      <h1 style={{ fontSize: 28, marginBottom: 8 }}>Makerlab Agents Ops</h1>
      <p style={{ color: "#9aa0a6", marginTop: 0 }}>
        Fundação no ar. O painel completo entra quando o desenho for aprovado.
      </p>
      <ul style={{ listStyle: "none", padding: 0, marginTop: 32 }}>
        {itens.map((i) => (
          <li
            key={i.nome}
            style={{ padding: "16px 0", borderBottom: "1px solid #2a2d33", display: "flex", gap: 12 }}
          >
            <span aria-hidden style={{ color: i.ok ? "#34a853" : "#fbbc04" }}>{i.ok ? "●" : "○"}</span>
            <span>
              <strong>{i.nome}</strong>
              <br />
              <span style={{ color: "#9aa0a6" }}>{i.texto}</span>
            </span>
          </li>
        ))}
      </ul>
    </main>
  );
}
