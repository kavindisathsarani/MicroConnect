# Smart Service Registry System

A Spring Cloud microservices project with **Eureka Server**, **API Gateway**, and **Product Service** backed by PostgreSQL.

All external API traffic goes through the API Gateway on port **8080**. The Product Service is not intended to be called directly.

## Architecture

```
Client (Postman)
       |
       v
+------------------+     +------------------+
|   API Gateway    |---->|  Eureka Server   |
|   (port 8080)    |     |   (port 8761)    |
+--------+---------+     +------------------+
         |
         | lb://PRODUCT-SERVICE
         v
+------------------+     +------------------+
|  Product Service |---->|   PostgreSQL     |
|   (port 8081)    |     |    (demo_db)     |
+------------------+     +------------------+
```

## Project Structure

```
smart-service-registry-system/
├── pom.xml                          # Parent Maven POM
├── eureka-server/                   # Service registry (8761)
├── api-gateway/                     # Spring Cloud Gateway (8080)
├── product-service/                 # REST + JPA microservice (8081)
├── sql/
│   └── init.sql                     # Database table script
└── README.md
```

## Prerequisites

- Java 17+
- Maven 3.8+
- PostgreSQL (database `demo_db` already created)
- Postman (for API testing)

## Database Setup

The database `demo_db` should already exist. Create the `products` table by running:

```bash
psql -U postgres -d demo_db -f sql/init.sql
```

Or run this SQL in pgAdmin / psql:

```sql
CREATE TABLE IF NOT EXISTS products (
    id    BIGSERIAL PRIMARY KEY,
    name  VARCHAR(255) NOT NULL,
    price DOUBLE PRECISION NOT NULL
);
```

> **Note:** JPA is configured with `ddl-auto: update`, so Hibernate can also create/update the table automatically on startup.

### Database credentials (configured in `product-service`)

| Setting  | Value                                      |
|----------|--------------------------------------------|
| URL      | `jdbc:postgresql://localhost:5432/demo_db` |
| Username | `postgres`                                 |
| Password | `Your_password`                            |

Update `product-service/src/main/resources/application.yml` if your credentials differ.

## Build the Project

From the project root:

```bash
mvn clean install
```

## Run Order

Start services in this order:

### 1. Eureka Server (port 8761)

```bash
cd eureka-server
mvn spring-boot:run
```

Dashboard: [http://localhost:8761](http://localhost:8761)

### 2. Product Service (port 8081)

```bash
cd product-service
mvn spring-boot:run
```

### 3. API Gateway (port 8080)

```bash
cd api-gateway
mvn spring-boot:run
```

Wait until all three services show **UP** in the Eureka dashboard.

## REST APIs (via API Gateway only)

Base URL: `http://localhost:8080`

### POST — Save a product

- **URL:** `http://localhost:8080/products`
- **Method:** `POST`
- **Headers:** `Content-Type: application/json`
- **Body:**

```json
{
  "name": "Laptop",
  "price": 999.99
}
```

**Expected response:** `201 Created` with the saved product (including generated `id`).

### GET — List all products

- **URL:** `http://localhost:8080/products`
- **Method:** `GET`

**Expected response:** `200 OK` with a JSON array of products.

## Postman Quick Test

1. **POST** `http://localhost:8080/products`
   - Body → raw → JSON:
     ```json
     { "name": "Keyboard", "price": 79.50 }
     ```
2. **GET** `http://localhost:8080/products`
   - Confirm the product appears in the list.

## Eureka Verification

Open [http://localhost:8761](http://localhost:8761) and confirm these applications are registered and **UP**:

| Application     | Port |
|-----------------|------|
| API-GATEWAY     | 8080 |
| PRODUCT-SERVICE | 8081 |

## Service Configuration Summary

| Service         | `spring.application.name` | Port |
|-----------------|---------------------------|------|
| Eureka Server   | `eureka-server`           | 8761 |
| API Gateway     | `api-gateway`             | 8080 |
| Product Service | `PRODUCT-SERVICE`         | 8081 |

Gateway route:

```yaml
- id: product-service-route
  uri: lb://PRODUCT-SERVICE
  predicates:
    - Path=/products/**
```

## Common Errors and Fixes

| Error | Cause | Fix |
|-------|-------|-----|
| `Connection refused` on port 8761 | Eureka not running | Start Eureka Server first |
| `503 Service Unavailable` from Gateway | Product Service not registered | Start Product Service and wait for Eureka registration |
| `UnknownHostException: PRODUCT-SERVICE` | Eureka client not connected | Check `eureka.client.service-url.defaultZone` in all services |
| PostgreSQL connection failed | Wrong credentials or DB not running | Verify PostgreSQL is running and `application.yml` credentials match |
| `password authentication failed` | Incorrect password | Update password in `product-service/application.yml` |
| Direct call to `localhost:8081` works but Gateway fails | Gateway started before Product Service | Restart Gateway or wait for service discovery refresh |
| Table does not exist | SQL not run and `ddl-auto` disabled | Run `sql/init.sql` or keep `ddl-auto: update` |
| Eureka shows `host.docker.internal` | Windows/Docker Desktop hostname resolution | Set `eureka.instance.hostname: localhost` and `prefer-ip-address: false` (already configured) |
| Red "EMERGENCY" renewal warning | Few services running vs. Eureka threshold | Safe to ignore locally, or use `renewal-percent-threshold: 0.49` on Eureka Server |

## Technology Stack

- Spring Boot 3.2.5
- Spring Cloud 2023.0.1
- Netflix Eureka (Service Discovery)
- Spring Cloud Gateway
- Spring Data JPA
- PostgreSQL

