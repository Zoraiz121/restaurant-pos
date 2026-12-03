# Restaurant Ops — Restaurant Management & POS System

## Project Overview

Restaurant Ops is a multi-tenant restaurant management and Point of Sale (POS) application developed using Ruby on Rails.

The application enables restaurants to manage staff, menu categories, menu items, customer orders, payments and daily operational reports while maintaining role-based access control and restaurant-specific data isolation.

## Core Features

- Restaurant owner registration
- User authentication
- Role-Based Access Control (RBAC)
- Multi-tenant architecture
- Staff management
- Menu category management
- Menu item management
- Order creation
- Order lifecycle management
- Cash and card payment recording
- Daily operational reporting
- Automated testing

## Technology Stack

| Technology | Purpose |
|---|---|
| Ruby 3.4.13 | Programming language |
| Ruby on Rails 8.1.4.1 | Web application framework |
| PostgreSQL | Relational database |
| Devise | Authentication |
| Pundit | Authorization and policy scopes |
| Active Record | Object-relational mapping |
| ERB | Server-rendered HTML views |
| Minitest | Automated testing |
| Git and GitHub | Version control |

## Application Architecture

The application follows the Model-View-Controller (MVC) architecture.

### Models

Models handle:

- Database associations
- Data validations
- Custom business rules
- Restaurant-specific data consistency
- Permission membership checks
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
- Rendering and redirects
- Operational reporting

### Views

Views provide:

- Server-rendered HTML interfaces
- Forms and data presentation
- Reusable view partials
- Validation error messages
- User-facing operational workflows

### Policies

Pundit policies handle:

- Role-based authorization
- Permission checks
- Resource ownership checks
- Restaurant-specific policy scopes
- Direct and indirect tenant ownership

The application follows the DRY and Separation of Concerns principles.

## Role-Based Access Control

The application implements database-backed RBAC through the following relationships:

```text
User → Role → RolePermission → Permission
```

Three predefined roles are supported:

- Owner
- Manager
- Staff

### Role Permission Matrix

| Permission | Owner | Manager | Staff |
|---|---|---|---|
| Manage staff | Yes | No | No |
| Manage menu | Yes | Yes | No |
| Create orders | Yes | Yes | Yes |
| Update order status | Yes | Yes | Yes |
| Record payments | Yes | Yes | Yes |
| View reports | Yes | Yes | No |

Permissions are stored in the database rather than relying exclusively on hardcoded role names.

The User model provides reusable permission-checking functionality, while Pundit policies determine whether specific operations are authorized.

## Multi-Tenant Architecture

Restaurant Ops uses a shared PostgreSQL database with application-level tenant isolation.

Each restaurant maintains its own associated operational records.

Tenant isolation is implemented through:

- Restaurant-scoped database associations.
- Pundit authorization policies.
- Policy scopes and Active Record queries.
- Direct and indirect resource ownership checks.
- Server-side restaurant assignment.
- Custom model validations.

The application combines permission checks with restaurant ownership checks to restrict cross-restaurant access.

## Database Models

| Model | Responsibility |
|---|---|
| Restaurant | Restaurant information and tenant ownership |
| User | Authentication and restaurant membership |
| Role | User role definitions |
| Permission | Available application permissions |
| RolePermission | Role and permission mappings |
| MenuCategory | Restaurant-specific menu categories |
| MenuItem | Menu products, prices and availability |
| Order | Customer orders and order lifecycle |
| OrderItem | Individual items associated with orders |
| Payment | Payment records associated with orders |

## Business Rules

### Restaurant and Staff Management

- Restaurant owners can register their restaurants.
- Staff management requires the appropriate permission.
- Staff creation is associated with the authenticated user's restaurant.
- Restaurant ownership and authorization checks restrict cross-tenant operations.

### Menu Category Management

- Category names are required.
- Category names must be unique within a restaurant.
- Categories containing menu items cannot be deleted.

### Menu Item Management

- Menu item names are required.
- Prices must be present and non-negative.
- Menu items must have supported availability statuses.
- Menu items associated with order items cannot be deleted.

Supported availability statuses:

- Available
- Unavailable
- Temporarily unavailable

### Order Management

The application supports order creation and lifecycle management.

Supported order statuses:

- Pending
- Preparing
- Ready
- Completed
- Cancelled

Order-related business rules include restaurant ownership validation, status validation and order amount validation.

### Payment Management

The application supports recording cash and card payments against orders.

Payment functionality includes authorization, restaurant-specific access and associated record protection.

Orders containing associated payment records cannot be deleted through normal model destruction.

Payment recording does not require an external payment gateway.

### Daily Reporting

Authorized users can access restaurant-specific daily operational reports.

Reporting uses stored operational data and applies restaurant-specific filtering and authorization.

## Local Installation

The application is designed to run locally without requiring paid external services.

### Prerequisites

Ensure the following are installed:

- Ruby 3.4.13
- Bundler
- PostgreSQL
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/Zoraiz121/restaurant-pos.git
cd restaurant-pos
```

Repository access is required if the repository is private.

### 2. Checkout the Implementation Branch

```bash
git checkout feat/restaurant-owner-registration
```

### 3. Install Dependencies

```bash
bundle install
```

### 4. Configure PostgreSQL

Ensure PostgreSQL is installed and running.

Review the database configuration in:

```text
config/database.yml
```

Configure the database credentials according to the local PostgreSQL environment.

### 5. Prepare the Database

```bash
bin/rails db:prepare
```

### 6. Initialize Seed Data

```bash
bin/rails db:seed
```

The seed file initializes:

- 3 predefined roles.
- 6 predefined permissions.
- 14 role-permission mappings.

The seed implementation uses `find_or_create_by!` and `find_or_initialize_by` to avoid duplicate seed records during repeated execution.

### 7. Start the Application

```bash
bin/rails server
```

Open the following URL in a browser:

```text
http://localhost:3000
```

Register a restaurant owner to begin using the application.

## Automated Testing

The application uses Rails' built-in Minitest framework.

The project contains 20 test files across model, integration, policy and Action Cable testing

## Final Regression Testing Results

The final automated regression test suite was executed successfully.

| Metric | Result |
|---|---:|
| Test files | 20 |
| Tests executed | 181 |
| Assertions | 718 |
| Failures | 0 |
| Errors | 0 |
| Skipped tests | 0 |
| Test pass rate | 100% |

All executed automated tests passed successfully.
