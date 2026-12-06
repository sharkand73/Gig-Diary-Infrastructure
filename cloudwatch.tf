resource "aws_cloudwatch_log_group" "gig_diary_log_group" {
  log_group_class   = "STANDARD"
  name              = "/aws/lambda/GigDiary"
  retention_in_days = 30
}