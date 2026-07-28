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

# Test configuration for public DNS collection module

environment             = "test"
environment_number      = "001"
resource_number         = "001"
logical_product_family  = "test"
logical_product_service = "dns"

tags = {
  Environment = "test"
  ManagedBy   = "terraform"
  Purpose     = "testing"
}

resource_names_map = {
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

dns_zones_config = {
  test_subdomain = {
    zone_name_prefix   = "test"
    parent_zone_name   = "example.test"
    resource_group_key = "subdomain_rg"
    a_records = {
      root = {
        name    = "@"
        ttl     = 300
        records = ["203.0.113.10"]
      }
    }
  }

  test_parent = {
    zone_name_prefix   = ""
    parent_zone_name   = "example.test"
    resource_group_key = "parent_rg"
    ns_records = {
      test_delegation = {
        name = "test"
        ttl  = 3600
        records = [
          "ns1-01.azure-dns.com.",
          "ns2-01.azure-dns.net.",
          "ns3-01.azure-dns.org.",
          "ns4-01.azure-dns.info."
        ]
      }
    }
  }
}
