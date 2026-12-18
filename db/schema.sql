-- Makerlab Agents Ops: modelo de dados (Postgres / Neon)
-- Toda tabela leva workspace_id: cada produto tem seus números, e o portfólio soma todos.
-- Valores em dinheiro ficam em centavos de real (inteiros) para não perder precisão.
-- Rodar com: npm run db:migrate (usa DATABASE_URL). Pode rodar de novo sem estragar nada.

create table if not exists workspaces (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  modelo text not null check (modelo in ('infoproduto', 'saas', 'servico_agente')),
  persona text,
  ticket_centavos integer,
  teto_verba_dia_centavos integer not null default 5000,
  teto_ia_mes_centavos integer,
  status text not null default 'rascunho' check (status in ('rascunho', 'validando', 'tracao', 'pausado', 'encerrado')),
  criado_em timestamptz not null default now()
);

create table if not exists agentes (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  nome text not null,
  papel text not null,
  agenda text,                       -- expressão cron, ex.: '30 7 * * *'
  ligado boolean not null default false,
  ferramentas text[] not null default '{}',
  criado_em timestamptz not null default now()
);

create table if not exists skills_versoes (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  agente_id uuid not null references agentes(id) on delete cascade,
  versao integer not null,
  conteudo text not null,
  em_vigor boolean not null default false,
  mudado_por text not null,
  criado_em timestamptz not null default now(),
  unique (agente_id, versao)
);

create table if not exists ofertas (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  produto text not null,
  preco_centavos integer not null,
  promessa text,
  garantia text,
  versao_pagina text,
  status text not null default 'rascunho',
  criado_em timestamptz not null default now()
);

create table if not exists leads (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  email text,
  respostas jsonb not null default '{}',   -- só faixa de idade, nunca nome ou dado de criança
  origem_anuncio text,
  aceite_lgpd boolean not null default false,
  aceite_em timestamptz,
  criado_em timestamptz not null default now()
);

create table if not exists pedidos (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  stripe_id text unique not null,
  lead_id uuid references leads(id) on delete set null,
  valor_bruto_centavos integer not null,
  taxa_centavos integer not null default 0,
  valor_liquido_centavos integer not null,
  metodo text check (metodo in ('cartao', 'pix')),
  anuncio_origem text,
  criado_em timestamptz not null default now()
);

create table if not exists reembolsos (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  pedido_id uuid not null references pedidos(id) on delete cascade,
  data date not null,
  motivo text,
  valor_centavos integer not null
);

create table if not exists anuncios_diario (
  workspace_id uuid not null references workspaces(id) on delete cascade,
  data date not null,
  anuncio_id text not null,
  gasto_centavos integer not null default 0,
  impressoes integer not null default 0,
  cliques integer not null default 0,
  vendas integer not null default 0,
  primary key (workspace_id, data, anuncio_id)
);

create table if not exists criativos (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  angulo text,
  hipotese text,
  formato text,
  status text not null default 'ideia',
  anuncio_id text,
  criado_em timestamptz not null default now()
);

create table if not exists conteudos (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  roteiro text,
  legenda text,
  status text not null default 'rascunho',
  publicar_em timestamptz,
  criado_em timestamptz not null default now()
);

create table if not exists posts_instagram (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  post_id text not null,
  data date not null,
  alcance integer not null default 0,
  salvamentos integer not null default 0,
  comentarios integer not null default 0,
  dms_geradas integer not null default 0,
  unique (workspace_id, post_id, data)
);

create table if not exists conversas_dm (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  origem text,
  etapa text not null default 'iniciada'
    check (etapa in ('iniciada', 'qualificada', 'link', 'venda', 'passou_para_joao')),
  objecao text,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create table if not exists inteligencia_mercado (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  concorrente text,
  tipo text,
  descricao text,
  link text,
  coletado_em timestamptz not null default now()
);

create table if not exists testes_ab (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  hipotese text not null,
  versoes jsonb not null default '[]',
  criterio text,
  vencedor text,
  status text not null default 'aberto',
  criado_em timestamptz not null default now()
);

create table if not exists agentes_execucoes (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  agente_id uuid not null references agentes(id) on delete cascade,
  inicio timestamptz not null default now(),
  fim timestamptz,
  status text not null default 'rodando' check (status in ('rodando', 'ok', 'falhou', 'bloqueado_teto')),
  resumo text,
  custo_ia_centavos integer not null default 0
);

create table if not exists aprovacoes (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  agente_id uuid references agentes(id) on delete set null,
  tipo text not null,
  descricao text not null,
  custo_centavos integer not null default 0,
  status text not null default 'pendente' check (status in ('pendente', 'aprovada', 'recusada', 'expirada')),
  criado_em timestamptz not null default now(),
  decidido_em timestamptz
);

create table if not exists metricas_diarias (
  workspace_id uuid not null references workspaces(id) on delete cascade,
  data date not null,
  gasto_centavos integer not null default 0,
  receita_bruta_centavos integer not null default 0,
  receita_liquida_centavos integer not null default 0,
  lucro_estimado_centavos integer not null default 0,
  roas numeric(6, 2),
  custo_por_venda_centavos integer,
  conversoes jsonb not null default '{}',   -- anúncio > quiz > página > compra
  primary key (workspace_id, data)
);

create table if not exists conversas (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  agente_id uuid references agentes(id) on delete cascade,   -- vazio = sala de estratégia
  titulo text,
  criado_em timestamptz not null default now()
);

create table if not exists mensagens (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces(id) on delete cascade,
  conversa_id uuid not null references conversas(id) on delete cascade,
  autor text not null check (autor in ('joao', 'agente')),
  conteudo text not null,
  aprovacao_id uuid references aprovacoes(id) on delete set null,
  criado_em timestamptz not null default now()
);

create index if not exists idx_leads_ws_data on leads (workspace_id, criado_em);
create index if not exists idx_pedidos_ws_data on pedidos (workspace_id, criado_em);
create index if not exists idx_execucoes_agente on agentes_execucoes (agente_id, inicio desc);
create index if not exists idx_aprovacoes_pendentes on aprovacoes (workspace_id) where status = 'pendente';
create index if not exists idx_mensagens_conversa on mensagens (conversa_id, criado_em);
