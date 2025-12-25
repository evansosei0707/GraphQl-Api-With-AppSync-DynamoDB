
## 3. Final `README.md` (Terraform-First, Backend-Only)

Below is a **clean, production-grade README.md** written exactly for your stated goals.
You can copy this **as-is** and give it to your VS Code AI agent.

---

```md
# Project 7: Serverless GraphQL API with AWS AppSync & DynamoDB (Terraform)

## Overview

This project provisions a **fully serverless GraphQL backend** using **AWS AppSync** and **Amazon DynamoDB**, deployed entirely with **Terraform**.

The goal of this project is to understand:

- How AWS AppSync works internally
- How GraphQL schemas map to DynamoDB operations
- How resolvers (VTL) connect GraphQL fields to data sources
- How AppSync, DynamoDB, and IAM integrate without Lambda
- How to manage AppSync infrastructure as code

⚠️ This project intentionally **does not include a frontend**. All testing is done using the AppSync GraphQL Explorer.

---

## Architecture

```

GraphQL Client (AppSync Explorer)
↓
AWS AppSync
↓
VTL Resolvers
↓
DynamoDB Table

````

---

## AWS Services Used

- **AWS AppSync**
  - Managed GraphQL API
  - Handles queries, mutations, and authentication

- **Amazon DynamoDB**
  - Serverless NoSQL datastore
  - On-demand billing mode

- **AWS IAM**
  - Grants AppSync permission to access DynamoDB

- **Terraform**
  - Infrastructure as Code (IaC)
  - Manages all AWS resources

---

## GraphQL Data Model

### Todo Type

```graphql
type Todo {
  id: ID!
  title: String!
  completed: Boolean!
}
````

### Operations

* **Queries**

  * `getTodos`

* **Mutations**

  * `createTodo`
  * `updateTodo`
  * `deleteTodo`

---

## Project Structure

```
.
├── terraform/
│   ├── main.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── outputs.tf
│
├── appsync/
│   ├── schema.graphql
│   ├── resolvers/
│   │   ├── Query.getTodos.req.vtl
│   │   ├── Query.getTodos.res.vtl
│   │   ├── Mutation.createTodo.req.vtl
│   │   ├── Mutation.createTodo.res.vtl
│   │   ├── Mutation.updateTodo.req.vtl
│   │   ├── Mutation.deleteTodo.req.vtl
│
└── README.md
```

---

## Step-by-Step Deployment Guide

### Step 1: Configure Terraform Provider

* Configure AWS provider
* Set region
* Use local backend (no remote state required for this project)

---

### Step 2: Create DynamoDB Table

Terraform provisions a `Todos` table with:

* Partition Key: `id` (String)
* Billing Mode: `PAY_PER_REQUEST`

This table stores all todo items.

---

### Step 3: Create AppSync GraphQL API

Terraform provisions:

* AppSync GraphQL API
* Authentication mode: **API Key**
* API key expiration defined explicitly

---

### Step 4: Attach GraphQL Schema

* The schema is defined in `schema.graphql`
* Terraform uploads the schema to AppSync
* Schema defines types, queries, and mutations

---

### Step 5: Create IAM Role for AppSync

* IAM role assumed by AppSync
* Grants permissions:

  * `dynamodb:GetItem`
  * `dynamodb:PutItem`
  * `dynamodb:UpdateItem`
  * `dynamodb:DeleteItem`
  * `dynamodb:Scan`

---

### Step 6: Configure DynamoDB as a Data Source

* AppSync DynamoDB data source
* Linked to the `Todos` table
* Uses the IAM role created earlier

---

### Step 7: Create Resolvers (VTL)

Resolvers map GraphQL operations to DynamoDB actions.

Examples:

* `getTodos` → `Scan`
* `createTodo` → `PutItem`
* `updateTodo` → `UpdateItem`
* `deleteTodo` → `DeleteItem`

Resolvers are defined using VTL templates stored as files and referenced by Terraform.

---

### Step 8: Deploy Infrastructure

From the `terraform/` directory:

```bash
terraform init
terraform plan
terraform apply
```

---

## Testing the API

1. Open **AWS AppSync Console**
2. Select the created API
3. Open **GraphQL Explorer**
4. Use the API key for authentication
5. Run mutations and queries

Example mutation:

```graphql
mutation {
  createTodo(title: "Learn AppSync", completed: false) {
    id
    title
    completed
  }
}
```

Example query:

```graphql
query {
  getTodos {
    id
    title
    completed
  }
}
```

---

## Key Learning Outcomes

* Understanding GraphQL schemas as infrastructure
* Writing VTL resolvers for DynamoDB
* Managing AppSync with Terraform
* IAM role-based service permissions
* Serverless backend design without Lambda

---

## Future Enhancements (Optional)

* Add **Subscriptions** for real-time updates
* Switch auth to **AWS IAM** or **Cognito**
* Introduce **single-table design patterns**
* Add CI/CD for Terraform deployments

---

## Conclusion

This project demonstrates how to build a **clean, scalable, serverless GraphQL backend** using AWS-native services and Terraform, focusing purely on backend architecture and service integration.

