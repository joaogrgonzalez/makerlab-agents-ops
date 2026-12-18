# Makerlab Agents Ops

Painel de controle e conversa com os agentes da operação da Makerlab: cada produto é um workspace, cada agente roda pela API do Claude e tudo que gasta dinheiro ou fala em nome da marca passa pela aprovação de João.

## O que já está aqui

- **App Next.js** publicado no Vercel (projeto `makerlab-agents-ops`), por enquanto com uma página de situação: banco, API do Claude e telas.
- **Modelo de dados** em `db/schema.sql`: 19 tabelas, todas com `workspace_id`.
- **Skills dos 9 agentes** em `skills/`: orquestrador, estrategista de oferta, criativos de anúncio, gestor de tráfego, conteúdo orgânico, vendedor do inbox, atendimento, analista de dados e espião de mercado.

## Próximos passos

1. Instalar o Neon grátis no projeto do Vercel (Storage > Create Database > Neon > Free). Isso cria a variável `DATABASE_URL` sozinho.
2. Criar as tabelas: `npm run db:migrate`.
3. Colar a chave da API do Claude em Settings > Environment Variables (`ANTHROPIC_API_KEY`).
4. Transformar o desenho aprovado do Pen.Dev nas telas do painel, com login de 2 fatores.

## Regras fixas

- Teto de verba de anúncios em `TETO_VERBA_DIA_BRL` (R$ 50 por dia). Acima disso, o código recusa.
- Chaves de Stripe, Meta, ManyChat e Claude só nas variáveis do Vercel, nunca no código.
- O quiz não pede nome nem dado de criança. Lead sem compra é apagado depois de 12 meses.
- ROAS de 3x ou mais por 3 dias é sinal de tração; 12x é a meta.
