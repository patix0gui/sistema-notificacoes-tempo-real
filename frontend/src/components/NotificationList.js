import React from 'react';
import { useNotifications } from '../context/NotificationContext';
import NotificationItem from './NotificationItem';
import { FaBell } from 'react-icons/fa';
import './NotificationList.css';

function NotificationList() {
  const { notifications, loading } = useNotifications();

  if (loading) {
    return (
      <div className="card">
        <div className="loading">Carregando notificações...</div>
      </div>
    );
  }

  if (notifications.length === 0) {
    return (
      <div className="card">
        <div className="empty-state">
          <FaBell />
          <p>Nenhuma notificação encontrada</p>
          <p style={{ fontSize: '14px', marginTop: '8px' }}>
            Você será notificado quando houver atualizações
          </p>
        </div>
      </div>
    );
  }

  return (
    <div className="notifications-container">
      {notifications.map((notification, index) => (
        <NotificationItem
          key={notification.id}
          notification={notification}
          index={index}
        />
      ))}
    </div>
  );
}

export default NotificationList;
