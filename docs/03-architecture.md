# System Architecture

The system follows a client-server architecture.

Frontend:
React application responsible for:
- Displaying notifications
- Real-time updates
- Notification UI
- Admin panel interface

Backend:
Node.js API responsible for:
- Notification creation
- Notification storage
- User notification retrieval
- Real-time notification broadcasting

Real-time communication is handled using WebSockets via Socket.IO.

Database stores:
- Users
- Notifications
- Notification read status

Architecture Flow:

Admin creates notification
→ Backend saves notification
→ Backend broadcasts via WebSocket
→ React frontend receives notification
→ UI updates instantly