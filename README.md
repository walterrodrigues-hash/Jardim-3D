# Jardim 3D

Sistema web (pt-BR) para impressão 3D: pedidos, clientes, estoque de filamento (custo médio ponderado), precificação, financeiro e relatórios. Página única, dados no Supabase.

## 1. Banco (uma vez)
No Supabase, abra **SQL Editor**, cole [supabase.sql](supabase.sql) e execute.
Depois, em **Authentication > Users > Add user**, crie seu usuário (e-mail e senha) e, em **Authentication > Sign In / Providers**, desative "Allow new users to sign up".

## 2. Variáveis de ambiente
| Variável | Valor |
|---|---|
| `SUPABASE_URL` | URL do projeto (`https://xxxx.supabase.co`) |
| `SUPABASE_PUBLISHABLE_KEY` | chave publicável (`sb_publishable_...`) |

Local: copie `.env.example` para `.env`, preencha e rode `node build.js`; abra `dist/index.html`.
Vercel: Settings > Environment Variables, cadastre as duas variáveis. O `vercel.json` já define build e pasta de saída.

## Segurança
A chave publicável aparece no navegador por design; quem protege os dados é o RLS (política só para usuários autenticados) + login. Nunca use a chave `secret`/`service_role` aqui.

## Segurança

- **SQL injection:** o app não monta SQL. Fala com a API REST do Supabase (PostgREST): filtros usam `encodeURIComponent` e os dados vão como JSON, que o banco trata como parâmetro. Nada digitado vira comando SQL.
- **Força bruta no login:** o app espera 5 s, 10 s, 20 s... (até 5 min) após 3 erros seguidos. É só uma camada extra, pois quem quiser burla pelo navegador. A proteção real fica no Supabase (veja abaixo).
- **Acesso aos dados:** rode `supabase-seguranca.sql` (troque `SEU-UUID-AQUI` pelo seu User UID). Só o seu usuário passa a ler e gravar; visitantes sem login não têm acesso.
- **No painel do Supabase (Authentication):**
  - Sign In / Providers → desligue **Allow new users to sign up** (ninguém cria conta sozinho).
  - Rate Limits → mantenha os limites de login baixos.
  - Attack Protection → ative **CAPTCHA** (Turnstile ou hCaptcha) e, se o plano permitir, a proteção contra senhas vazadas.
  - Password → mínimo de 12 caracteres. Use uma senha forte e única.
  - MFA → ative TOTP (app autenticador) na sua conta, se disponível.
- **Chaves:** só a chave publicável vai no navegador. O `build.js` recusa chave `secret`/`service_role`.
- **Cabeçalhos:** `vercel.json` envia `X-Frame-Options`, `nosniff`, HSTS e bloqueio de incorporação em outros sites.
