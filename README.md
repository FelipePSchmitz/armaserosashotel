# Armas & Rosas Hotel — Sistema de Gerenciamento

[![CI Quality & Tests](https://github.com/SamuelGoisz/armaserosashotel/actions/workflows/ci-quality.yml/badge.svg)](https://github.com/SamuelGoisz/armaserosashotel/actions/workflows/ci-quality.yml)
[![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=SamuelGoisz_armaserosashotel&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=SamuelGoisz_armaserosashotel)
[![Coverage](https://sonarcloud.io/api/project_badges/measure?project=SamuelGoisz_armaserosashotel&metric=coverage)](https://sonarcloud.io/summary/new_code?id=SamuelGoisz_armaserosashotel)

Sistema web de gerenciamento hoteleiro desenvolvido em **PHP 8.2+**, **PostgreSQL**, **HTML5** e **CSS3**, estruturado em camadas PSR-4 com suíte automatizada de testes **PHPUnit** (unitários e de integração), pipeline de **Integração Contínua (GitHub Actions)** e inspeção contínua de qualidade e segurança via **SonarCloud**.

---

## Guia Rápido para Avaliação (Resumo em 4 passos)

Se você já possui **PHP 8.2+** (com `pdo_pgsql`), **Composer** e **PostgreSQL** instalados:

```powershell
# 1. Instalar dependências (PHPUnit + Autoload PSR-4)
composer install

# 2. Rodar imediatamente os testes unitários (NÃO precisa de banco ligado)
composer test:unit -- --testdox

# 3. Configurar credenciais locais do PostgreSQL (copiar .env.example -> .env e editar DB_PASS)
copy .env.example .env

# 4. Subir a aplicação (após importar database.sql no banco sistema_hoteis)
php -S localhost:8000
```

> **Dica:** A aplicação web (`index.php` / `config.php`) possui *fallback* automático de autoload PSR-4, funcionando no **XAMPP** mesmo antes de rodar `composer install`. O Composer é necessário apenas para executar a suíte do **PHPUnit**.

---

## Funcionalidades e Requisitos Atendidos

- **RF01 — Validação cronológica estrita (`CalculadoraReserva`)**: validação de datas no formato `Y-m-d` e ordem `check-out > check-in` com `DateTimeImmutable`.
- **RF02 — Cálculo preciso de diárias e valor total (`CalculadoraReserva`)**: apuração exata do número de diárias e arredondamento monetário (`round(..., 2)`).
- **RF03 — Limite máximo de capacidade (`ReservaValidator`)**: validação de quantidade inteira positiva de hóspedes (`>= 1`) frente à capacidade do tipo de quarto.
- **RF04 — Bloqueio por status operacional (`ReservaValidator`)**: bloqueio explícito de quartos com status diferente de `'disponivel'` (como `'manutencao'` — Quarto 105 / ID 8 — e `'inativo'`).
- **RF05 — Prevenção de overbooking (`QuartoRepository`)**: verificação de conflitos em reservas `'pendente'` ou `'confirmada'`, permitindo check-in no mesmo dia de um check-out anterior e ignorando `'cancelada'` ou `'concluida'`.
- **RF06 — Persistência transacional atômica (`ReservaRepository` / `ReservaService`)**: gravação com `BEGIN` / `COMMIT` / `ROLLBACK` em `reserva`, `reserva_quarto` e `historico_reserva`, sem registros órfãos em caso de falha.
- **RF07 — Painel administrativo e segurança de saída (`PainelRepository` / `Formatador`)**: contadores agregados do Dashboard, listagens operacionais, moeda BRL (`1.234,56`), classes CSS `status-*` e sanitização anti-XSS (`htmlspecialchars` UTF-8).

## Tecnologias utilizadas

- **PHP 8.2+** (`declare(strict_types=1);`, PSR-4 Autoload)
- **PostgreSQL 18** (compatível com PostgreSQL 14+) + **PDO (`ext-pdo_pgsql`)**
- **HTML5 & CSS3** (layout responsivo sem frameworks externos)
- **Composer** & **PHPUnit 10/11** (`#[DataProvider]`, Mocks/Stubs e PCOV)
- **GitHub Actions** (CI automatizado com container `postgres:18`)
- **SonarCloud** (análise estática de qualidade, segurança e cobertura)
- **XAMPP (Apache)** / **pgAdmin** para execução local

## Estrutura do projeto

```text
armaserosashotel/
├── .github/
│   └── workflows/
│       └── ci-quality.yml                # Pipeline CI/CD (PHP 8.2, PostgreSQL 18, PHPUnit, SonarCloud)
├── src/
│   ├── Database/
│   │   └── Conexao.php                   # Conexão PDO segura via variáveis de ambiente / .env
│   ├── Domain/
│   │   └── CalculadoraReserva.php        # RF01 e RF02: datas, diárias e cálculo do valor total
│   ├── Repository/
│   │   ├── PainelRepository.php          # RF07: totais agregados do Dashboard e listagens
│   │   ├── QuartoRepository.php          # RF05: busca de quarto e detecção de overbooking
│   │   └── ReservaRepository.php         # RF06: transação atômica nas 3 tabelas de reserva
│   ├── Service/
│   │   └── ReservaService.php            # Orquestração das regras de negócio de criação de reserva
│   ├── Support/
│   │   └── Formatador.php                # RF07: formatação BRL, classes CSS de status e anti-XSS
│   └── Validator/
│       └── ReservaValidator.php          # RF03 e RF04: validação de entradas, capacidade e status
├── tests/
│   ├── Integration/
│   │   └── PersistenciaReservaTest.php   # Testes integrados com PostgreSQL real (COMMIT/ROLLBACK)
│   └── Unit/
│       ├── CalculadoraReservaTest.php    # Testes unitários de datas, diárias e precisão decimal
│       ├── CapacidadeQuartoTest.php      # Testes unitários de capacidade e bloqueio de manutenção
│       ├── ConsultaPainelTest.php        # Testes unitários do painel, formatação BRL, CSS e XSS
│       └── DisponibilidadeQuartoTest.php # Testes unitários de conflito de período (overbooking)
├── .env.example                          # Modelo de configuração de variáveis de ambiente
├── .gitignore                            # Arquivos ignorados pelo Git
├── composer.json                         # Dependências, autoload PSR-4 e scripts de teste
├── composer.lock                         # Versões exatas travadas das dependências
├── config.php                            # Inicialização segura da conexão PDO para a aplicação
├── database.sql                          # Estrutura completa e carga inicial do PostgreSQL
├── index.php                             # Controlador frontal enxuto e interface HTML5
├── phpunit.xml                           # Configuração das suítes Unit, Integration e Clover XML
├── sonar-project.properties              # Configuração do SonarCloud Quality Gate
└── styles.css                            # Folha de estilos da aplicação
```

---

## Instalação e Configuração Passo a Passo

### Pré-requisitos

- **PHP 8.2+** com as extensões `pdo`, `pdo_pgsql`, `mbstring` e `iconv` habilitadas no `php.ini`.
  - *No XAMPP (`C:\xampp\php\php.ini`) ou PHP standalone (`php --ini`), certifique-se de remover o `;` na frente de `extension=pdo_pgsql` e `extension=pgsql`.*
- **PostgreSQL** em execução (com **pgAdmin** ou `psql`).
- **XAMPP (Apache)** ou servidor embutido do PHP (`php -S`).
- **Composer** instalado (para executar os testes do PHPUnit).

### 1. Clonar o repositório e instalar dependências

```bash
git clone https://github.com/SamuelGoisz/armaserosashotel.git
cd armaserosashotel
composer install
```

### 2. Criar o banco de dados e importar o `database.sql`

No PostgreSQL, crie um banco chamado `sistema_hoteis`:

```sql
CREATE DATABASE sistema_hoteis;
```

Em seguida, importe o arquivo `database.sql` usando **uma** das opções abaixo:

- **Pelo pgAdmin 4 (Query Tool):**
  1. Clique com o botão direito no banco `sistema_hoteis` → **Query Tool**.
  2. Abra o arquivo `database.sql` e clique diretamente em **Execute / Run (F5)**.

- **Pelo terminal (`psql` — Windows, Linux ou macOS):**
  ```bash
  psql -h localhost -p 5432 -U postgres -d sistema_hoteis -f database.sql -v ON_ERROR_STOP=1
  ```

### 3. Configurar o arquivo `.env` (Conexão Segura)

Por segurança, o sistema **não possui senhas fixas no código-fonte**. Na raiz do projeto, crie o arquivo `.env` a partir do modelo `.env.example`:

- **Windows (CMD / PowerShell):**
  ```powershell
  copy .env.example .env
  ```
- **Linux / macOS / Git Bash:**
  ```bash
  cp .env.example .env
  ```

Abra o arquivo `.env` e preencha `DB_PASS` com a senha local do seu PostgreSQL:

```ini
DB_HOST=localhost
DB_PORT=5432
DB_NAME=sistema_hoteis
DB_USER=postgres
DB_PASS=sua_senha_local
```

---

## Executando o Sistema no Navegador

Escolha a opção mais prática no seu ambiente:

### Opção A — Servidor embutido do PHP (direto da pasta do projeto)

```bash
php -S localhost:8000
```

Acesse no navegador: `http://localhost:8000`

### Opção B — XAMPP (Apache)

1. Copie ou clone a pasta do projeto em `C:\xampp\htdocs\armaserosashotel` (certificando-se de que o arquivo `.env` esteja dentro dela).
2. Inicie o módulo **Apache** no painel do XAMPP.
3. Acesse no navegador: `http://localhost/armaserosashotel/`

### Roteiro de Teste Manual na Interface Web

1. **Dashboard**: confira os 4 cards com totais de hotéis (`3`), quartos (`24`), hóspedes (`15`) e reservas (`22`).
2. **Reserva válida**: em **Nova Reserva**, selecione *Ana Silva*, *Quarto 101 - Standard (Até 2 hóspedes)*, informe datas futuras válidas e `2` hóspedes → a reserva é gravada com status `pendente` e redireciona para `#reservas`.
3. **Bloqueio de quarto em manutenção (RF04)**: selecione *Quarto 105 - Standard (Até 2 hóspedes) — [Em manutenção]* → o sistema bloqueia o cadastro exibindo mensagem de erro.
4. **Capacidade excedida (RF03)**: selecione um quarto *Standard (Até 2 hóspedes)* e informe `3` hóspedes → o sistema bloqueia informando o limite máximo.
5. **Datas inválidas (RF01)** e **Overbooking (RF05)**: tente check-out igual/anterior ao check-in ou tente reservar o mesmo quarto no mesmo período recém-cadastrado → o sistema bloqueia a operação.

---

## Executando os Testes Automatizados (PHPUnit)

Todos os comandos abaixo funcionam tanto no **Windows (PowerShell / CMD)** quanto no **Linux / macOS**:

### 1. Suíte de Testes Unitários (não requer PostgreSQL ligado)

Valida `CalculadoraReserva`, `ReservaValidator`, `QuartoRepository`, `PainelRepository`, `Formatador`, `Conexao` e `ReservaService` com *Data Providers* e *Mocks/Stubs*:

```bash
composer test:unit
# Com checklist detalhado de cada caso de teste:
php vendor/bin/phpunit --testsuite Unit --no-coverage --testdox
```

### 2. Suíte de Testes de Integração (requer PostgreSQL configurado no `.env`)

Valida `COMMIT` atômico nas 3 tabelas (`reserva`, `reserva_quarto`, `historico_reserva`), `ROLLBACK` sem registros órfãos em violações de constraints, prevenção de overbooking e bloqueio do Quarto ID 8 (`manutencao`), limpando os registros criados ao final:

```bash
composer test:integration
# Com checklist detalhado:
php vendor/bin/phpunit --testsuite Integration --no-coverage --testdox
```

*(Caso o PostgreSQL não esteja ativo localmente, a suíte de integração sinaliza `Skipped` de forma controlada; no CI ela é executada obrigatoriamente).*

### 3. Executar Todas as Suítes

```bash
composer test -- --testdox
```

### 4. Relatório de Cobertura de Código (`coverage.xml`)

Requer extensão `pcov` ou `xdebug` (`XDEBUG_MODE=coverage`) ativa no PHP:

```bash
composer test:coverage
# Ou diretamente:
php vendor/bin/phpunit --coverage-clover coverage.xml --coverage-text
```

---

## Integração Contínua (GitHub Actions) e SonarCloud

O workflow [`.github/workflows/ci-quality.yml`](.github/workflows/ci-quality.yml) roda automaticamente em todo `push` e `pull_request` na branch `main` (sem necessidade de infraestrutura local):

1. Validação sintática (`php -l`) em todos os arquivos do projeto.
2. Subida automática de container `postgres:18` com *healthcheck* e carga limpa do `database.sql` no banco `sistema_hoteis_test`.
3. Execução das suítes `Unit` e `Integration` no PHP 8.2 com `pcov`.
4. Trava automática de qualidade verificando cobertura de linhas `>= 75%` em `src/`.
5. Envio das métricas e do `coverage.xml` para o **SonarCloud** (utilizando `GITHUB_TOKEN` e `SONAR_TOKEN`).

## Autores

- **Felipe Pauli Schmitz**
- **Matheus Lersch Scarpini da Silva**
- **Samuel Gois**

Projeto acadêmico — Sistema de Gerenciamento Hoteleiro.

