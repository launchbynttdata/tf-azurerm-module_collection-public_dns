# Public DNS Collection Module Example

This example demonstrates how to use the public DNS collection module to create multiple Azure Public DNS zones with DNS records.

## Usage

```hcl
module "public_dns" {
  source = "../.."

  dns_zones = {
    primary = {
      zone_name           = "example.com"
      resource_group_name = "rg-example"
      tags = {
        environment = "production"
        managed_by  = "terraform"
      }
      records = [
        {
          name    = "@"
          type    = "A"
          ttl     = 300
          records = ["203.0.113.10"]
        }
      ]
    }
  }
}
```

## Architecture

The example creates:
- Multiple public DNS zones
- DNS records (A, AAAA, CNAME, MX, NS, TXT, SRV) within each zone
- Proper resource grouping and tagging

## Outputs

After applying this configuration, you'll have access to:
- `zones`: Complete zone details including name servers
- `zone_ids`: Resource IDs for all zones
- `zone_name_servers`: Name servers for delegation
- `records`: DNS record identifiers

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 3.77 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.5.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_public_dns"></a> [public\_dns](#module\_public\_dns) | ../.. | n/a |
| <a name="module_resource_groups"></a> [resource\_groups](#module\_resource\_groups) | terraform.registry.launch.nttdata.com/module_primitive/resource_group/azurerm | ~> 1.0 |
| <a name="module_resource_names"></a> [resource\_names](#module\_resource\_names) | terraform.registry.launch.nttdata.com/module_library/resource_name/launch | ~> 1.0 |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_dns_zones_config"></a> [dns\_zones\_config](#input\_dns\_zones\_config) | Configuration for DNS zones and records | <pre>map(object({<br/>    zone_name_prefix   = string<br/>    parent_zone_name   = string<br/>    resource_group_key = string<br/>    a_records = optional(map(object({<br/>      name    = string<br/>      ttl     = number<br/>      records = list(string)<br/>    })), {})<br/>    cname_records = optional(map(object({<br/>      name    = string<br/>      ttl     = number<br/>      records = list(string)<br/>    })), {})<br/>    ns_records = optional(map(object({<br/>      name    = string<br/>      ttl     = number<br/>      records = list(string)<br/>    })), {})<br/>    txt_records = optional(map(object({<br/>      name    = string<br/>      ttl     = number<br/>      records = list(string)<br/>    })), {})<br/>  }))</pre> | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (e.g., dev, prod) | `string` | `"dev"` | no |
| <a name="input_environment_number"></a> [environment\_number](#input\_environment\_number) | Environment number for resource naming | `string` | `"001"` | no |
| <a name="input_logical_product_family"></a> [logical\_product\_family](#input\_logical\_product\_family) | Logical product family for resource naming | `string` | `"launch"` | no |
| <a name="input_logical_product_service"></a> [logical\_product\_service](#input\_logical\_product\_service) | Logical product service for resource naming | `string` | `"dns"` | no |
| <a name="input_resource_names_map"></a> [resource\_names\_map](#input\_resource\_names\_map) | Map of resource names to be generated | <pre>map(object({<br/>    name       = string<br/>    region     = string<br/>    max_length = number<br/>  }))</pre> | <pre>{<br/>  "parent_rg": {<br/>    "max_length": 80,<br/>    "name": "parentrg",<br/>    "region": "eastus"<br/>  },<br/>  "subdomain_rg": {<br/>    "max_length": 80,<br/>    "name": "subdomainrg",<br/>    "region": "eastus"<br/>  }<br/>}</pre> | no |
| <a name="input_resource_number"></a> [resource\_number](#input\_resource\_number) | Resource instance number for resource naming | `string` | `"001"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Common tags applied to all resources | `map(string)` | <pre>{<br/>  "Environment": "dev",<br/>  "ManagedBy": "terraform"<br/>}</pre> | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_zone_ids"></a> [zone\_ids](#output\_zone\_ids) | IDs of created DNS zones |
| <a name="output_zone_name_servers"></a> [zone\_name\_servers](#output\_zone\_name\_servers) | Name servers for created DNS zones |
<!-- END_TF_DOCS -->
