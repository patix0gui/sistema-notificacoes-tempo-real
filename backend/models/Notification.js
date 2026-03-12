const pool = require('../config/database');
const { v4: uuidv4 } = require('uuid');

class Notification {
  static async create(title, message, userId) {
    const id = uuidv4();
    const result = await pool.query(
      'INSERT INTO notifications (id, title, message, user_id) VALUES ($1, $2, $3, $4) RETURNING *',
      [id, title, message, userId]
    );
    return result.rows[0];
  }

  static async getByUserId(userId) {
    const result = await pool.query(
      'SELECT * FROM notifications WHERE user_id = $1 ORDER BY created_at DESC',
      [userId]
    );
    return result.rows;
  }

  static async getUnreadCount(userId) {
    const result = await pool.query(
      'SELECT COUNT(*) as count FROM notifications WHERE user_id = $1 AND read = false',
      [userId]
    );
    return parseInt(result.rows[0].count);
  }

  static async markAsRead(notificationId, userId) {
    const result = await pool.query(
      'UPDATE notifications SET read = true WHERE id = $1 AND user_id = $2 RETURNING *',
      [notificationId, userId]
    );
    return result.rows[0];
  }

  static async markAllAsRead(userId) {
    await pool.query(
      'UPDATE notifications SET read = true WHERE user_id = $1 AND read = false',
      [userId]
    );
    return { success: true };
  }

  static async delete(notificationId, userId) {
    const result = await pool.query(
      'DELETE FROM notifications WHERE id = $1 AND user_id = $2 RETURNING *',
      [notificationId, userId]
    );
    return result.rows[0];
  }

  static async getAll() {
    const result = await pool.query(
      'SELECT n.*, u.name as user_name, u.email as user_email FROM notifications n JOIN users u ON n.user_id = u.id ORDER BY n.created_at DESC'
    );
    return result.rows;
  }
}

module.exports = Notification;
