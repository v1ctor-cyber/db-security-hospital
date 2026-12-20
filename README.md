# 🏥 Hospital Security Monitoring Lab

Laboratório prático de cibersegurança desenvolvido para simular monitoramento, auditoria e proteção de dados em um ambiente hospitalar.

O projeto demonstra como decisões de segurança aplicadas desde a modelagem do banco de dados reduzem riscos de acesso indevido, vazamento de informações sensíveis e ataques de SQL Injection.

---

## 🎯 Objetivos

* Implementar controles de segurança em banco de dados
* Registrar e auditar acessos a informações sensíveis
* Detectar comportamentos suspeitos através de logs
* Demonstrar vulnerabilidades e suas mitigações
* Simular cenários utilizados por equipes SOC e Blue Team

---

## 🔐 Controles de Segurança Implementados

### Auditoria de Acessos

A tabela `LOG_ACESSO` registra:

* Usuário autenticado
* Endereço IP
* Data e hora do acesso
* Operação realizada
* Recursos acessados

Esses registros permitem identificar atividades anômalas e apoiar investigações de incidentes.

### Proteção de Credenciais

O sistema nunca armazena senhas em texto puro.

* Hashing com bcrypt
* Verificação segura de credenciais
* Redução do impacto em caso de vazamento de dados

### Segregação de Dados Sensíveis

Informações médicas foram separadas em tabelas específicas para reduzir exposição desnecessária e aplicar o princípio do menor privilégio.

---

## ⚔️ Laboratório SQL Injection

O projeto contém duas versões da aplicação:

### Aplicação Vulnerável

`app_vuln.py`

Demonstra falhas comuns encontradas em sistemas reais:

* SQL Injection
* Comparação de senhas em texto puro
* Escalada de privilégios

Payload utilizado:

```sql
' OR '1'='1'--
```

### Aplicação Segura

`app_secure.py`

Implementa:

* Queries parametrizadas
* Hash de senhas com bcrypt
* Registro automático de auditoria
* Validação segura de autenticação

---

## 🧪 Resultados dos Testes

| Cenário         | Vulnerável | Seguro      |
| --------------- | ---------- | ----------- |
| Bypass de Login | ✅ Sucesso  | ❌ Bloqueado |
| SQL Injection   | ✅ Sucesso  | ❌ Bloqueado |
| Login Legítimo  | ✅ Sucesso  | ✅ Sucesso   |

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
app/
├── app_vuln.py
├── app_secure.py
└── attacks.py
assets/
docs/
queries.sql
schema.dbml
schema.sql
der.md
```

---

## 🛠️ Tecnologias

* Python
* Flask
* PostgreSQL
* psycopg2
* bcrypt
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
3. (Opcional) O `queries.sql` traz consultas de exemplo e de auditoria, como acessos fora do horário comercial.

> **Observação:** o repositório ainda não inclui dados de exemplo. Para testar o login, cadastre um usuário na tabela `usuario_sistema`. O app seguro espera a coluna `senha_hash` com hash bcrypt, enquanto o app vulnerável compara a senha digitada diretamente com essa coluna. Por isso o teste de "login normal" do `attacks.py` (usuário `ricardo.lima`) só funciona depois de você cadastrar esse usuário.

### 2. Dependências

```bash
pip install flask psycopg2-binary bcrypt requests
```

### 3. Senha do banco

Os apps leem a senha do PostgreSQL da variável de ambiente `DB_PASSWORD`. Ela é obrigatória: sem ela, o app não inicia. Defina-a no terminal antes de rodar (no PowerShell):

```powershell
$env:DB_PASSWORD = "sua-senha"
```

A variável vale só para aquele terminal. Nunca grave a senha no código nem faça commit de um arquivo `.env`.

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
