#APIGateway
data "aws_lambda_function" "existing" {
  function_name = "sample-lambda"
}

resource "aws_api_gateway_rest_api" "restapi" {
  name = "rest-api"
}

resource "aws_api_gateway_resource" "api" {
  rest_api_id = aws_api_gateway_rest_api.restapi.id
  parent_id   = aws_api_gateway_rest_api.restapi.root_resource_id
  path_part   = "api"
}

resource "aws_api_gateway_resource" "test" {
  rest_api_id = aws_api_gateway_rest_api.restapi.id
  parent_id   = aws_api_gateway_resource.api.id
  path_part   = "test"
}

resource "aws_api_gateway_method" "get_test" {
  rest_api_id   = aws_api_gateway_rest_api.restapi.id
  resource_id   = aws_api_gateway_resource.test.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "lambda" {
  rest_api_id = aws_api_gateway_rest_api.restapi.id
  resource_id = aws_api_gateway_resource.test.id
  http_method = aws_api_gateway_method.get_test.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri = "arn:aws:apigateway:${var.region}:lambda:path/2015-03-31/functions/${aws_lambda_function.lambda.arn}:$${stageVariables.alias}/invocations"


}


resource "aws_api_gateway_deployment" "this" {
  rest_api_id = aws_api_gateway_rest_api.restapi.id

  depends_on = [
    aws_api_gateway_integration.lambda,
    aws_lambda_permission.allow_apigw
  ]
}

resource "aws_api_gateway_stage" "dev" {
  rest_api_id   = aws_api_gateway_rest_api.restapi.id
  deployment_id = aws_api_gateway_deployment.this.id

  variables = {
    alias = "dev"
  }
  stage_name = "dev"
}

resource "aws_api_gateway_stage" "stg" {
  rest_api_id   = aws_api_gateway_rest_api.restapi.id
  deployment_id = aws_api_gateway_deployment.this.id

  variables = {
    alias = "stg"
  }
  stage_name = "stg"
}





