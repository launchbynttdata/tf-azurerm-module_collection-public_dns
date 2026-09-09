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
    delegated_ns_records = optional(map(object({
      name     = string
      zone_key = string
      ttl      = optional(number, 3600)
      tags     = optional(map(string))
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

  validation {
    condition = alltrue([
      for zone in var.dns_zones :
      length(zone.zone_name) <= 253 && can(regex("^[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)*$", zone.zone_name))
    ])
    error_message = "Each zone_name must be a valid DNS zone name (1-253 chars, labels separated by dots, alphanumeric and hyphen only)."
  }

  validation {
    condition = alltrue([
      for zone in var.dns_zones :
      length(zone.resource_group_name) <= 90 && can(regex("^[A-Za-z0-9._()\\-]+$", zone.resource_group_name))
    ])
    error_message = "Each resource_group_name must be 1-90 characters and contain only letters, numbers, dots, underscores, hyphens, or parentheses."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.a_records :
        record.ttl >= 1 && record.ttl <= 2147483647
      ]
    ]))
    error_message = "Each A record TTL must be between 1 and 2147483647."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.cname_records :
        record.ttl >= 1 && record.ttl <= 2147483647
      ]
    ]))
    error_message = "Each CNAME record TTL must be between 1 and 2147483647."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.ns_records :
        record.ttl >= 1 && record.ttl <= 2147483647
      ]
    ]))
    error_message = "Each NS record TTL must be between 1 and 2147483647."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.txt_records :
        record.ttl >= 1 && record.ttl <= 2147483647
      ]
    ]))
    error_message = "Each TXT record TTL must be between 1 and 2147483647."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.a_records :
        length(record.name) > 0 && length(record.name) <= 255 && !can(regex("\\s", record.name))
      ]
    ]))
    error_message = "Each A record name must be 1-255 characters and must not contain whitespace."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.cname_records :
        length(record.name) > 0 && length(record.name) <= 255 && !can(regex("\\s", record.name))
      ]
    ]))
    error_message = "Each CNAME record name must be 1-255 characters and must not contain whitespace."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.ns_records :
        length(record.name) > 0 && length(record.name) <= 255 && !can(regex("\\s", record.name))
      ]
    ]))
    error_message = "Each NS record name must be 1-255 characters and must not contain whitespace."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.delegated_ns_records :
        length(record.name) > 0 && length(record.name) <= 255 && !can(regex("\\s", record.name))
      ]
    ]))
    error_message = "Each delegated NS record name must be 1-255 characters and must not contain whitespace."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.txt_records :
        length(record.name) > 0 && length(record.name) <= 255 && !can(regex("\\s", record.name))
      ]
    ]))
    error_message = "Each TXT record name must be 1-255 characters and must not contain whitespace."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.a_records :
        length(record.records) > 0 && alltrue([for address in record.records : can(cidrhost("${address}/32", 0))])
      ]
    ]))
    error_message = "Each A record must include at least one valid IPv4 address."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.cname_records :
        record.record == null || length(trimspace(record.record)) > 0
      ]
    ]))
    error_message = "Each CNAME record value, when provided, must not be blank."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.ns_records :
        length(record.records) > 0 && alltrue([for host in record.records : length(trimspace(host)) > 0])
      ]
    ]))
    error_message = "Each NS record must include at least one non-empty name server value."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.delegated_ns_records :
        contains(keys(var.dns_zones), record.zone_key)
      ]
    ]))
    error_message = "Each delegated NS record zone_key must refer to a defined zone key."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.delegated_ns_records :
        record.ttl >= 1 && record.ttl <= 2147483647
      ]
    ]))
    error_message = "Each delegated NS record TTL must be between 1 and 2147483647."
  }

  validation {
    condition = alltrue(flatten([
      for zone in var.dns_zones : [
        for _, record in zone.txt_records :
        length(record.records) > 0 && alltrue([for value in record.records : length(trimspace(value)) > 0])
      ]
    ]))
    error_message = "Each TXT record must include at least one non-empty value."
  }
}
