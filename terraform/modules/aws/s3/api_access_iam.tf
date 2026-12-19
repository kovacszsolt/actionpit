locals {
  create_api_access_user = var.api_access_iam_user_name != null && trimspace(var.api_access_iam_user_name) != ""
}

resource "aws_iam_user" "api_access" {
  count = local.create_api_access_user ? 1 : 0

  name = var.api_access_iam_user_name
  path = "/"

  tags = merge(var.tags, { Purpose = "s3-api-access" })
}

data "aws_iam_policy_document" "api_access" {
  count = local.create_api_access_user ? 1 : 0

  statement {
    sid    = "BucketList"
    effect = "Allow"

    actions = [
      "s3:ListBucket",
    ]

    resources = [
      aws_s3_bucket.main.arn,
    ]
  }

  statement {
    sid    = "ObjectReadWriteDelete"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:HeadObject",
      "s3:DeleteObject",
    ]

    resources = [
      "${aws_s3_bucket.main.arn}/*",
    ]
  }
}

resource "aws_iam_policy" "api_access" {
  count = local.create_api_access_user ? 1 : 0

  name        = "${var.api_access_iam_user_name}-policy"
  description = "Read/write/delete objects in ${var.bucket_name} (API / backend access)."
  policy      = data.aws_iam_policy_document.api_access[0].json

  tags = var.tags
}

resource "aws_iam_user_policy_attachment" "api_access" {
  count = local.create_api_access_user ? 1 : 0

  user       = aws_iam_user.api_access[0].name
  policy_arn = aws_iam_policy.api_access[0].arn
}

resource "aws_iam_access_key" "api_access" {
  count = local.create_api_access_user ? 1 : 0

  user = aws_iam_user.api_access[0].name
}