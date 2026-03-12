# Real Time System

Real-time updates are implemented using Socket.IO.

When a notification is created:

1. Backend saves notification in database
2. Backend emits event:

socket.emit("new_notification")

3. Frontend listens for:

socket.on("new_notification")

4. UI updates automatically