# Policy document: only this bucket + its objects
data "aws_iam_policy_document" "images_policy_doc" {
  statement {
    sid     = "ListImagesBucket"
    actions = ["s3:ListBucket"]
    resources = [
      "arn:aws:s3:::${aws_s3_bucket.images.bucket}"
    ]
  }

  statement {
    sid = "RWImagesObjects"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:GetObjectTagging",
      "s3:PutObjectTagging"
    ]
    resources = [
      "arn:aws:s3:::${aws_s3_bucket.images.bucket}/*"
    ]
  }
}

resource "aws_iam_policy" "images_policy" {
  name   = "images-s3-access"
  policy = data.aws_iam_policy_document.images_policy_doc.json
}

data "aws_iam_role" "ec2_role" {
  name = var.ec2_role_name
}

resource "aws_iam_role_policy_attachment" "ec2_attach_images_policy" {
  role       = data.aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.images_policy.arn
}

