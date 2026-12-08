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

### Dynamic Permission Assignment

Permissions are associated with roles rather than being assigned individually to every user.

When an authorized Owner changes a staff member's role, the user's permissions automatically reflect the permissions associated with the newly assigned role.

For example:

- Promoting Staff to Manager grants menu management and reporting permissions.
- Demoting Manager to Staff removes menu management and reporting permissions.
- Existing user accounts do not need to be recreated when their roles change.

The Owner role cannot be assigned through the staff role management interface.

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
- Restaurant-scoped staff account lookups.
- Restaurant-scoped menu item validation during order creation.

The application combines permission checks with restaurant ownership checks to restrict cross-restaurant access.

For example, a restaurant Owner cannot manage staff accounts, menu items, orders or payments belonging to another restaurant.

Menu items are indirectly associated with restaurants through their menu categories.

```text
Restaurant → MenuCategory → MenuItem
```

Orders and staff accounts are directly associated with their respective restaurants.

```text
Restaurant → User
Restaurant → Order
```

## Database Models

| Model | Responsibility |
|---|---|
| Restaurant | Restaurant information and tenant ownership |
| User | Authentication, restaurant membership and account status |
| Role | User role definitions |
| Permission | Available application permissions |
| RolePermission | Role and permission mappings |
| MenuCategory | Restaurant-specific menu categories |
| MenuItem | Menu products, prices and availability |
| Order | Customer orders, amount calculations and order lifecycle |
| OrderItem | Individual order items and historical price snapshots |
| Payment | Payment records associated with orders |

### Account Status

The users table includes an `active` boolean column.

| Attribute | Type | Default | Nullable |
|---|---|---|---|
| active | Boolean | true | No |

This attribute determines whether a user account is eligible for authentication.

Deactivating an account does not delete the user or their associated operational records.

## Business Rules

### Restaurant Registration

- Restaurant owners can register their restaurants.
- The Owner role is assigned on the server.
- Users cannot select their own registration role.
- Restaurant and Owner account creation are performed within a database transaction.
- If either record fails validation during creation, the transaction is rolled back.

### Staff Account Management

Authorized Owners can:

- Create staff accounts.
- View restaurant-specific staff members.
- Promote Staff members to Managers.
- Demote Managers to Staff members.
- Deactivate staff accounts.
- Reactivate staff accounts.

Staff management requires the `manage_staff` permission.

Staff creation and account management are restricted to the authenticated user's restaurant.

### Owner Account Protection

The application protects Owner accounts from unauthorized modifications through the staff management module.

- Owner accounts cannot be promoted or demoted through staff management.
- Owner accounts cannot be deactivated through staff management.
- The Owner role cannot be assigned to Managers or Staff through staff management.
- Managers and Staff cannot manage other staff accounts under the predefined permission configuration.
- Cross-restaurant staff account operations are restricted.

These restrictions are enforced through server-side authorization rather than relying exclusively on frontend action visibility.

### Account Deactivation and Reactivation

The application uses account deactivation instead of permanently deleting staff accounts.

When an account is deactivated:

- The account's active status is set to false.
- New authentication attempts are rejected.
- Existing authenticated sessions are rejected on subsequent protected requests.
- The user receives an account deactivation message when attempting to sign in.
- Existing orders and payment records remain associated with the user.

When an account is reactivated:

- The account's active status is set to true.
- The user becomes eligible to authenticate again.
- Existing account information and role assignments are preserved.

Devise authentication is extended through the `active_for_authentication?` and `inactive_message` methods.

### Menu Category Management

- Category names are required.
- Category names must be unique within a restaurant.
- Categories containing menu items cannot be deleted through normal model destruction.
- Menu category management requires the appropriate permission.
- Cross-restaurant category access is restricted.

### Menu Item Management

- Menu item names are required.
- Prices must be present and non-negative.
- Menu items must have supported availability statuses.
- Menu items associated with order items cannot be deleted through normal model destruction.
- Menu items belong to restaurant-specific menu categories.
- Menu item management requires the appropriate permission.

Supported availability statuses:

- Available
- Unavailable
- Temporarily unavailable

### Menu Item Availability During Order Creation

The order creation interface displays menu items belonging to the authenticated user's restaurant, including unavailable and temporarily unavailable items.

The interface provides:

- Menu item names.
- Menu categories.
- Item prices.
- Availability statuses.
- Quantity inputs for available items.
- Disabled quantity inputs for unavailable and temporarily unavailable items.

Unavailable items are excluded from the normal order form submission.

The backend independently validates menu item availability and restaurant ownership during order creation.

Manipulated requests containing unavailable, temporarily unavailable or cross-restaurant menu items are rejected.

### Order Management

The application supports order creation and lifecycle management.

Order-related business rules include:

- An order must contain at least one selected menu item.
- Menu items must belong to the order's restaurant.
- Selected menu items must be available when validated during order creation.
- Quantities must be valid positive integers within the supported integer range.
- Item prices are retrieved from the database.
- Line totals and order totals are calculated on the server.
- Order totals must remain within the supported monetary limit.
- Newly created orders have a pending status.
- Invalid order creation requests are rejected.

Order creation is implemented through the `create_with_items!` method in the Order model.

### Transaction Management

Order creation is performed within a database transaction.

The application validates selected menu items, calculates totals, builds associated order items and saves the order as a single operation.

If validation or persistence fails, the transaction is rolled back to prevent partially saved orders.

### Historical Order Item Snapshots

Order items preserve the following information at the time of order creation:

- Menu item reference.
- Item name.
- Unit price.
- Quantity.
- Line total.

The line total is calculated using:

```text
Line Total = Unit Price × Quantity
```

The total order amount is calculated using:

```text
Order Total = Sum of All Line Totals
```

Subsequent changes to menu item names or prices do not alter the corresponding snapshot values stored in existing order items.

### Order Lifecycle Management

Supported order statuses:

- Pending
- Preparing
- Ready
- Completed
- Cancelled

The application defines permitted status transitions using a state transition mapping in the Order model.

```text
Pending → Preparing → Ready → Completed
   |
   └──→ Cancelled
```

| Current Status | Allowed Next Status |
|---|---|
| Pending | Preparing, Cancelled |
| Preparing | Ready |
| Ready | Completed |
| Completed | None |
| Cancelled | None |

Completed and cancelled orders are terminal states.

The order status update controller checks the permitted transitions before updating an order's status.

### Payment Management

The application supports recording cash and card payments against orders.

Payment-related business rules include:

- Payment recording requires the appropriate permission.
- Payments are restricted to restaurant-specific orders.
- Only completed orders can receive payments.
- An order cannot receive another completed payment if a completed payment has already been recorded.
- Payment records remain associated with their respective orders and users.
- Orders containing associated payment records cannot be deleted through normal model destruction.

The payment recording workflow uses database row locking through `with_lock` to serialize payment recording attempts against the same order.

Payment recording does not require an external payment gateway.

### Daily Reporting

Authorized users can access restaurant-specific daily operational reports.

Reporting uses stored operational data and applies restaurant-specific filtering and authorization.

Reporting access is available to Owners and Managers under the predefined permission configuration.

## Frontend Architecture

The application uses server-rendered ERB views and modular CSS stylesheets to provide a modern and consistent user interface.

Frontend improvements include:

- Updated application layout.
- Redesigned sign-in page.
- Redesigned restaurant registration page.
- Updated password recovery and password reset pages.
- Reusable branding components.
- Consistent buttons, forms and tables.
- Role and status badges.
- Updated staff management interface.
- Staff role and account management forms.
- Updated menu category and menu item listing pages.
- Updated order listing and creation pages.
- Availability indicators and disabled quantity inputs.
- Improved validation error presentation.

### Stylesheet Structure

The frontend stylesheets are organized within:

```text
app/assets/stylesheets/
├── application.css
├── tokens.css
├── base.css
├── components.css
└── auth.css
```

| Stylesheet | Responsibility |
|---|---|
| application.css | Main stylesheet entry point |
| tokens.css | Shared design tokens and CSS variables |
| base.css | Global and foundational styling |
| components.css | Reusable interface component styling |
| auth.css | Authentication page styling |

This modular structure separates foundational styling, shared design values, reusable components and authentication-specific styling.

### Reusable View Components

Reusable frontend elements include:

- Application layout.
- Shared branding partial.
- Authentication error messages.
- Buttons and form controls.
- Data tables.
- Role and status badges.
- Empty-state presentations.

Application helpers provide reusable badge styling logic for roles and operational statuses.

Frontend visibility and disabled form controls improve usability, while server-side policies and model validations remain responsible for authorization and business rule enforcement.

## Project Directory Structure

```text
restaurant-pos/
├── app/
│   ├── assets/
│   │   └── stylesheets/
│   ├── controllers/
│   ├── helpers/
│   ├── models/
│   ├── policies/
│   └── views/
├── config/
│   ├── locales/
│   ├── database.yml
│   └── routes.rb
├── db/
│   ├── migrate/
│   ├── schema.rb
│   └── seeds.rb
├── test/
│   ├── channels/
│   ├── fixtures/
│   ├── integration/
│   ├── models/
│   └── policies/
├── Gemfile
├── Gemfile.lock
└── README.md
```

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

### 2. Checkout the Main Branch

```bash
git switch main
```

Retrieve the latest implementation:

```bash
git pull --ff-only origin main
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

For an existing installation, apply pending database migrations:

```bash
bin/rails db:migrate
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

The project contains 22 identified test files across model, integration, policy and Action Cable testing.

### Testing Categories

| Testing Category | Purpose |
|---|---|
| Model testing | Verify associations, validations and business rules |
| Integration testing | Verify HTTP requests, authentication, authorization and operational workflows |
| Policy testing | Verify permissions, authorization rules and tenant isolation |
| Action Cable testing | Verify the existing connection test coverage |
| Regression testing | Verify that existing functionality remains operational after changes |

### Test Coverage

Automated tests cover:

- Model associations and validations.
- Restaurant-specific data isolation.
- Role-based authorization.
- Menu category management.
- Menu item management.
- Menu item availability validation.
- Order creation.
- Invalid order rejection.
- Order lifecycle transitions.
- Payment recording.
- Daily operational reporting.
- Staff role promotion and demotion.
- Automatic permission changes.
- Staff account deactivation and reactivation.
- Owner account protection.
- Cross-restaurant staff access restrictions.
- Rejection of unauthorized role assignments.
- Deactivated account authentication restrictions.
- Existing session restrictions after account deactivation.
- Historical record preservation.
- Authentication page rendering.
- Order form availability indicators and disabled inputs.

### Test Fixtures

Test fixtures provide predefined database records for automated testing.

Fixtures support repeatable testing of:

- Restaurants.
- Users.
- Roles.
- Permissions.
- Role-permission mappings.
- Menu categories.
- Menu items.
- Orders.
- Order items.
- Payments.

Test fixtures allow the application to verify expected behavior using controlled test data without modifying development database records.

### Running Automated Tests

Prepare the test database and execute the automated test suite:

```bash
bin/rails db:test:prepare test
```

Run the complete test command, including the system test target:

```bash
bin/rails db:test:prepare test test:system
```

Run staff management integration tests independently:

```bash
bin/rails test test/integration/staff_management_test.rb
```

Run order creation integration tests independently:

```bash
bin/rails test test/integration/orders_flow_test.rb
```

Run authentication page integration tests independently:

```bash
bin/rails test test/integration/auth_pages_test.rb
```

## Regression Testing Results

The latest recorded feature branch regression test suite was executed successfully before merging the Staff Account Management and frontend improvements into the main branch.

### Testing Results Comparison

| Metric | Previous Results | Latest Recorded Results |
|---|---:|---:|
| Test files | 20 | 22 |
| Tests executed | 181 | 219 |
| Assertions | 718 | 882 |
| Failures | 0 | 0 |
| Errors | 0 | 0 |
| Skipped tests | 0 | 0 |
| Test pass rate | 100% | 100% |

### Staff Account Management Testing

| Metric | Result |
|---|---:|
| Tests executed | 33 |
| Assertions | 121 |
| Failures | 0 |
| Errors | 0 |
| Skipped tests | 0 |

All executed automated tests passed successfully in the recorded feature branch test run.

Post-merge regression testing should be performed on the latest main branch to confirm the integrated application remains operational.

### Manual Browser Testing

Manual browser verification was performed for the Staff Account Management workflow.

The verified scenarios included:

- Owner authentication.
- Staff management page access.
- Staff role management.
- Staff promotion to Manager.
- Manager permission access.
- Manager demotion to Staff.
- Restricted menu management access after demotion.
- Staff account deactivation.
- Authentication rejection for deactivated accounts.
- Staff account reactivation.
- Successful authentication after reactivation.
- Owner account protection.

Dedicated automated browser system tests are not currently implemented. The system test target executed zero browser tests during the latest recorded test run.

## Security and Data Integrity

The application implements multiple layers of security and data integrity protection:

| Mechanism | Purpose |
|---|---|
| Devise authentication | Restrict access to authenticated users |
| Account status checks | Prevent deactivated accounts from accessing protected functionality |
| Pundit authorization | Restrict operations according to permissions |
| Policy scopes | Restrict accessible database records |
| Strong parameters | Restrict permitted request attributes |
| Restaurant-scoped queries | Prevent unauthorized cross-tenant record access |
| Model validations | Enforce data consistency and business rules |
| Database transactions | Prevent partially completed operations |
| Database row locking | Protect the payment recording workflow against concurrent attempts |
| Server-side price calculation | Prevent reliance on user-submitted prices |
| Historical snapshots | Preserve order item information |
| Association deletion restrictions | Protect dependent operational records |
| Owner account protection | Prevent restricted Owner account modifications |
| CSRF protection | Protect against cross-site request forgery |

Frontend restrictions are not treated as a replacement for backend security.

All sensitive operational requests must satisfy the applicable authentication, authorization and business rule requirements.

## Current Limitations

The application currently focuses on core restaurant operations and POS functionality.

The following features and improvements remain outside the current implementation scope:

- External payment gateway integration.
- Permanent staff account deletion through the staff management interface.
- Custom role and permission management interfaces.
- Inventory and stock management.
- Restaurant table and reservation management.
- Customer-facing ordering portal.
- Historical daily report snapshots.
- Dedicated automated browser system testing.
- Comprehensive audit logs for staff role and account status changes.
- Advanced reporting and analytics.
- Additional concurrency protection for order status and menu availability changes.
- Model-level enforcement of every order status transition independently of the controller.

Daily reports use stored operational data and current record statuses rather than immutable historical reporting snapshots.

## Future Improvements

Potential future enhancements include:

- Inventory management.
- Table management and reservations.
- Kitchen display system.
- Customer-facing order placement.
- Receipt and invoice generation.
- Advanced reporting and data visualization.
- Custom roles and permissions.
- Staff activity and audit logs.
- Automated browser system tests.
- Additional database-level integrity constraints.
- Improved concurrency handling.
- Further frontend consistency and accessibility improvements.
- Production deployment and monitoring.

## Project Development Status

The core restaurant management and POS functionality has been implemented.

Staff Account Management, menu item availability improvements and the modern frontend implementation have been merged into the main branch.

The application continues to follow an incremental development approach, with further frontend refinement, code review and automated testing planned.

## Repository

GitHub repository:

https://github.com/Zoraiz121/restaurant-pos

Primary implementation branch:

```text
main
```

## Last Updated

December 7, 2026
