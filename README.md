<div align="center">
  
  <img src="https://img.icons8.com/color/100/000000/cinema-.png" alt="CineBook Logo" width="80" height="80">

  # 🎬 CineBook
  **Advanced Movie Ticket Management System**
  
  <p>
    <img src="https://img.shields.io/badge/Java-17-ED8B00?style=for-the-badge&logo=java&logoColor=white" alt="Java" />
    <img src="https://img.shields.io/badge/Spring_Boot-6DB33F?style=for-the-badge&logo=spring-boot&logoColor=white" alt="Spring Boot" />
    <img src="https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL" />
    <img src="https://img.shields.io/badge/React-20232A?style=for-the-badge&logo=react&logoColor=61DAFB" alt="React" />
    <img src="https://img.shields.io/badge/Tailwind_CSS-38B2AC?style=for-the-badge&logo=tailwind-css&logoColor=white" alt="Tailwind CSS" />
  </p>

  *A robust, presentation-ready Database Management System (DBMS) project showcasing ACID properties, transactions, normalization, triggers, stored procedures, and more.*

</div>

---

## 📖 Overview
**CineBook** is a modern, responsive, and fully-featured Movie Ticket Booking application. Designed from the ground up to demonstrate Advanced Database Management Systems (ADBMS) principles, it combines a sleek, BookMyShow-inspired dark theme UI with a rock-solid PostgreSQL backend.

## ✨ Features

### 🔐 Advanced DBMS Implementation
*   **ACID Compliance**: Complete transactional integrity via PL/pgSQL Stored Procedures (`book_ticket_transaction`) ensuring atomicity during multi-seat bookings and payments.
*   **3NF Database Schema**: Fully normalized relational database model eliminating data redundancy.
*   **Database Triggers**: Automated triggers (`log_booking_insert`, `check_payment_amount`) for transparent audit logging and strict data integrity checks.
*   **Materialized Views**: Optimized querying using `analytics_dashboard_view` to power the admin dashboard without complex joins on the fly.
*   **Foreign Key Constraints & Cascading**: Robust relationships between Users, Movies, Theatres, Screens, Shows, Seats, Bookings, and Payments.

### 💻 Frontend (cinebook-ui)
*   **Modern Tech Stack**: React (TypeScript), Vite, and Tailwind CSS.
*   **Dynamic UI/UX**: Sleek dark mode, glassmorphism components, and subtle micro-animations for a premium feel.
*   **Live Seat Selection**: Real-time polling to detect taken seats instantly and prevent double-bookings.
*   **Admin & Theatre Portals**: Comprehensive dashboards to track revenue, user activity, and system alerts.

### ⚙️ Backend (cinebook-api)
*   **Spring Boot 2.7**: Scalable RESTful API architecture.
*   **Spring Security & JWT**: Stateless authentication and role-based access control (Admin vs. Customer).
*   **Automated Emailing & PDF Generation**: Automatically emails a beautifully generated PDF ticket upon successful booking (via `iText` and `JavaMailSender`).

---

## 🏗️ System Architecture

```mermaid
graph TD
    A[React / Vite Frontend] -->|REST API Requests| B[Spring Boot Backend]
    B -->|JWT Validation| C{Spring Security}
    C -->|Authorized| D[Services & Controllers]
    D -->|JPA / Hibernate| E[(PostgreSQL Database)]
    E -->|Stored Procedures| E
    E -->|Triggers & Audit Logs| E
```

---

## 🚀 Getting Started

### Prerequisites
*   [Java 17](https://www.oracle.com/java/technologies/javase/jdk17-archive-downloads.html)
*   [Node.js](https://nodejs.org/en/) (v16+)
*   [PostgreSQL](https://www.postgresql.org/) (Running on default port `5432`)

### 1. Database Setup
Create the initial PostgreSQL database. The application is configured to automatically run `schema.sql` and `data.sql` to build the tables and seed mock data on startup.
```bash
psql -U postgres -c "CREATE DATABASE cinebook_db;"
```

### 2. Backend Configuration
Navigate to `cinebook-api/src/main/resources/application.properties` and update your PostgreSQL credentials and Gmail App Password:
```properties
spring.datasource.username=YOUR_POSTGRES_USERNAME
spring.datasource.password=YOUR_POSTGRES_PASSWORD

# Set this environment variable in your terminal before running, or hardcode it for local testing
spring.mail.password=${MAIL_PASSWORD}
```

Start the Spring Boot backend:
```bash
cd cinebook-api
./gradlew bootRun
```
*The API will start on `http://localhost:8081`*

### 3. Frontend Configuration
Start the React frontend:
```bash
cd cinebook-ui
npm install
npm run dev
```
*The Frontend will start on `http://localhost:3003`*

---

## 📸 Screenshots

*(To be added: Add your UI screenshots here to showcase the beautiful dark mode, seat map, and admin dashboard)*

---

## 📜 Database Schema Summary
*   **Users**: Manages authentication and roles.
*   **Movies & Theatres**: Core catalog entities.
*   **Screens & Shows**: Maps a movie to a specific theatre screen at a specific date and time.
*   **Seats**: Physical seat definitions mapped to screens.
*   **Bookings & Payments**: Transactional tables tracking order status and amounts.
*   **Audit_Logs**: Append-only table maintained strictly by database triggers.

---

<div align="center">
  <b>Built for academic excellence and seamless user experience.</b>
</div>
