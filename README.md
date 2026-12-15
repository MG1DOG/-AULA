# Nomes do IBGE

Aplicativo Flutter simples para pesquisar nomes na API pública do IBGE. A tela mostra nome, sexo, localidade e frequência e permite salvar cada resultado no Supabase.

## Executar

```powershell
flutter pub get
flutter run
```

Para pesquisar na API, informe o nome e toque em **Buscar**. Toque no ícone ao lado de um resultado para salvá-lo. Sem configurar o Supabase, a pesquisa funciona, mas salvar fica desabilitado.

## Configurar o Supabase

1. Crie um projeto Supabase e habilite **Anonymous Sign-Ins** na autenticação.
2. No SQL Editor do Supabase, crie a tabela e a política:

```sql
create table public.nomes_favoritos (
  user_id uuid not null references auth.users(id) on delete cascade,
  nome text not null,
  sexo text not null default 'N',
  localidade text not null default 'BR',
  decadas jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  primary key (user_id, nome, sexo, localidade)
);

alter table public.nomes_favoritos enable row level security;

create policy "Cada pessoa acessa seus próprios nomes"
on public.nomes_favoritos
for all
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);
```

3. Execute com a URL do projeto e a chave pública `anon`:

```powershell
flutter run --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA
```

Não coloque a chave `service_role` no aplicativo. A aplicação inicia uma sessão anônima e o Row Level Security mantém os favoritos separados por usuário.

## Verificar

```powershell
flutter test
flutter analyze
```
