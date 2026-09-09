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

module "public_dns_zones" {
  source  = "terraform.registry.launch.nttdata.com/module_primitive/dns_zone/azurerm"
  version = "~> 1.1"

  for_each = var.dns_zones

  resource_group_name = each.value.resource_group_name
  domain_names        = [each.value.zone_name]
  tags                = each.value.tags
}

module "public_dns_records" {
  source  = "terraform.registry.launch.nttdata.com/module_primitive/public_dns_records/azurerm"
  version = "~> 1.1"

  a_records = merge([
    for zone_key, zone in var.dns_zones : {
      for record_key, record in zone.a_records :
      "${zone_key}-${record_key}" => {
        name                = record.name
        resource_group_name = zone.resource_group_name
        zone_name           = zone.zone_name
        ttl                 = record.ttl
        records             = record.records
        tags                = record.tags
      }
    }
  ]...)

  cname_records = merge([
    for zone_key, zone in var.dns_zones : {
      for record_key, record in zone.cname_records :
      "${zone_key}-${record_key}" => {
        name                = record.name
        resource_group_name = zone.resource_group_name
        zone_name           = zone.zone_name
        ttl                 = record.ttl
        record              = record.record
        tags                = record.tags
      }
    }
  ]...)

  ns_records = merge(
    merge([
      for zone_key, zone in var.dns_zones : {
        for record_key, record in zone.ns_records :
        "${zone_key}-${record_key}" => {
          name                = record.name
          resource_group_name = zone.resource_group_name
          zone_name           = zone.zone_name
          ttl                 = record.ttl
          records             = record.records
          tags                = record.tags
        }
      }
    ]...),
    merge([
      for zone_key, zone in var.dns_zones : {
        for record_key, record in zone.delegated_ns_records :
        "${zone_key}-${record_key}" => {
          name                = record.name
          resource_group_name = zone.resource_group_name
          zone_name           = zone.zone_name
          ttl                 = record.ttl
          records             = module.public_dns_zones[record.zone_key].name_servers[0]
          tags                = record.tags
        }
      }
    ]...)
  )

  txt_records = merge([
    for zone_key, zone in var.dns_zones : {
      for record_key, record in zone.txt_records :
      "${zone_key}-${record_key}" => {
        name                = record.name
        resource_group_name = zone.resource_group_name
        zone_name           = zone.zone_name
        ttl                 = record.ttl
        records             = record.records
        tags                = record.tags
      }
    }
  ]...)

  depends_on = [module.public_dns_zones]
}
