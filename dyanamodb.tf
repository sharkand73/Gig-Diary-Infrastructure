resource "aws_dynamodb_table" "gigs" {
  name         = "Gigs"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "pk"

  attribute {
    name = "pk"
    type = "S"
  }

  attribute {
    name = "LeaveDate"
    type = "S"
  }

  global_secondary_index {
    name            = "LeaveDate-Index"
    hash_key        = "LeaveDate"
    projection_type = "ALL"
  }
}