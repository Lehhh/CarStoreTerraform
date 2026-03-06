data "aws_ecr_repository" "car_core" {
  name = "car-core"
}

data "aws_ecr_repository" "car_view" {
  name = "car-view"
}
