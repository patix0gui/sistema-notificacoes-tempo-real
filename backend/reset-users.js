const bcrypt = require('bcryptjs');
const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  connectionString: process.env.DATABASE_URL
});

async function resetUsers() {
  try {
    console.log('🔄 Resetando usuários...\n');

    // Gerar hashes corretos
    const adminPassword = await bcrypt.hash('admin123', 10);
    const userPassword = await bcrypt.hash('user123', 10);

    console.log('📝 Senhas geradas:');
    console.log('  Admin hash:', adminPassword.substring(0, 30) + '...');
    console.log('  User hash:', userPassword.substring(0, 30) + '...\n');

    // Deletar usuários existentes
    await pool.query('DELETE FROM users WHERE email IN ($1, $2)', 
      ['admin@example.com', 'user@example.com']);
    
    console.log('🗑️  Usuários antigos removidos\n');

    // Inserir admin
    const adminResult = await pool.query(
      `INSERT INTO users (name, email, password, role) 
       VALUES ($1, $2, $3, $4) 
       RETURNING id, name, email, role`,
      ['Admin User', 'admin@example.com', adminPassword, 'admin']
    );

    console.log('✅ Admin criado:');
    console.log('   Email:', adminResult.rows[0].email);
    console.log('   Senha: admin123');
    console.log('   Role:', adminResult.rows[0].role);
    console.log('   ID:', adminResult.rows[0].id);
    console.log('');

    // Inserir usuário normal
    const userResult = await pool.query(
      `INSERT INTO users (name, email, password, role) 
       VALUES ($1, $2, $3, $4) 
       RETURNING id, name, email, role`,
      ['Test User', 'user@example.com', userPassword, 'user']
    );

    console.log('✅ Usuário criado:');
    console.log('   Email:', userResult.rows[0].email);
    console.log('   Senha: user123');
    console.log('   Role:', userResult.rows[0].role);
    console.log('   ID:', userResult.rows[0].id);
    console.log('');

    // Listar todos os usuários
    const allUsers = await pool.query('SELECT id, name, email, role, created_at FROM users ORDER BY created_at');
    
    console.log('👥 Todos os usuários no banco:');
    console.log('════════════════════════════════════════════════════════════');
    allUsers.rows.forEach((user, index) => {
      console.log(`${index + 1}. ${user.name}`);
      console.log(`   Email: ${user.email}`);
      console.log(`   Role: ${user.role}`);
      console.log(`   ID: ${user.id}`);
      console.log('');
    });

    console.log('════════════════════════════════════════════════════════════');
    console.log('✅ CONCLUÍDO! Agora você pode fazer login com:');
    console.log('');
    console.log('👑 Admin:');
    console.log('   Email: admin@example.com');
    console.log('   Senha: admin123');
    console.log('');
    console.log('👤 Usuário:');
    console.log('   Email: user@example.com');
    console.log('   Senha: user123');
    console.log('════════════════════════════════════════════════════════════');

    process.exit(0);
  } catch (error) {
    console.error('❌ Erro:', error.message);
    process.exit(1);
  }
}

resetUsers();
