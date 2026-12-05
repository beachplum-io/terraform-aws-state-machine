###############
#   EXAMPLE   #
###############

module "state_machine" {
  source = "../"

  template_string = file("${path.module}/states.asl.yaml")
  template_values = {}
}
