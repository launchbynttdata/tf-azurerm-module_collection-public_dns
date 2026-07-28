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

output "zone_ids" {
  description = "Map of zone key to zone resource ID"
  value = {
    for key, zone in module.public_dns_zones : key => zone.ids[0]
  }
}

output "zone_name_servers" {
  description = "Map of zone key to list of name servers assigned by Azure"
  value = {
    for key, zone in module.public_dns_zones : key => zone.name_servers[0]
  }
}

output "a_record_ids" {
  description = "Map of generated A record key to DNS record ID"
  value       = module.public_dns_records.a_record_ids
}

output "a_record_fqdns" {
  description = "Map of generated A record key to DNS record FQDN"
  value       = module.public_dns_records.a_record_fqdns
}

output "cname_record_ids" {
  description = "Map of generated CNAME record key to DNS record ID"
  value       = module.public_dns_records.cname_record_ids
}

output "cname_record_fqdns" {
  description = "Map of generated CNAME record key to DNS record FQDN"
  value       = module.public_dns_records.cname_record_fqdns
}

output "ns_record_ids" {
  description = "Map of generated NS record key to DNS record ID"
  value       = module.public_dns_records.ns_record_ids
}

output "ns_record_fqdns" {
  description = "Map of generated NS record key to DNS record FQDN"
  value       = module.public_dns_records.ns_record_fqdns
}

output "txt_record_ids" {
  description = "Map of generated TXT record key to DNS record ID"
  value       = module.public_dns_records.txt_record_ids
}

output "txt_record_fqdns" {
  description = "Map of generated TXT record key to DNS record FQDN"
  value       = module.public_dns_records.txt_record_fqdns
}
