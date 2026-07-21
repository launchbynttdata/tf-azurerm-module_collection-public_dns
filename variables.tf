// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

variable "dns_zones" {
  description = "Map of Azure Public DNS zones with their configuration and records"
  type = map(object({
    zone_name           = string
    resource_group_name = string
    tags                = optional(map(string), {})
    a_records = optional(map(object({
      name    = string
      ttl     = optional(number, 300)
      records = list(string)
      tags    = optional(map(string))
    })), {})
    cname_records = optional(map(object({
      name   = string
      ttl    = optional(number, 300)
      record = optional(string)
      tags   = optional(map(string))
    })), {})
    ns_records = optional(map(object({
      name    = string
      ttl     = optional(number, 3600)
      records = list(string)
      tags    = optional(map(string))
    })), {})
    txt_records = optional(map(object({
      name    = string
      ttl     = optional(number, 300)
      records = list(string)
      tags    = optional(map(string))
    })), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for zone in var.dns_zones : length(zone.zone_name) > 0
    ])
    error_message = "Each zone_name must not be empty."
  }

  validation {
    condition = alltrue([
      for zone in var.dns_zones : length(zone.resource_group_name) > 0
    ])
    error_message = "Each resource_group_name must not be empty."
  }
}
