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

# ⬇️ CHANGE the role reference if your EC2 role has a different resource name
resource "aws_iam_role_policy_attachment" "ec2_attach_images_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.images_policy.arn
}
