-- ============================================================
-- Dados de exemplo (FICTÍCIOS) para o laboratório
-- Projeto: db-security-hospital
-- ============================================================
-- Execute UMA vez, logo depois do schema.sql, em um banco vazio:
--   psql -U postgres -d hospital_security -f seed.sql
--
-- Todos os nomes, CPFs e telefones são inventados.
-- Credenciais de laboratório (senhas fracas de propósito, só para testes locais):
--   ricardo.lima / senha123       (perfil medico)
--   admin        / admin-lab-123  (perfil admin)
-- As senhas ficam armazenadas como hash bcrypt, nunca em texto puro.
-- ============================================================

INSERT INTO medico (crm, nome, telefone, especialidade) VALUES
    ('CRM123456', 'Dr.Ricardo Lima', '16900000001', 'Clinica Geral'),
    ('CRM654321', 'Dra.Ana Souza',   '16900000002', 'Cardiologia');

INSERT INTO paciente (nome, cpf, data_nascimento, sexo, telefone, endereco, email) VALUES
    ('Maria Fernandes', '00000000001', '1985-03-12', 'F', '16911110001', 'Rua A, 100',  'maria@exemplo.com'),
    ('Joao Pereira',    '00000000002', '1978-11-30', 'M', '16911110002', 'Rua B, 200',  'joao@exemplo.com'),
    ('Carla Mendes',    '00000000003', '1992-07-05', 'F', '16911110003', 'Rua C, 300',  'carla@exemplo.com'),
    ('Pedro Alves',     '00000000004', '1966-01-22', 'M', '16911110004', 'Rua D, 400',  'pedro@exemplo.com');

INSERT INTO consulta (id_paciente, id_medico, data_hora, status) VALUES
    (1, 1, '2026-04-20 09:00:00', 'Concluida'),
    (2, 1, '2026-04-21 10:30:00', 'Concluida'),
    (3, 2, '2026-04-22 14:00:00', 'Concluida'),
    (4, 1, '2026-04-25 08:00:00', 'Agendada'),
    (1, 2, '2026-04-26 11:00:00', 'Cancelada');

INSERT INTO prontuario (id_paciente, diagnostico, alergias, medicamento_continuo, ultima_atualizacao) VALUES
    (1, 'Hipertensao', 'Nenhuma conhecida', 'Losartana', '2026-04-20 09:40:00'),
    (2, 'Diabetes tipo 2', 'Dipirona', 'Metformina', '2026-04-21 11:10:00');

INSERT INTO medicacao (nome, fabricante, principio_ativo) VALUES
    ('Losartana 50mg', 'Laboratorio Exemplo', 'Losartana potassica'),
    ('Metformina 500mg', 'Laboratorio Exemplo', 'Cloridrato de metformina');

INSERT INTO prescricao (id_consulta, id_remedio, duracao_dias, dosagem, frequencia) VALUES
    (1, 1, 30, '50 mg',  '1x ao dia'),
    (2, 2, 60, '500 mg', '2x ao dia');

INSERT INTO usuario_sistema (id_medico, login, senha_hash, perfil, ultimo_acesso) VALUES
    (1,    'ricardo.lima', '$2b$12$J124LSIoOSgA0TgP.yyCO.PFuwU21Y2kUTc7X./7LHEMYFc8PcRDW', 'medico', NULL),
    (NULL, 'admin',        '$2b$12$DA.hic52mGbOE79gqrDtyup9QSeypq32vaqwvSS80juNaeUL6CKM.', 'admin',  NULL);

-- Acessos de exemplo para as consultas de auditoria do queries.sql.
-- O último (03:00, IP desconhecido) é o "acesso suspeito" fora do horário comercial.
INSERT INTO log_acesso (id_usuario, operacao, tabela_acessada, data_hora, ip_origem) VALUES
    (1, 'SELECT', 'prontuario', '2026-04-24 08:15:00', '192.168.1.10'),
    (1, 'SELECT', 'paciente',   '2026-04-24 08:20:00', '192.168.1.10'),
    (2, 'UPDATE', 'prontuario', '2026-04-23 14:30:00', '192.168.1.15'),
    (1, 'SELECT', 'prontuario', '2026-04-24 03:00:00', '10.0.0.99');