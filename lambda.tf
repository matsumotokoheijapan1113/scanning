resource "aws_lambda_function" "lambda" {
  function_name = "sample-lambda"

  vpc_config {
    subnet_ids         = [aws_subnet.private_1c.id, aws_subnet.private_1d.id]
    security_group_ids = [aws_security_group.lambda.id]
  }

  role    = aws_iam_role.lambda_role.arn
  runtime = "python3.12"
  handler = "app.lambda_handler"

  filename         = "sorce/lambda_handler.zip"
  source_code_hash = filebase64sha256("sorce/lambda_handler.zip")

  description = "dev"
  timeout     = 180
  memory_size = 512

  layers = [
    "arn:aws:lambda:ap-northeast-1:574818946640:layer:psycopg2:2"
  ]

  environment {
    variables = {
      DB_HOST       = aws_db_instance.postgres.address
      DB_PORT       = "5432"
      DB_NAME       = "postgres"
      DB_SECRET_ARN = aws_secretsmanager_secret.rds.arn
    }
  }


  tags = {
    Name    = "${var.project}-${var.environment}-private-1d"
    project = var.project
    Env     = var.environment
  }
}

resource "aws_lambda_alias" "dev" {
  name             = "dev"
  function_name    = aws_lambda_function.lambda.function_name
  function_version = "$LATEST"
}

resource "aws_lambda_alias" "stg" {
  name             = "stg"
  function_name    = aws_lambda_function.lambda.function_name
  function_version = "$LATEST"
}

resource "aws_lambda_permission" "allow_apigw" {
  for_each = toset(["dev", "stg"])

  statement_id = "AllowAPIGatewayInvoke-${each.key}"
  action       = "lambda:InvokeFunction"

  function_name = aws_lambda_function.lambda.function_name
  qualifier     = each.key

  principal = "apigateway.amazonaws.com"

  source_arn = "${aws_api_gateway_rest_api.restapi.execution_arn}/${each.key}/*/*"
}



