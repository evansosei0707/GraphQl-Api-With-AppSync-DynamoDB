# Deployment Guide

This guide provides step-by-step instructions for deploying the serverless GraphQL API with AWS AppSync and DynamoDB using Terraform.

---

## Prerequisites

Before deploying, ensure you have:

1. **AWS Account** with appropriate permissions
2. **AWS CLI** installed and configured
3. **Terraform** installed (version >= 1.0)
4. **AWS Credentials** configured

### Configure AWS Credentials

```bash
aws configure
```

Enter your:
- AWS Access Key ID
- AWS Secret Access Key
- Default region (e.g., `us-east-1`)
- Default output format (e.g., `json`)

---

## Deployment Steps

### Step 1: Navigate to Terraform Directory

```bash
cd terraform
```

### Step 2: Initialize Terraform

Initialize Terraform and download required providers:

```bash
terraform init
```

Expected output:
```
Initializing the backend...
Initializing provider plugins...
Terraform has been successfully initialized!
```

### Step 3: Review the Deployment Plan

Preview the resources that will be created:

```bash
terraform plan
```

This will show:
- DynamoDB table
- AppSync GraphQL API
- IAM roles and policies
- AppSync data source
- AppSync resolvers

### Step 4: Deploy Infrastructure

Apply the Terraform configuration:

```bash
terraform apply
```

Type `yes` when prompted to confirm.

Deployment typically takes 1-2 minutes.

### Step 5: Retrieve Outputs

After successful deployment, Terraform will display:

```
Outputs:

api_id = "xxxxxxxxxxxxxxxxxxxxxxxxxx"
dynamodb_table_name = "graphql-todo-api-todos"
graphql_api_endpoint = "https://xxxxxxxxxxxxxxxxxxxxxxxxxx.appsync-api.us-east-1.amazonaws.com/graphql"
```

To view the API key (marked as sensitive):

```bash
terraform output -raw api_key
```

---

## Testing the API

### Option 1: AWS AppSync Console (Recommended)

1. Open the [AWS AppSync Console](https://console.aws.amazon.com/appsync)
2. Select your API (e.g., `graphql-todo-api`)
3. Click **Queries** in the left sidebar
4. The API key will be automatically selected

### Option 2: Using cURL

Get your API endpoint and key:

```bash
GRAPHQL_ENDPOINT=$(terraform output -raw graphql_api_endpoint)
API_KEY=$(terraform output -raw api_key)
```

---

## Example GraphQL Operations

### Create a Todo

```graphql
mutation {
  createTodo(title: "Learn AWS AppSync", completed: false) {
    id
    title
    completed
  }
}
```

**Expected Response:**
```json
{
  "data": {
    "createTodo": {
      "id": "01234567-89ab-cdef-0123-456789abcdef",
      "title": "Learn AWS AppSync",
      "completed": false
    }
  }
}
```

### Get All Todos

```graphql
query {
  getTodos {
    id
    title
    completed
  }
}
```

**Expected Response:**
```json
{
  "data": {
    "getTodos": [
      {
        "id": "01234567-89ab-cdef-0123-456789abcdef",
        "title": "Learn AWS AppSync",
        "completed": false
      }
    ]
  }
}
```

### Update a Todo

```graphql
mutation {
  updateTodo(id: "01234567-89ab-cdef-0123-456789abcdef", completed: true) {
    id
    title
    completed
  }
}
```

**Expected Response:**
```json
{
  "data": {
    "updateTodo": {
      "id": "01234567-89ab-cdef-0123-456789abcdef",
      "title": "Learn AWS AppSync",
      "completed": true
    }
  }
}
```

### Delete a Todo

```graphql
mutation {
  deleteTodo(id: "01234567-89ab-cdef-0123-456789abcdef") {
    id
    title
    completed
  }
}
```

**Expected Response:**
```json
{
  "data": {
    "deleteTodo": {
      "id": "01234567-89ab-cdef-0123-456789abcdef",
      "title": "Learn AWS AppSync",
      "completed": true
    }
  }
}
```

---

## Testing with cURL

### Create Todo

```bash
curl -X POST "$GRAPHQL_ENDPOINT" \
  -H "Content-Type: application/json" \
  -H "x-api-key: $API_KEY" \
  -d '{
    "query": "mutation { createTodo(title: \"Build GraphQL API\", completed: false) { id title completed } }"
  }'
```

### Get Todos

```bash
curl -X POST "$GRAPHQL_ENDPOINT" \
  -H "Content-Type: application/json" \
  -H "x-api-key: $API_KEY" \
  -d '{
    "query": "query { getTodos { id title completed } }"
  }'
```

---

## Verify DynamoDB Data

Check the DynamoDB table directly:

```bash
aws dynamodb scan --table-name graphql-todo-api-todos
```

---

## Cleanup

To destroy all resources and avoid ongoing charges:

```bash
terraform destroy
```

Type `yes` when prompted.

This will remove:
- AppSync GraphQL API
- DynamoDB table
- IAM roles and policies
- All associated resources

---

## Troubleshooting

### Issue: API Key Expired

**Solution:** Update `api_key_expiration_days` in `variables.tf` and run:
```bash
terraform apply
```

### Issue: Permission Denied

**Solution:** Ensure your AWS credentials have permissions for:
- AppSync
- DynamoDB
- IAM

### Issue: Resolver Errors

**Solution:** Check CloudWatch Logs:
1. Go to AWS AppSync Console
2. Select your API
3. Click **Logs** in the left sidebar
4. Review resolver execution logs

---

## Next Steps

- **Add Subscriptions**: Implement real-time updates
- **Enhance Authentication**: Switch to AWS Cognito or IAM
- **Add Pagination**: Implement cursor-based pagination for `getTodos`
- **Add Filtering**: Add query parameters for filtering todos
- **CI/CD**: Set up automated deployments with GitHub Actions or AWS CodePipeline

---

## Resources

- [AWS AppSync Documentation](https://docs.aws.amazon.com/appsync/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [VTL Resolver Mapping Templates](https://docs.aws.amazon.com/appsync/latest/devguide/resolver-mapping-template-reference.html)
- [DynamoDB Best Practices](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/best-practices.html)
