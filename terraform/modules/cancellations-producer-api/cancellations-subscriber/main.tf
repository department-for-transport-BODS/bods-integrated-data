terraform {
  required_version = ">= 1.6.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

module "cancellations_subscriber" {
  source = "../../shared/lambda-function"

  environment      = var.environment
  function_name    = "integrated-data-cancellations-subscriber"
  zip_path         = "${path.module}/../../../../src/functions/dist/cancellations-subscriber.zip"
  handler          = "index.handler"
  memory           = 1024
  runtime          = "nodejs24.x"
  timeout          = 120
  needs_vpc_access = true
  custom_sg_id     = var.sg_id
  subnet_ids       = var.subnet_ids
  retry_attempts   = 0

  permissions = [
    {
      Action = "ssm:PutParameter",
      Effect = "Allow",
      Resource = [
        "arn:aws:ssm:${var.aws_region}:${var.aws_account_id}:parameter/cancellations/subscription/*",
        "arn:aws:ssm:${var.aws_region}:${var.aws_account_id}:parameter/cancellations/subscription*"
      ]
    },
    {
      Action = [
        "secretsmanager:GetSecretValue",
      ],
      Effect = "Allow",
      Resource = [
        var.cancellations_producer_api_key_arn
      ]
    },
    {
      Action = [
        "dynamodb:PutItem",
        "dynamodb:GetItem"
      ],
      Effect   = "Allow",
      Resource = "arn:aws:dynamodb:${var.aws_region}:${var.aws_account_id}:table/${var.cancellations_subscription_table_name}"

    },
  ]


  env_vars = {
    STAGE                              = var.environment
    TABLE_NAME                         = var.cancellations_subscription_table_name
    MOCK_PRODUCER_SUBSCRIBE_ENDPOINT   = var.mock_data_producer_subscribe_endpoint
    DATA_ENDPOINT                      = var.cancellations_data_endpoint
    INTERNAL_DATA_ENDPOINT             = var.internal_data_endpoint
    CANCELLATIONS_PRODUCER_API_KEY_ARN = var.cancellations_producer_api_key_arn
  }
}
