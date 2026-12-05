#################
#   VARIABLES   #
#################

variable "template_string" {
  description = "State Machine template string"
  type        = string
}

variable "template_values" {
  description = "State Machine template values"
  type        = map(string)
}
