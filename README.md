# Restaurant Ops — Restaurant Management & POS System

## Project Overview

Restaurant Ops is a multi-tenant restaurant management and Point of Sale (POS) application developed using Ruby on Rails.

The application enables restaurants to manage staff accounts, menu categories, menu items, customer orders, payments and daily operational reports while maintaining role-based access control and restaurant-specific data isolation.

The application provides a modern, server-rendered user interface with reusable frontend components and modular CSS architecture.

## Core Features

- Restaurant owner registration
- User authentication and password recovery
- Role-Based Access Control (RBAC)
- Multi-tenant architecture
- Staff account creation and management
- Staff role promotion and demotion
- Staff account deactivation and reactivation
- Owner account protection
- Menu category management
- Menu item management
- Menu item availability management
- Order creation
- Order lifecycle management
- Historical order item price preservation
- Cash and card payment recording
- Daily operational reporting
- Modern user interface
- Reusable frontend components
- Automated testing

## Technology Stack

| Technology | Purpose |
|---|---|
| Ruby 3.4.13 | Programming language |
| Ruby on Rails 8.1.4.1 | Web application framework |
| PostgreSQL | Relational database |
| Devise | Authentication and account access |
| Pundit | Authorization and policy scopes |
| Active Record | Object-relational mapping |
| HTML5 | Web page structure |
| CSS3 | Styling and frontend design |
| ERB | Server-rendered HTML views |
| Hotwire / Turbo | Enhanced navigation and form interactions |
| Minitest | Automated testing |
| Git and GitHub | Version control |
| GitHub Actions | Continuous integration |

## Application Architecture

The application follows the Model-View-Controller (MVC) architecture.

### Models

Models handle:

- Database associations
- Data validations
- Custom business rules
- Restaurant-specific data consistency
- Permission membership checks
- Account activation and authentication eligibility
- Order creation and transaction management
- Order amount calculations
- Historical order item snapshots
- Order lifecycle transition definitions
- Association-level deletion restrictions

### Controllers

Controllers handle:

- HTTP requests and responses
- Authentication callbacks
- Authorization calls
- Policy scopes
- CRUD operations
- Strong parameters
- Restaurant-specific record creation
- Staff role updates
- Staff account activation and deactivation
- Order status updates
- Rendering and redirects
- Operational reporting

### Views

Views provide:

- Server-rendered HTML interfaces
- Forms and data presentation
- Reusable view partials
- Validation error messages
- Role and status indicators
- Authorization-aware action visibility
- Menu item availability indicators
- Disabled inputs for unavailable menu items
- User-facing operational workflows

### Policies

Pundit policies handle:

- Role-based authorization
- Permission checks
- Resource ownership checks
- Restaurant-specific policy scopes
- Direct and indirect tenant ownership
- Staff account management authorization
- Owner account protection

### Helpers

Application helpers provide reusable presentation logic, including:

- Role-specific badge classes
- Status-specific badge classes
- Default styling for unrecognized roles and statuses
