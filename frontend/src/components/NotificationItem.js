import React, { useState } from 'react';
import { useNotifications } from '../context/NotificationContext';
import { FaBell, FaCheck, FaTrash, FaClock } from 'react-icons/fa';
import './NotificationItem.css';

function NotificationItem({ notification, index = 0, compact = false }) {
  const { markAsRead, deleteNotification } = useNotifications();
  const [isDeleting, setIsDeleting] = useState(false);

  const handleMarkAsRead = async () => {
    if (!notification.read) {
      await markAsRead(notification.id);
    }
  };

  const handleDelete = async () => {
    setIsDeleting(true);
    await deleteNotification(notification.id);
  };

  const formatDate = (dateString) => {
    const date = new Date(dateString);
    const now = new Date();
    const diffMs = now - date;
    const diffMins = Math.floor(diffMs / 60000);
    const diffHours = Math.floor(diffMs / 3600000);
    const diffDays = Math.floor(diffMs / 86400000);

    if (diffMins < 1) return 'Agora mesmo';
    if (diffMins < 60) return `${diffMins} ${diffMins === 1 ? 'minuto' : 'minutos'} atrás`;
    if (diffHours < 24) return `${diffHours} ${diffHours === 1 ? 'hora' : 'horas'} atrás`;
    if (diffDays < 7) return `${diffDays} ${diffDays === 1 ? 'dia' : 'dias'} atrás`;
    
    return date.toLocaleDateString('pt-BR', {
      day: '2-digit',
      month: '2-digit',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit'
    });
  };

  return (
    <div
      className={`notification-item ${notification.read ? 'read' : 'unread'} ${isDeleting ? 'deleting' : ''} ${compact ? 'compact' : ''}`}
      style={{ animationDelay: `${index * 0.05}s` }}
    >
      {!compact && (
        <div className="notification-icon">
          <FaBell />
        </div>
      )}
      
      <div className="notification-content" onClick={handleMarkAsRead}>
        <div className="notification-header">
          <h3 className="notification-title">{notification.title}</h3>
          {!notification.read && <span className="unread-dot"></span>}
        </div>
        <p className="notification-message">{notification.message}</p>
        {!compact && (
          <div className="notification-footer">
            <span className="notification-time">
              <FaClock /> {formatDate(notification.created_at)}
            </span>
          </div>
        )}
      </div>

      <div className="notification-actions">
        {!notification.read && (
          <button
            className="action-btn read-btn"
            onClick={handleMarkAsRead}
            title="Marcar como lida"
          >
            <FaCheck />
          </button>
        )}
        {!compact && (
          <button
            className="action-btn delete-btn"
            onClick={handleDelete}
            title="Deletar notificação"
          >
            <FaTrash />
          </button>
        )}
      </div>
    </div>
  );
}

export default NotificationItem;
