resource "aws_lambda_function" "gig_diary_function" {
  filename      = var.lambda_path
  function_name = "GigDiaryFunction"
  role          = aws_iam_role.lambda_role.arn
  logging_config {
    log_format = "JSON"
    log_group  = aws_cloudwatch_log_group.gig_diary_log_group.name
  }
  handler          = "GigDiary"
  runtime          = "dotnet10"
  timeout          = 60
  memory_size      = 512
  package_type     = "Zip"
  source_code_hash = filebase64sha256(var.lambda_path)
  environment {
  variables = {
    CalendarName = var.calendar_name
  }
}

}

resource "aws_lambda_permission" "api_gw" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.gig_diary_function.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.gig_diary_api.execution_arn}/*/*"
}