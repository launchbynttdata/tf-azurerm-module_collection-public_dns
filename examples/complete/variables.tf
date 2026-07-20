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

variable "environment" {
  description = "Environment name (e.g., dev, prod)"
  type        = string
  default     = "dev"
}

variable "environment_number" {
  description = "Environment number for resource naming"
  type        = string
  default     = "001"
}

variable "resource_number" {
  description = "Resource instance number for resource naming"
  type        = string
  default     = "001"
}

variable "logical_product_family" {
  description = "Logical product family for resource naming"
  type        = string
  default     = "launch"
}

variable "logical_product_service" {
  description = "Logical product service for resource naming"
  type        = string
  default     = "dns"
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default = {
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

variable "resource_names_map" {
  description = "Map of resource names to be generated"
  type = map(object({
    name       = string
    region     = string
    max_length = number
  }))
  default = {
    subdomain_rg = {
      name       = "subdomainrg"
      region     = "eastus"
      max_length = 80
    }
    parent_rg = {
      name       = "parentrg"
      region     = "eastus"
      max_length = 80
    }
  }
}

variable "dns_zones_config" {
  description = "Configuration for DNS zones and records"
  type = map(object({
    zone_name_prefix   = string
    parent_zone_name   = string
    resource_group_key = string
    a_records = optional(map(object({
      name    = string
      ttl     = number
      records = list(string)
    })), {})
    cname_records = optional(map(object({
      name    = string
      ttl     = number
      records = list(string)
    })), {})
    ns_records = optional(map(object({
      name    = string
      ttl     = number
      records = list(string)
    })), {})
    txt_records = optional(map(object({
      name    = string
      ttl     = number
      records = list(string)
    })), {})
  }))
}
