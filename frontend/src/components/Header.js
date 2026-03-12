import React from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import NotificationBell from './NotificationBell';
import { FaSignOutAlt, FaUserShield, FaTachometerAlt } from 'react-icons/fa';
import './Header.css';

function Header() {
  const { user, logout, isAdmin } = useAuth();
  const navigate = useNavigate();

  const handleLogout = () => {
    logout();
    navigate('/login');
  };

  return (
    <header className="app-header">
      <div className="header-container">
        <div className="header-left">
          <h1 className="header-logo">
            <span className="logo-icon">🔔</span>
            Sistema de Notificações
          </h1>
        </div>

        <div className="header-right">
          {/* Bell com dropdown */}
          <NotificationBell />

          {/* Informações do usuário */}
          <div className="user-section">
            <div className="user-info">
              <span className="user-name">{user?.name}</span>
              {user?.role === 'admin' && (
                <span className="role-badge admin-badge">Admin</span>
              )}
            </div>

            {/* Botões de navegação */}
            <div className="header-actions">
              {isAdmin() && (
                <>
                  <button 
                    type="button"
                    className="header-btn btn-dashboard" 
                    onClick={() => navigate('/dashboard')}
                    title="Dashboard"
                  >
                    <FaTachometerAlt />
                  </button>
                  <button 
                    type="button"
                    className="header-btn btn-admin" 
                    onClick={() => navigate('/admin')}
                    title="Painel Admin"
                  >
                    <FaUserShield />
                  </button>
                </>
              )}
              <button 
                type="button"
                className="header-btn btn-logout" 
                onClick={handleLogout}
                title="Sair"
              >
                <FaSignOutAlt />
              </button>
            </div>
          </div>
        </div>
      </div>
    </header>
  );
}

export default Header;
