# 🏥 Hospital Security Monitoring Lab

Laboratório prático de cibersegurança que simula um ambiente hospitalar para estudar autenticação, auditoria de acessos e SQL Injection.

O projeto compara duas versões de um login: uma **vulnerável**, onde o ataque funciona, e uma **segura**, que o bloqueia com queries parametrizadas e hash bcrypt. Também inclui um modelo de banco com tabelas de autenticação e auditoria desde o desenho inicial.

---

## 🎯 Objetivos

* Modelar um banco hospitalar com autenticação e auditoria desde o início
* Demonstrar SQL Injection em um login vulnerável
* Demonstrar a mitigação com queries parametrizadas e bcrypt
* Registrar tentativas de login (sucesso e falha) numa tabela de auditoria
* Praticar consultas de auditoria usadas em rotinas de SOC

---

## 🔐 O que está implementado

### Autenticação segura (`app_secure.py`)

* Queries parametrizadas (o dado do usuário nunca entra na string SQL)
* Senhas verificadas com bcrypt
* Mesma resposta (401) para usuário inexistente e senha errada

### Auditoria de login

A tabela `log_acesso` registra a operação, a tabela acessada, data e hora, IP de origem e o usuário, quando a autenticação funciona. Em falhas, o `id_usuario` fica nulo e a operação é `TENTATIVA_FALHA`.

### Modelagem

Autenticação (`usuario_sistema`) e auditoria (`log_acesso`) fazem parte do modelo desde o início. Os dados clínicos ficam em tabelas separadas (`prontuario`, `prescricao`, `exame`, `internacao`). Diagramas em `docs/diagrama.png` e `der.md`.

### Consultas de auditoria

O `queries.sql` traz consultas de exemplo, incluindo a detecção de acessos fora do horário comercial (antes das 8h ou depois das 18h).

---

## ⚔️ Laboratório SQL Injection

O projeto contém duas versões do login, cada uma em uma porta.

### Aplicação vulnerável (`app_vuln.py`, porta 5000)

* Monta a query concatenando texto (SQL Injection)
* Compara a senha digitada diretamente com a coluna `senha_hash`
* Roda com `debug=True`

Payload usado no ataque 1:

```sql
' OR '1'='1'--
```

### Aplicação segura (`app_secure.py`, porta 5001)

* Queries parametrizadas
* Verificação com bcrypt
* Registro de auditoria a cada tentativa de login

---

## 🧪 Resultados observados (`attacks.py`)

| Cenário                                    | Vulnerável                                  | Seguro                |
| ------------------------------------------ | ------------------------------------------- | --------------------- |
| Bypass de login (`' OR '1'='1'--`)         | ✅ Entrou (200)                              | ❌ Bloqueado (401)     |
| Login como usuário específico (`admin'--`) | ❌ 401: o usuário `admin` não existe no banco de teste | ❌ Bloqueado (401)     |
| Login legítimo (`ricardo.lima`)            | Só funciona se a senha estiver em texto puro na coluna | ✅ Sucesso (200)       |

> Foram testados apenas estes dois payloads. O resultado mostra que a versão segura os bloqueou, e não que ela é imune a SQL Injection.

---

## ⚠️ Limitações conhecidas

Este é um laboratório de estudo, não um sistema para uso real:

* Os dois apps conectam ao banco como `postgres` (superusuário). Ainda não há usuário de banco com permissões mínimas
* As únicas rotas são `/login`, então os dados clínicos não são acessados pelos apps
* A falha de login não registra **qual login foi tentado**
* Não há limite de tentativas nem bloqueio de conta
* No app seguro, senhas com mais de 72 bytes causam erro 500 (limite do bcrypt)
* O repositório não inclui dados de exemplo (veja a observação em "Como Executar")
* O pipeline de CI executa Bandit e Safety, mas não bloqueia o build
* Não há testes automatizados
* CPF e dados clínicos são armazenados sem criptografia

## 🗺️ Próximos passos

* Criar `seed.sql` com dados de exemplo
* Criar um usuário de banco com permissões mínimas para o app seguro
* Registrar o login tentado nas falhas de autenticação
* Tornar o CI bloqueante e adicionar `requirements.txt`
* Adicionar testes automatizados

---

## 📸 Evidências do Projeto

### Auditoria de Logs

![Auditoria](assets/auditoria-logs.jpg)

### Mitigação de SQL Injection

![SQL Injection](assets/sql-injection-mitigation.jpg)

### Modelagem Hospitalar

![Modelagem](assets/modelagem-hospitalar.jpg)

### Estrutura dos Dados

![Estrutura](assets/estrutura-dados.jpg)

### Controle de Acesso

![Controle](assets/controle-acesso-auditoria.jpg)

---

## 📂 Estrutura

```text
.github/workflows/security.yml
app/
├── app_vuln.py
├── app_secure.py
└── attacks.py
assets/
docs/
der.md
queries.sql
schema.dbml
schema.sql
```

---

## 🛠️ Tecnologias

* Python
* Flask
* PostgreSQL
* psycopg2
* bcrypt
* requests
* GitHub Actions
* Bandit
* Safety

---

## 🚀 Como Executar

### Pré-requisitos

* Python 3
* PostgreSQL instalado e rodando localmente

### 1. Banco de dados

1. Crie o banco, com este nome exato (os apps se conectam a ele):

```sql
CREATE DATABASE hospital_security;
```

2. Conecte ao banco `hospital_security` e execute o `schema.sql`.
3. (Opcional) O `queries.sql` traz consultas de exemplo e de auditoria.

> **Observação:** o repositório ainda não inclui dados de exemplo. Para testar o login, cadastre um usuário na tabela `usuario_sistema`. O app seguro espera a coluna `senha_hash` com hash bcrypt, enquanto o app vulnerável compara a senha digitada diretamente com essa coluna. O teste de "login normal" do `attacks.py` (usuário `ricardo.lima`) só funciona depois de você cadastrar esse usuário.

### 2. Dependências

```bash
pip install flask psycopg2-binary bcrypt requests
```

### 3. Senha do banco

Os apps leem a senha do PostgreSQL da variável de ambiente `DB_PASSWORD`. Defina-a no terminal antes de rodar (no PowerShell):

```powershell
$env:DB_PASSWORD = "sua-senha"
```

Sem a variável, o app inicia, mas as requisições de login falham com erro 500. A variável vale só para aquele terminal. Nunca grave a senha no código nem faça commit de um arquivo `.env`.

### 4. Iniciar as aplicações

Cada app fica rodando e ocupa o terminal, então use **dois terminais**, com `DB_PASSWORD` definida em ambos:

```bash
# Terminal 1: app vulnerável (porta 5000)
python app/app_vuln.py

# Terminal 2: app seguro (porta 5001)
python app/app_secure.py
```

> **Aviso:** o app vulnerável é inseguro de propósito (SQL Injection e `debug=True`). Rode somente na sua máquina e não o exponha na rede.

### 5. Executar os ataques

Com os dois apps rodando, abra um terceiro terminal:

```bash
python app/attacks.py
```

---

## 👨‍💻 Autor

Victor Silva

Estudante de Engenharia de Software com foco em Cibersegurança.

LinkedIn:
https://linkedin.com/in/victor-cyber