# API Endpoints

Base URL:

/api

## Create Notification

POST /notifications

Body:

{
 title: string,
 message: string,
 userId: string
}

## Get User Notifications

GET /notifications/:userId

Returns all notifications for a user.

## Mark Notification as Read

PATCH /notifications/:id/read

Updates the notification status.

## Get Unread Count

GET /notifications/:userId/unread-count

Returns number of unread notifications.