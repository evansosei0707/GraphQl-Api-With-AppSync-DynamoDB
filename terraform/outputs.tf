output "graphql_api_endpoint" {
  description = "AppSync GraphQL API endpoint URL"
  value       = aws_appsync_graphql_api.todo_api.uris["GRAPHQL"]
}

output "api_key" {
  description = "AppSync API key for authentication"
  value       = aws_appsync_api_key.api_key.key
  sensitive   = true
}

output "dynamodb_table_name" {
  description = "DynamoDB table name for todos"
  value       = aws_dynamodb_table.todos.name
}

output "api_id" {
  description = "AppSync API ID"
  value       = aws_appsync_graphql_api.todo_api.id
}
