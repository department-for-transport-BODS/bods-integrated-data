terraform {
  required_version = ">= 1.6.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

module "integrated_data_bods_avl_data_endpoint_function" {
  source = "../../shared/lambda-function"

  environment      = var.environment
  function_name    = "integrated-data-bods-avl-data-endpoint"
  zip_path         = "${path.module}/../../../../src/functions/dist/avl-data-endpoint.zip"
  handler          = "index.handler"
  runtime          = "nodejs24.x"
  timeout          = 60
  memory           = 512
  needs_vpc_access = true
  custom_sg_id     = var.sg_id
  subnet_ids       = var.subnet_ids

  env_vars = {
    STAGE       = var.environment
    BUCKET_NAME = var.bucket_name
    TABLE_NAME  = var.avl_subscription_table_name
  }

  permissions = [
    {
      Action = [
        "s3:PutObject"
      ],
      Effect = "Allow",
      Resource = [
        "arn:aws:s3:::${var.bucket_name}/*"
      ]
    },
    {
      Action = [
        "dynamodb:PutItem", "dynamodb:GetItem"
      ],
      Effect = "Allow",
      Resource = [
        "arn:aws:dynamodb:${var.aws_region}:${var.aws_account_id}:table/${var.avl_subscription_table_name}"
      ]
    }
  ]

}

