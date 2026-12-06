resource "aws_iam_policy" "github_deployment_policy" {
  name = "GitHubGigDiaryDeploymentPolicy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = aws_s3_bucket.react_app.arn
      },
      {
        Effect   = "Allow"
        Action   = ["s3:PutObject", "s3:DeleteObject"]
        Resource = "${aws_s3_bucket.react_app.arn}/*"
      }
    ]
  })
}

resource "aws_iam_role" "github_deployment_role" {
  name = "GitHubGigDiaryDeploymentRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = "arn:aws:iam::914857351987:oidc-provider/token.actions.githubusercontent.com"
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:sharkand73/Gig-Diary:*"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "github_deployment_policy_attachment" {
  role       = aws_iam_role.github_deployment_role.name
  policy_arn = aws_iam_policy.github_deployment_policy.arn
}

resource "aws_iam_policy" "github_api_deployment_policy" {
  name = "GitHubGigDiaryApiDeploymentPolicy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:PutObject"]
        Resource = "${aws_s3_bucket.lambda_deploy.arn}/*"
      }
    ]
  })
}

resource "aws_iam_role" "github_api_deployment_role" {
  name = "GitHubGigDiaryApiDeploymentRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = "arn:aws:iam::914857351987:oidc-provider/token.actions.githubusercontent.com"
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:sharkand73/Gig-Diary-API:*"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "github_api_deployment_policy_attachment" {
  role       = aws_iam_role.github_api_deployment_role.name
  policy_arn = aws_iam_policy.github_api_deployment_policy.arn
}

output "github_api_deployment_role_arn" {
  value = aws_iam_role.github_api_deployment_role.arn
}

resource "aws_iam_role" "lambda_role" {
  name = "GigDiaryLambdaRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  role       = aws_iam_role.lambda_role.name
}

resource "aws_iam_role_policy" "lambda_dynamodb" {
  name = "GigDiaryDynamoDBPolicy"
  role = aws_iam_role.lambda_role.id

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
        Resource = aws_dynamodb_table.gigs.arn
      }
    ]
  })
}

resource "aws_iam_role_policy" "lambda_ssm" {
  name = "GigDiarySSMPolicy"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters"
        ]
        Resource = aws_ssm_parameter.gig_diary_google_config.arn
      }
    ]
  })
}