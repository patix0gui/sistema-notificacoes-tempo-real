import React from 'react';
import { useAuth } from '../context/AuthContext';
import { useNotifications } from '../context/NotificationContext';
import Header from '../components/Header';
import NotificationList from '../components/NotificationList';
import { FaBell } from 'react-icons/fa';
import './Dashboard.css';

function Dashboard() {
  const { user } = useAuth();
  const { unreadCount, markAllAsRead } = useNotifications();

  return (
    <div className="dashboard">
      <Header />

      <div className="container">
        <div className="notification-header">
          <div className="notification-stats">
            <h2>
              <FaBell /> Histórico de Notificações
            </h2>
            {unreadCount > 0 && (
              <span className="unread-badge">
                {unreadCount} {unreadCount === 1 ? 'não lida' : 'não lidas'}
              </span>
            )}
          </div>
          {unreadCount > 0 && (
            <button type="button" className="btn btn-secondary" onClick={markAllAsRead}>
              Marcar todas como lidas
            </button>
          )}
        </div>

        <NotificationList />
      </div>
    </div>
  );
}

export default Dashboard;
