import { useState, useEffect } from 'react';
import { useAuth } from '../context/AuthContext';
import Header from '../components/Header';
import api from '../services/api';
import { FaBell, FaPaperPlane, FaUsers, FaUser } from 'react-icons/fa';
import './AdminPanel.css';

function AdminPanel() {
  const [activeTab, setActiveTab] = useState('send');
  const [users, setUsers] = useState([]);
  const [allNotifications, setAllNotifications] = useState([]);
  const [loading, setLoading] = useState(false);
  const [formData, setFormData] = useState({
    title: '',
    message: '',
    userId: '',
    broadcast: false
  });
  const [successMessage, setSuccessMessage] = useState('');
  const [errorMessage, setErrorMessage] = useState('');
  useAuth(); // Garante que o usuário está autenticado

  useEffect(() => {
    fetchUsers();
    fetchAllNotifications();
  }, []);
  // eslint-disable-next-line react-hooks/exhaustive-deps
  
  const fetchUsers = async () => {
    try {
      const response = await api.get('/notifications/admin/users');
      setUsers(response.data);
    } catch (error) {
      console.error('Erro ao buscar usuários:', error);
    }
  };

  const fetchAllNotifications = async () => {
    try {
      const response = await api.get('/notifications/admin/all');
      setAllNotifications(response.data);
    } catch (error) {
      console.error('Erro ao buscar notificações:', error);
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setSuccessMessage('');
    setErrorMessage('');

    try {
      const response = await api.post('/notifications/send', formData);
      setSuccessMessage(response.data.message);
      setFormData({ title: '', message: '', userId: '', broadcast: false });
      fetchAllNotifications();
    } catch (error) {
      setErrorMessage(error.response?.data?.error || 'Erro ao enviar notificação');
    } finally {
      setLoading(false);
    }
  };

  const handleInputChange = (e) => {
    const { name, value, type, checked } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: type === 'checkbox' ? checked : value
    }));
  };

  return (
    <div className="admin-panel">
      <Header />

      <div className="container">
        <div className="admin-header">
          <h2>
            <FaBell /> Painel Administrativo
          </h2>
          <p>Gerencie notificações e usuários do sistema</p>
        </div>

        <div className="admin-tabs">
          <button
            type="button"
            className={`tab-button ${activeTab === 'send' ? 'active' : ''}`}
            onClick={() => setActiveTab('send')}
          >
            <FaPaperPlane /> Enviar Notificação
          </button>
          <button
            type="button"
            className={`tab-button ${activeTab === 'users' ? 'active' : ''}`}
            onClick={() => setActiveTab('users')}
          >
            <FaUsers /> Usuários ({users.length})
          </button>
          <button
            type="button"
            className={`tab-button ${activeTab === 'history' ? 'active' : ''}`}
            onClick={() => setActiveTab('history')}
          >
            <FaBell /> Histórico ({allNotifications.length})
          </button>
        </div>

        {activeTab === 'send' && (
          <div className="card fade-in">
            <div className="card-header">
              <h2 className="card-title">Criar e Enviar Notificação</h2>
            </div>

            {successMessage && (
              <div className="success-message">{successMessage}</div>
            )}
            {errorMessage && (
              <div className="error-message">{errorMessage}</div>
            )}

            <form onSubmit={handleSubmit} className="admin-form">
              <div className="form-group">
                <label htmlFor="title">Título da Notificação *</label>
                <input
                  type="text"
                  id="title"
                  name="title"
                  value={formData.title}
                  onChange={handleInputChange}
                  placeholder="Ex: Atualização do Sistema"
                  required
                />
              </div>

              <div className="form-group">
                <label htmlFor="message">Mensagem *</label>
                <textarea
                  id="message"
                  name="message"
                  value={formData.message}
                  onChange={handleInputChange}
                  placeholder="Digite a mensagem da notificação..."
                  rows="4"
                  required
                />
              </div>

              <div className="form-group checkbox-group">
                <label>
                  <input
                    type="checkbox"
                    name="broadcast"
                    checked={formData.broadcast}
                    onChange={handleInputChange}
                  />
                  <span>Enviar para todos os usuários (Broadcast)</span>
                </label>
              </div>

              {!formData.broadcast && (
                <div className="form-group">
                  <label htmlFor="userId">Selecionar Usuário *</label>
                  <select
                    id="userId"
                    name="userId"
                    value={formData.userId}
                    onChange={handleInputChange}
                    required={!formData.broadcast}
                  >
                    <option value="">Selecione um usuário...</option>
                    {users.map(user => (
                      <option key={user.id} value={user.id}>
                        {user.name} ({user.email}) - {user.role}
                      </option>
                    ))}
                  </select>
                </div>
              )}

              <button type="submit" className="btn btn-primary btn-block" disabled={loading}>
                {loading ? 'Enviando...' : <><FaPaperPlane /> Enviar Notificação</>}
              </button>
            </form>
          </div>
        )}

        {activeTab === 'users' && (
          <div className="card fade-in">
            <div className="card-header">
              <h2 className="card-title">Usuários Cadastrados</h2>
            </div>
            <div className="users-list">
              {users.map(user => (
                <div key={user.id} className="user-item">
                  <div className="user-icon">
                    <FaUser />
                  </div>
                  <div className="user-details">
                    <h3>{user.name}</h3>
                    <p>{user.email}</p>
                    <span className={`role-badge ${user.role}`}>{user.role}</span>
                  </div>
                  <div className="user-date">
                    {new Date(user.created_at).toLocaleDateString('pt-BR')}
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        {activeTab === 'history' && (
          <div className="card fade-in">
            <div className="card-header">
              <h2 className="card-title">Histórico de Notificações</h2>
            </div>
            <div className="notifications-history">
              {allNotifications.map(notification => (
                <div key={notification.id} className="history-item">
                  <div className="history-content">
                    <h3>{notification.title}</h3>
                    <p>{notification.message}</p>
                    <div className="history-meta">
                      <span>Para: {notification.user_name} ({notification.user_email})</span>
                      <span>•</span>
                      <span>{new Date(notification.created_at).toLocaleString('pt-BR')}</span>
                      <span>•</span>
                      <span className={notification.read ? 'status-read' : 'status-unread'}>
                        {notification.read ? 'Lida' : 'Não lida'}
                      </span>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

export default AdminPanel;
