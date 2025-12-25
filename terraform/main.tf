# ========================================
# DynamoDB Table
# ========================================

resource "aws_dynamodb_table" "todos" {
  name         = "${var.project_name}-todos"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Name = "${var.project_name}-todos-table"
  }
}

# ========================================
# AppSync GraphQL API
# ========================================

resource "aws_appsync_graphql_api" "todo_api" {
  name                = "${var.project_name}-api"
  authentication_type = "API_KEY"

  schema = file("${path.module}/../appsync/schema.graphql")

  tags = {
    Name = "${var.project_name}-graphql-api"
  }
}

# ========================================
# AppSync API Key
# ========================================

resource "aws_appsync_api_key" "api_key" {
  api_id  = aws_appsync_graphql_api.todo_api.id
  expires = timeadd(timestamp(), "${var.api_key_expiration_days * 24}h")

  description = "API Key for ${var.project_name}"
}

# ========================================
# IAM Role for AppSync
# ========================================

resource "aws_iam_role" "appsync_dynamodb_role" {
  name = "${var.project_name}-appsync-dynamodb-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "appsync.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-appsync-role"
  }
}

# ========================================
# IAM Policy for DynamoDB Access
# ========================================

resource "aws_iam_role_policy" "appsync_dynamodb_policy" {
  name = "${var.project_name}-appsync-dynamodb-policy"
  role = aws_iam_role.appsync_dynamodb_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
          "dynamodb:Scan",
          "dynamodb:Query"
        ]
        Resource = aws_dynamodb_table.todos.arn
      }
    ]
  })
}

# ========================================
# AppSync Data Source (DynamoDB)
# ========================================

resource "aws_appsync_datasource" "todos_table" {
  api_id           = aws_appsync_graphql_api.todo_api.id
  name             = "TodosDataSource"
  type             = "AMAZON_DYNAMODB"
  service_role_arn = aws_iam_role.appsync_dynamodb_role.arn

  dynamodb_config {
    table_name = aws_dynamodb_table.todos.name
  }
}

# ========================================
# AppSync Resolvers
# ========================================

# Query: getTodos
resource "aws_appsync_resolver" "get_todos" {
  api_id      = aws_appsync_graphql_api.todo_api.id
  type        = "Query"
  field       = "getTodos"
  data_source = aws_appsync_datasource.todos_table.name

  request_template  = file("${path.module}/../appsync/resolvers/Query.getTodos.req.vtl")
  response_template = file("${path.module}/../appsync/resolvers/Query.getTodos.res.vtl")
}

# Mutation: createTodo
resource "aws_appsync_resolver" "create_todo" {
  api_id      = aws_appsync_graphql_api.todo_api.id
  type        = "Mutation"
  field       = "createTodo"
  data_source = aws_appsync_datasource.todos_table.name

  request_template  = file("${path.module}/../appsync/resolvers/Mutation.createTodo.req.vtl")
  response_template = file("${path.module}/../appsync/resolvers/Mutation.createTodo.res.vtl")
}

# Mutation: updateTodo
resource "aws_appsync_resolver" "update_todo" {
  api_id      = aws_appsync_graphql_api.todo_api.id
  type        = "Mutation"
  field       = "updateTodo"
  data_source = aws_appsync_datasource.todos_table.name

  request_template  = file("${path.module}/../appsync/resolvers/Mutation.updateTodo.req.vtl")
  response_template = file("${path.module}/../appsync/resolvers/Mutation.updateTodo.res.vtl")
}

# Mutation: deleteTodo
resource "aws_appsync_resolver" "delete_todo" {
  api_id      = aws_appsync_graphql_api.todo_api.id
  type        = "Mutation"
  field       = "deleteTodo"
  data_source = aws_appsync_datasource.todos_table.name

  request_template  = file("${path.module}/../appsync/resolvers/Mutation.deleteTodo.req.vtl")
  response_template = file("${path.module}/../appsync/resolvers/Mutation.deleteTodo.res.vtl")
}
