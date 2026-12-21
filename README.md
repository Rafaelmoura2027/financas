# Finanças: app de controle financeiro pessoal

App Android (APK) e versão web para computador, em tema preto. Tem dashboard, lançamentos fixos e parcelados, cartões com fatura, alertas de vencimento com notificação no celular, e login próprio para cada pessoa.

- **Celular:** o APK fica em *Releases*, no link `https://github.com/SEU-USUARIO/financas/releases/latest/download/Financas.apk`
- **Computador:** a versão web fica em `https://SEU-USUARIO.github.io/financas/`
- **Dados:** ficam no Supabase (plano grátis). Cada pessoa só vê os próprios dados, garantido pelas regras do banco.

A cada alteração enviada para este repositório, o GitHub gera sozinho um APK novo e atualiza o site, em cerca de 5 a 8 minutos. Para atualizar o celular, basta baixar e instalar o APK novo por cima do antigo. Os dados não se perdem.

---

## Configuração (uma vez só)

### 1. Supabase (banco de dados e login)

1. Crie uma conta grátis em https://supabase.com e clique em **New project**. Dê um nome (ex.: `financas`), crie uma senha do banco e escolha a região **South America (São Paulo)**.
2. No menu do projeto, abra **SQL Editor** e clique em **New query**. Cole todo o conteúdo do arquivo `supabase/schema.sql` e clique em **Run**.
3. Abra **Authentication > URL Configuration**. Em **Site URL**, coloque `https://SEU-USUARIO.github.io/financas/`. Isso faz os links de confirmação de e-mail e de recuperação de senha abrirem o app.
4. (Opcional, deixa o cadastro mais rápido) Em **Authentication > Sign In / Providers > Email**, desligue **Confirm email**. Assim a pessoa já entra logo depois de criar a conta.
5. Abra **Project Settings > API** (ou **Data API**) e copie:
   - **Project URL**
   - a chave **anon public** (ou *publishable key*)

   ⚠️ Nunca use a chave **service_role / secret**. Ela dá acesso a tudo.

### 2. GitHub (gera o APK e hospeda o site)

1. No repositório, abra **Settings > Secrets and variables > Actions > New repository secret** e crie dois segredos:
   - `SUPABASE_URL` com a Project URL
   - `SUPABASE_ANON_KEY` com a chave anon public
2. Abra **Settings > Pages** e, em **Source**, escolha **GitHub Actions**.
3. Abra a aba **Actions**, clique em **Gerar APK e site** e depois em **Run workflow**.

Quando terminar (bolinha verde), o APK aparece em **Releases** e o site fica no ar.

### 3. Instalar no celular

1. No celular Android, abra o link do APK (acima) e baixe o arquivo.
2. Toque no arquivo baixado. Se o Android pedir, permita **instalar apps desta fonte**.
3. Abra o app, toque em **Criar conta**, e permita as notificações quando ele pedir.

A outra pessoa faz o mesmo, com o próprio e-mail.

---

## Como evoluir o app

Todo o app está em `www/index.html`: visual (CSS), telas e lógica. Depois de alterar e enviar para o GitHub, um APK novo é gerado sozinho.

| Arquivo | O que é |
|---|---|
| `www/index.html` | O app inteiro |
| `www/config.js` | Endereço do Supabase (preenchido pelo GitHub) |
| `www/vendor/` | Bibliotecas (Supabase e Capacitor) |
| `supabase/schema.sql` | Estrutura do banco e regras de segurança |
| `capacitor.config.json` | Nome do app, ID e cores do Android |
| `assets/` | Ícone e tela de abertura |
| `.github/workflows/build.yml` | Receita que gera o APK e o site |
| `keystore/debug.keystore` | Chave que assina o APK. Mantenha sempre a mesma, senão o Android pede para desinstalar antes de atualizar |

Para testar no computador sem gerar APK, rode `npm run serve` e abra o endereço que aparecer.

### Modelo de dados

A tabela `items` guarda tudo, com uma linha por item: `kind` = `tx` (lançamento), `acc` (conta), `card` (cartão) ou `cat` (categoria), e os campos no JSON `data`.

- Lançamento: `type` (`d` despesa, `r` receita, `f` pagamento de fatura), `desc`, `amount`, `date` (AAAA-MM-DD), `paid`, `catId`, `accId` ou `cardId`, `group` e `parc` (fixas e parceladas), `note`
- Conta: `name`, `type`, `initial`, `color`
- Cartão: `name`, `limit`, `closeDay`, `dueDay`, `color`
- Categoria: `name`, `type`, `color`

Sem internet, o app continua funcionando com os dados salvos no aparelho e envia as alterações quando a conexão volta.
