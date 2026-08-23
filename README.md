**Table of Contents**

Overview
Problem Statement
Core Features
Application Flow
Tech Stack
System Architecture
Architecture Explanation
Repository Structure
Frontend Architecture
Backend Integration
Authentication
Voice AI Pipeline
Data Flow

**Overview**

SaarthiAI is a Flutter-based AI healthcare companion focused on providing users with an intuitive and conversational interface for accessing healthcare-related assistance.

The application combines:

** AI-powered conversational interaction
 Voice-based interaction
 Speech-to-text
 Text-to-speech
 Chat-style interfaces
 User authentication
 Patient information and medication management
 Token-based authentication
 Cross-platform Flutter UI**

The project is designed with a modular architecture so that the mobile client can communicate with a backend API while keeping authentication, services, state management, models, screens, and reusable UI components separated.

** Problem Statement**

Healthcare applications often provide fragmented experiences where users need to navigate multiple screens, manually enter information, or understand complicated medical terminology.

SaarthiAI aims to simplify this interaction by providing a conversational interface where users can interact with the application naturally.

The goal is to build a system that can eventually act as a digital healthcare companion by combining:

User → Conversational Interface → AI Services → Healthcare Data → Personalized Response

 **Authentication**

SaarthiAI includes a complete authentication flow consisting of:

User registration
User login
Additional signup details
Logout
Access-token management
Refresh-token management
Token verification
Persistent login state
The Flutter client communicates with the backend through REST APIs and stores authentication information locally using SharedPreferences.


🤖 **AI Voice Assistant**

The application contains a dedicated voicebot experience.

The current project includes:

Voicebot screen
Microphone interaction
Speech-to-text
Text-to-speech
Audio playback
Waveform animation
Voicebot state management

The main application registers the /voicebot route and launches the application through a splash screen.

🎙️** Speech-to-Text**

Users can provide input through their voice.

The project uses:

speech_to_text

for speech recognition.

This allows the application to convert spoken input into text that can then be processed by the conversational layer.

🔊** Text-to-Speech**

SaarthiAI also supports voice output using:

flutter_tts

This enables the assistant to respond through synthesized speech rather than relying exclusively on text.
**
💬 Conversational UI**

The application contains reusable chat components including:

Chat bubbles
Voice interaction controls
Waveform animations

These components are separated into the widgets layer to keep the UI modular and reusable.

** Patient & Medication Management**

The application currently contains screens and models related to:

Patient details
Patient medication
Medicines
Adding medicines
Patient medication viewing
Alerts
User profile
These components provide the foundation for healthcare-related data management within the application.
🔄 **Application Flow**

The high-level user journey is:

                    ┌──────────────────┐
                    │     SaarthiAI    │
                    │   Flutter App    │
                    └────────┬─────────┘
                             │
                             ▼
                    ┌──────────────────┐
                    │    SplashScreen  │
                    └────────┬─────────┘
                             │
                 ┌───────────┴───────────┐
                 ▼                       ▼
          ┌──────────────┐        ┌──────────────┐
          │    Login     │        │    Signup    │
          └──────┬───────┘        └──────┬───────┘
                 │                       │
                 └───────────┬───────────┘
                             ▼
                    ┌──────────────────┐
                    │   Authenticated  │
                    │      Session     │
                    └────────┬─────────┘
                             │
              ┌──────────────┼──────────────┐
              ▼              ▼              ▼
        ┌──────────┐   ┌──────────┐   ┌───────────┐
        │ Patient  │   │ Medicine │   │  Voicebot │
        │  Data    │   │   Data   │   │    AI     │
        └──────────┘   └──────────┘   └─────┬─────┘
                                             │
                                      ┌──────┴──────┐
                                      ▼             ▼
                                Speech-to-Text  Text-to-Speech
** Tech Stack**
Frontend
Technology	Purpose
Flutter	Cross-platform application development
Dart	Application programming language
Material 3	UI framework
Riverpod	State management
Lottie	Animations

The project currently targets Dart SDK ^3.11.4.

Networking
Package	Purpose
http	REST API communication
shared_preferences	Local persistence
dart:convert	JSON encoding/decoding

The API service handles authentication requests, token persistence, token refresh, verification, and logout.

Voice & Audio
Package	Purpose
speech_to_text	Speech recognition
flutter_tts	Text-to-speech
just_audio	Audio playback

State Management

SaarthiAI uses:

Flutter Riverpod

The root application is wrapped inside:

ProviderScope

which provides Riverpod state management throughout the application.
**
 Voice AI Pipeline**

The voice interaction architecture is designed around three primary stages:

flowchart LR

    A[" User Speech"]
    B[" Speech-to-Text"]
    C[" Text Input"]
    D[" Voicebot API"]
    E[" AI Processing"]
    F[" AI Response"]
    G[" Text-to-Speech"]
    H[" Audio Output"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
    G --> H

This separates voice recognition, API communication, AI processing, and audio output into distinct responsibilities.

**Data Flow**

A typical authenticated API request follows:

Flutter Screen
      │
      ▼
Riverpod Provider
      │
      ▼
Service Layer
      │
      ▼
HTTP Request
      │
      ▼
REST API
      │
      ▼
Backend Logic
      │
      ▼
Database / AI Service
      │
      ▼
JSON Response
      │
      ▼
Dart Model
      │
      ▼
Riverpod State
      │
      ▼
Flutter UI

This approach keeps business logic away from individual widgets and makes the application easier to maintain.

** Backend Integration**

The Flutter client currently communicates with a REST backend.

The API service currently defines the base API as:

https://sarthiai.duckdns.org/api

and documents the backend as a Django API in the source code.

Important: If the backend is migrated to Go in the future, the Flutter architecture does not need to be completely rewritten. The primary changes should be concentrated in the API/service layer and endpoint contracts.

For example:

Flutter
   │
   │ HTTP / JSON
   ▼
Go REST API
   │
   ├── Authentication
   ├── Patient Service
   ├── Medication Service
   ├── AI Service
   └── User Service
permission_handler	Runtime permissions

These dependencies are defined directly in the project's pubspec.yaml.
