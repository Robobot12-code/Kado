# KADO — Knowledge Adaptive Dynamic Organizer

KADO is an adaptive learning mobile application designed to enhance student engagement through personalized content delivery, mood-aware explanations, and embedded system integration.

---

## Overview

KADO transforms traditional studying into an interactive, adaptive experience by:

* Accepting PDF or text input
* Adapting explanations based on user focus level
* Delivering content in step-by-step learning cards
* Generating quizzes automatically
* Sending quizzes to an ESP32 (LCD display) via MQTT
* Storing sessions in a backend database

---

## System Architecture

```text
Flutter App (Frontend)
        │
        ▼
Node.js Backend (API + Logic)
        │
        ▼
MongoDB (Database)

        │
        └──────► MQTT Broker (HiveMQ)
                        │
                        ▼
                    ESP32 + LCD
```

---

## Features

### UI/UX

* Soft pastel theme
* Animated penguin mascot (Kado)
* Smooth learning card transitions
* Focus-based feedback:

  * Focused
  * Confused
  * Tired

---

### Content Input

* Upload PDF files
* Paste custom text
* Automatic text extraction

---

### Adaptive Learning

Content is dynamically adjusted based on focus score:

| Focus Level | Mood     | Behavior                              |
| ----------- | -------- | ------------------------------------- |
| High        | Focused  | Concise explanations                  |
| Medium      | Confused | Simplified explanations with examples |
| Low         | Tired    | Short and motivational explanations   |

---

### Learning Cards

* Step-by-step explanations
* One concept per screen
* Progress tracking (e.g., `3 / 10`)
* Interactive "Next" navigation

---

### Quiz Generation

* Automatically generated questions
* Multiple-choice format
* Based on input content

---

### ESP32 Integration (MQTT)

* Sends quiz data via MQTT
* Uses HiveMQ public broker
* Optimized format for LCD display

Example message format:

```text
Question;Option1;Option2;Option3;CorrectIndex|...
```

---

### Backend & Database

* Node.js + Express backend
* MongoDB database
* Stores:

  * Learning sessions
  * Content
  * Mood
  * Generated chunks
  * Quiz data

---

## Tech Stack

### Frontend (Mobile)

* Flutter
* Provider (State Management)

### Backend

* Node.js
* Express.js

### Database

* MongoDB

### Communication

* REST API (Flutter ↔ Backend)
* MQTT (Flutter → ESP32)

---

## Project Structure

### Flutter

```text
lib/
 ├── screens/
 ├── providers/
 ├── services/
 ├── widgets/
 └── theme/
```

---

### Backend

```text
backend/
 ├── server.js
 ├── models/
 ├── controllers/
 ├── routes/
 └── services/
```

---

## Installation & Setup

### 1. Backend Setup

```bash
cd backend
npm install
```

Create `.env` file:

```text
MONGO_URI=your_mongodb_connection_string
```

Run server:

```bash
node server.js
```

---

### 2. Flutter Setup

```bash
flutter pub get
flutter run
```

Update API URL in:

```text
ApiService → baseUrl
```

---

### 3. MQTT Broker

* Broker: broker.hivemq.com
* Topic: kado/quiz

---

## Testing

### Manual Testing

* Upload or paste content
* Verify adaptive learning cards
* Complete quiz
* Send quiz via MQTT
* Monitor MQTT using tools like MQTTX

---

## Future Improvements

* User authentication (JWT)
* Analytics dashboard (focus trends)
* Real AI/NLP integration
* Smarter quiz generation
* Two-way ESP32 communication

---

## Project Context

KADO is designed as a final year project combining:

* Mobile development
* Backend systems
* Embedded systems (ESP32)
* Adaptive learning concepts

---

## Author

Developed by KADO Team

---

## Final Note

KADO aims to bridge learning behavior with intelligent systems to create a more personalized and interactive educational experience.

---
