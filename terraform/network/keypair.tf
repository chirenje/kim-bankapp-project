# BANKKIM-10: key pair, uploading ONLY the public key; the private key never leaves the admin's laptop
resource "aws_key_pair" "main" {
  key_name   = "${var.project_name}-key"
  public_key = file(pathexpand(var.public_key_path))

  tags = {
    Name = "${var.project_name}-key"
  }
}
