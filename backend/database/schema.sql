-- Criação do banco de dados
-- CREATE DATABASE notifications_db;

-- Tabela de usuários
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  role VARCHAR(50) DEFAULT 'user' CHECK (role IN ('user', 'admin')),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de notificações
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  read BOOLEAN DEFAULT false,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Índices para melhorar performance
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications(read);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON notifications(created_at DESC);

-- Inserir usuário admin padrão (senha: admin123)
INSERT INTO users (name, email, password, role) 
VALUES ('Admin', 'admin@example.com', '$2a$10$XqWKzZv4ZqCZ3w5rqJfKKu1Xv5O5vYJ0XqWKzZv4ZqCZ3w5rqJfKKu', 'admin')
ON CONFLICT (email) DO NOTHING;

-- Inserir usuário teste (senha: user123)
INSERT INTO users (name, email, password, role) 
VALUES ('Usuário Teste', 'user@example.com', '$2a$10$XqWKzZv4ZqCZ3w5rqJfKKu1Xv5O5vYJ0XqWKzZv4ZqCZ3w5rqJfKKu', 'user')
ON CONFLICT (email) DO NOTHING;
