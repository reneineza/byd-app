# BYD Properties Mobile Application (Flutter)

This document outlines the final implementation plan for building a mobile application for the BYD Properties platform using Flutter.

## Overview

The BYD Properties mobile application will be a cross-platform (iOS and Android) mobile app that mirrors the full operational capacity of the existing Next.js web application. It will serve clients, agents, and administrators. By leveraging the existing Supabase backend, we will ensure seamless data synchronization between the web and mobile platforms. The app will be built using **Flutter**, delivering a high-performance, native-feeling experience.

## Proposed Tech Stack

| Component | Technology | Rationale |
|-----------|------------|-----------|
| **Framework** | Flutter | Delivers compiled native performance for iOS and Android from a single codebase. |
| **Backend/DB** | Supabase Flutter SDK | Connects directly to the existing Supabase database. |
| **State Management**| Provider or Riverpod | Robust state management for handling user roles and property data. |
| **Push Notifications**| Firebase Cloud Messaging (FCM) | Reliable push notifications to clients, agents, and admins. |
| **Local Storage** | Hive / Shared Preferences | For offline caching of properties and saved searches. |
| **Routing** | GoRouter | Declarative routing package for Flutter, ideal for deep linking. |

## Core Features (Full Capacity)

The mobile app will have specialized views and advanced native features based on the user's role:

### 1. Client Features & Advantages
- **Discovery & Search**: Featured properties, robust filtering by location, price, and type.
- **Location-Based Discovery**: GPS-enabled "Properties Near Me" map view, and geo-fencing to alert clients when they enter premium neighborhoods.
- **Smart Alerts & Saved Searches**: Clients can save specific filters and receive instant push notifications when matching properties are listed.
- **Offline Capabilities**: Properties are cached locally so clients can view their favorites without an internet connection. Inquiries written offline are saved and sent automatically upon reconnection.
- **Engagement & Sharing**: Deep linking into WhatsApp for inquiries and native OS share sheets to easily send properties to friends.

### 2. Agent Features & Advantages
- **Biometric Login**: Secure, instant access to the CRM using FaceID or Fingerprint scanning.
- **CRM Dashboard & Quick Logging**: View assigned leads and quickly log interactions immediately after a physical showing.
- **Lead Notifications**: Instant push notifications when a client submits an inquiry on their property.
- **Property Management**: View their listed properties and approval status.

### 3. Admin Features
- **Biometric Login**: Secure, instant access to the dashboard.
- **Comprehensive Dashboard**: View overall stats (total properties, active agents, new inquiries).
- **Property Moderation**: Review and approve newly submitted properties directly from the mobile app.
- **System Alerts**: Push notifications for critical events.

## Implementation Steps

The app will be built inside `C:\Users\ineza\OneDrive\Desktop\ABBA LTD\CODING PROJECTS\BYD APP`.

### 1. Project Initialization
- Create the Flutter project in the designated folder.
- Clean up default template code and configure basic folder structure (`lib/core`, `lib/features`, `lib/services`).

### 2. Core Integration
- Set up Supabase Flutter SDK and connect to the database.
- Implement the authentication flow, including Biometric login setup.

### 3. Feature Development
- **Phase A**: Client UI (Home, Search, Map View, Offline Caching).
- **Phase B**: Agent/Admin UI (Dashboards, Approvals).
- **Phase C**: Push Notifications (FCM + Supabase Edge Functions / Triggers).

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure Dart code quality.
- Write unit tests for core state management logic.

### Manual Verification
- Run the app on an Android Emulator / iOS Simulator.
- Authenticate as an Admin, Agent, and normal user to verify role-based routing.
- Test offline caching by disabling the emulator's internet connection.
- Test biometric prompts (using emulator tools).
- Test push notification delivery for different events.
