# Database Structure

## Notifications Table

Fields:

id
title
message
userId
createdAt
read

Example:

{
 id: "uuid",
 title: "System Update",
 message: "The system will be updated tonight",
 userId: "123",
 createdAt: "2026-03-01T20:00:00",
 read: false
}

## Users Table

Fields:

id
name
email
role

Roles:
- user
- admin