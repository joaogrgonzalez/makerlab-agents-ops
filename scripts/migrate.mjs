// Cria as tabelas do db/schema.sql no banco apontado por DATABASE_URL.
// Pode rodar mais de uma vez: só cria o que ainda não existe.
import { readFile } from "node:fs/promises";
import { Pool } from "@neondatabase/serverless";

const url = process.env.DATABASE_URL;
if (!url) {
  console.error("Falta DATABASE_URL. Instale o Neon pela aba Storage do Vercel.");
  process.exit(1);
}

const sql = await readFile(new URL("../db/schema.sql", import.meta.url), "utf8");
const pool = new Pool({ connectionString: url });
try {
  await pool.query(sql);
  const { rows } = await pool.query(
    "select count(*)::int as n from information_schema.tables where table_schema = 'public'"
  );
  console.log(`Pronto: ${rows[0].n} tabelas no banco.`);
} finally {
  await pool.end();
}
