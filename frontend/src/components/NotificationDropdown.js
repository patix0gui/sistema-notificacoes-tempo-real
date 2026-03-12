import React from 'react';
import { useNavigate } from 'react-router-dom';
import { useNotifications } from '../context/NotificationContext';
import NotificationItem from './NotificationItem';
import { FaCheckDouble, FaHistory } from 'react-icons/fa';
import './NotificationDropdown.css';

function NotificationDropdown({ onClose }) {
  const { notifications, markAllAsRead } = useNotifications();
  const navigate = useNavigate();

  // Mostrar apenas as 5 notificações mais recentes
  const recentNotifications = notifications.slice(0, 5);

  const handleMarkAllAsRead = async () => {
    await markAllAsRead();
  };

  const handleViewAll = () => {
    navigate('/dashboard');
    onClose();
  };

  return (
    <div className="notification-dropdown">
      <div className="dropdown-header">
        <h3>Notificações</h3>
        {notifications.length > 0 && (
          <button 
            type="button"
            className="btn-mark-all" 
            onClick={handleMarkAllAsRead}
            title="Marcar todas como lidas"
          >
            <FaCheckDouble />
          </button>
        )}
      </div>

      <div className="dropdown-body">
        {notifications.length === 0 ? (
          <div className="empty-state">
            <p>Nenhuma notificação</p>
          </div>
        ) : (
          <>
            <div className="notification-list-dropdown">
              {recentNotifications.map((notification) => (
                <div key={notification.id} className="dropdown-notification-item">
                  <NotificationItem 
                    notification={notification} 
                    compact={true}
                  />
                </div>
              ))}
            </div>

            {notifications.length > 5 && (
              <div className="dropdown-footer">
                <button 
                  type="button"
                  className="btn-view-all" 
                  onClick={handleViewAll}
                >
                  <FaHistory /> Ver todas ({notifications.length})
                </button>
              </div>
            )}
          </>
        )}
      </div>
    </div>
  );
}

export default NotificationDropdown;
