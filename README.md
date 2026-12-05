# Terraform State Machine

Define a state machine in AWS Step Functions and IAM role with YAML

## Example

```terraform
module "example" {
  source = "beachplum-io/state-machine/aws"

  template_string = file("example.asl.yaml")

  template_values = {
    function_arn = data.aws_lambda_function.example.arn
  }
}

data "aws_lambda_function" "example" {
  function_name = "example"
}
```
