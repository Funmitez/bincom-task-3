# DynamoDB table will be in dynamodb.tf
# IAM Role for Lambda
resource "aws_iam_role" "lambda_role" {
  name = "lambda_s3_dynamodb_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy
resource "aws_iam_policy" "lambda_policy" {
  name        = "lambda_s3_dynamodb_policy"
  policy      = jsonencode({
    Version = "2012-10-17",
    Statement = [
      { Action = ["s3:GetObject", "s3:ListBucket"], Effect = "Allow", Resource = ["*"] },
      { Action = ["dynamodb:PutItem"], Effect = "Allow", Resource = "*"},
      { Action = ["logs:CreateLogGroup","logs:CreateLogStream","logs:PutLogEvents"], Effect = "Allow", Resource = "*" }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_attach" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# S3 bucket
resource "aws_s3_bucket" "uploads" {
  bucket = var.s3_bucket_name
}

# Lambda
resource "aws_lambda_function" "s3_to_dynamodb" {
  filename         = "${path.module}/lambda/s3_to_dynamodb.zip"
  function_name    = "s3_to_dynamodb"
  role             = aws_iam_role.lambda_role.arn
  handler          = "s3_to_dynamodb.lambda_handler"
  runtime          = "python3.11"
  source_code_hash = filebase64sha256("${path.module}/lambda/s3_to_dynamodb.zip")
  environment {
    variables = { TABLE_NAME = var.dynamodb_table_name }
  }
}

# S3 trigger
resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.uploads.id
  lambda_function {
    lambda_function_arn = aws_lambda_function.s3_to_dynamodb.arn
    events              = ["s3:ObjectCreated:*"]
  }
  depends_on = [aws_lambda_permission.allow_s3]
}

resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.s3_to_dynamodb.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.uploads.arn
}
