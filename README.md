# Hotel Management Database System

A relational database project designed to support the core operations of a hotel management system.  
The database enables efficient management of guests, reservations, rooms, services, employees, and billing.

This project demonstrates practical knowledge of relational database design, normalization, and advanced SQL features such as views, user-defined functions, stored procedures, and triggers.

---

## Database Overview

The system models real-world hotel operations including:

- Guest reservations
- Room availability management
- Additional hotel services
- Employee service tracking
- Automated billing

The database ensures data consistency through relational constraints and supports automated processes using SQL Server database objects.

---

## Database Schema

The system consists of **8 relational tables**:

- Guests
- Employees
- Rooms
- Services
- Reservations
- Reservation_Services
- Bills
- (junction/relationship tables where necessary)

The schema was designed using:

- Conceptual model (ER model)
- Logical model
- Physical implementation in SQL Server

---

## Database Objects

### Views
Used to simplify data access and reporting.

- **Active Reservations View** – Displays active reservations with guest and room information.
- **Guest Spending View** – Shows total spending per guest including services.

---

### User Defined Functions

The system includes **three different types of SQL functions**:

- **Scalar Function**  
  Calculates the number of nights for a reservation.

- **Inline Table-Valued Function**  
  Returns all reservations for a specific guest.

- **Multi-statement Table-Valued Function**  
  Returns monthly room occupancy statistics.

---

### Stored Procedures

Three stored procedures are implemented:

1. **Add Reservation**  
   Inserts a new reservation into the system.

2. **Calculate Revenue**  
   Returns total hotel revenue for a selected time period.

3. **Cancel Reservation**  
   Cancels a reservation and automatically frees the assigned room using a transactional block.

---

### Triggers

Two triggers automate database behavior:

- **Reservation Insert Trigger**  
  Automatically tracks reservation changes.

- **Room Status Trigger**  
  Updates room availability when reservations are modified or deleted.

---

## Technologies Used

- **MS SQL Server**
- **SQL (T-SQL)**
- SQL Server Management Studio (SSMS)

---

## Key Concepts Demonstrated

- Relational database design
- Data normalization
- Primary and foreign keys
- Views for simplified data access
- User-defined functions
- Stored procedures
- Triggers for automated database logic
- Transaction handling

---

## Future Improvements

Possible future improvements include:

- Integration with a web application for online booking
- Payment system integration
- Real-time room availability dashboard
- API integration with backend systems

---

## Author

**Veljko Jakovljević**

- GitHub: https://github.com/Veljkoo2001
- LinkedIn: https://www.linkedin.com/in/veljko-jakovljevic/