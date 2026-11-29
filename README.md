# Armas & Rosas Hotel — Sistema de Gerenciamento

Sistema web de gerenciamento hoteleiro desenvolvido como projeto acadêmico, utilizando PHP, PostgreSQL, HTML e CSS. O sistema permite visualizar informações do hotel, quartos, hóspedes e reservas, além de cadastrar novas reservas com validações.

## Funcionalidades

- Dashboard com total de hotéis, quartos, hóspedes e reservas.
- Consulta dos quartos cadastrados, incluindo tipo, andar, capacidade, status e valor da diária.
- Consulta dos hóspedes cadastrados.
- Listagem das reservas realizadas.
- Cadastro de novas reservas.
- Validação das datas de check-in e check-out.
- Validação da quantidade de hóspedes de acordo com a capacidade do quarto.
- Verificação de disponibilidade do quarto no período solicitado.
- Cálculo automático do valor total da hospedagem.
- Registro da reserva e do histórico de status no banco de dados.
- Interface responsiva para diferentes tamanhos de tela.

## Tecnologias utilizadas

- PHP
- PostgreSQL
- PDO (PHP Data Objects)
- HTML5
- CSS3
- XAMPP (Apache)
- pgAdmin (opcional, para gerenciamento do banco de dados)

## Requisitos

Para executar o projeto localmente, é necessário ter:

- XAMPP com Apache.
- PHP com suporte ao PDO e à extensão PDO_PGSQL.
- PostgreSQL instalado e em execução.
- Navegador web.
- O banco de dados `sistema_hoteis` criado e populado com o script SQL do projeto.

## Estrutura do projeto

```text
armaserosashotel/
├── index.php
├── config.php
├── styles.css
├── database.sql
└── README.md
```

## Instalação e configuração

### 1. Clonar o repositório

```bash
git clone https://github.com/SamuelGoisz/armaserosashotel.git
```

### 2. Colocar o projeto no XAMPP

Copie a pasta do projeto para o diretório `htdocs` do XAMPP.

Exemplo no Windows:

```text
C:\xampp\htdocs\armaserosashotel
```

### 3. Iniciar o Apache

Abra o painel do XAMPP e inicie o módulo **Apache**.

O PostgreSQL deve estar instalado e funcionando separadamente, pois não faz parte dos serviços padrão do XAMPP.

### 4. Criar o banco de dados

No PostgreSQL, crie um banco de dados com o nome:

```sql
CREATE DATABASE sistema_hoteis;
```

### 5. Importar o script SQL

Execute o arquivo `database.sql` no banco de dados `sistema_hoteis`.

A importação pode ser realizada pelo pgAdmin, utilizando o Query Tool, ou por outro cliente PostgreSQL compatível.

O script contém a estrutura das tabelas, relacionamentos e dados fictícios para utilização e testes do sistema.

### 6. Configurar a conexão

O arquivo `config.php` é responsável pela conexão entre o PHP e o PostgreSQL utilizando PDO.

As configurações de conexão incluem:

- Host: `localhost`
- Porta: `5432`
- Banco de dados: `sistema_hoteis`
- Usuário: usuário configurado no PostgreSQL
- Senha: senha local do usuário do PostgreSQL

Caso necessário, ajuste as credenciais no arquivo `config.php` conforme a configuração do PostgreSQL instalado na máquina.

> Não utilize credenciais reais de produção em arquivos publicados em repositórios públicos.

## Executando o projeto

Após configurar o Apache e o banco de dados, abra o navegador e acesse:

```text
http://localhost/armaserosashotel/
```

## Como testar o sistema

### 1. Dashboard

Verifique se os totais de hotéis, quartos, hóspedes e reservas são exibidos corretamente.

### 2. Consultar quartos

Acesse a seção **Quartos** e confira os dados dos quartos cadastrados, incluindo capacidade e valor da diária.

### 3. Consultar hóspedes

Acesse a seção **Hóspedes** para visualizar os hóspedes disponíveis para realizar reservas.

### 4. Realizar uma reserva

Na seção **Nova Reserva**:

1. Selecione um hóspede.
2. Selecione um quarto.
3. Informe a data de check-in.
4. Informe a data de check-out.
5. Informe a quantidade de hóspedes.
6. Clique em **Cadastrar Reserva**.

### 5. Verificar validações

Teste situações como:

- Check-out anterior ou igual ao check-in.
- Quantidade de hóspedes inferior a 1.
- Quantidade de hóspedes superior à capacidade do quarto.
- Tentativa de reservar um quarto já ocupado no período selecionado.

O sistema deve apresentar mensagens de erro quando os dados forem inválidos ou quando o quarto estiver indisponível.

### 6. Confirmar o cadastro

Após realizar uma reserva válida, verifique se ela aparece na seção **Reservas**, com o hóspede, datas, status e valor total.

## Observações

- Os dados fornecidos no script SQL são fictícios e destinados a testes e demonstrações acadêmicas.
- O sistema utiliza PostgreSQL como banco de dados.
- O Apache é responsável por executar e disponibilizar o sistema PHP localmente.
- O arquivo `styles.css` deve permanecer na raiz do projeto, pois é carregado pelo `index.php`.
- O sistema registra as reservas com status inicial `pendente`.

## Autor

Desenvolvido por Samuel Gois.

Projeto acadêmico — Sistema de Gerenciamento Hoteleiro.
