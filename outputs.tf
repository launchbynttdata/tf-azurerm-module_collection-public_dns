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
