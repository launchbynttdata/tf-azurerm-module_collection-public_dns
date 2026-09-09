# tf-azurerm-module_collection-public_dns

Terraform collection module for Azure Public DNS zones and DNS records using `azurerm` provider v4.

## Overview

This module orchestrates the creation of Azure Public DNS zones and DNS records. It provides a convenient way to manage multiple DNS zones and their associated records through a single module invocation by composing multiple LCAF primitives.

When you need a parent zone to delegate a child zone in the same plan, use `delegated_ns_records` on the parent zone. The module will read the child zone's Azure-assigned name servers and create the NS record automatically.

## Pre-Commit hooks

[.pre-commit-config.yaml](.pre-commit-config.yaml) file defines certain `pre-commit` hooks that are relevant to terraform, golang and common linting tasks. There are no custom hooks added.

`commitlint` hook enforces commit message in certain format. The commit contains the following structural elements, to communicate intent to the consumers of your commit messages:

- **fix**: a commit of the type `fix` patches a bug in your codebase (this correlates with PATCH in Semantic Versioning).
- **feat**: a commit of the type `feat` introduces a new feature to the codebase (this correlates with MINOR in Semantic Versioning).
- **BREAKING CHANGE**: a commit that has a footer `BREAKING CHANGE:`, or appends a `!` after the type/scope, introduces a breaking API change (correlating with MAJOR in Semantic Versioning). A BREAKING CHANGE can be part of commits of any type.
footers other than BREAKING CHANGE: <description> may be provided and follow a convention similar to git trailer format.
- **build**: a commit of the type `build` adds changes that affect the build system or external dependencies (example scopes: gulp, broccoli, npm)
- **chore**: a commit of the type `chore` adds changes that don't modify src or test files
- **ci**: a commit of the type `ci` adds changes to our CI configuration files and scripts (example scopes: Travis, Circle, BrowserStack, SauceLabs)
- **docs**: a commit of the type `docs` adds documentation only changes
- **perf**: a commit of the type `perf` adds code change that improves performance
- **refactor**: a commit of the type `refactor` adds code change that neither fixes a bug nor adds a feature
- **revert**: a commit of the type `revert` reverts a previous commit
- **style**: a commit of the type `style` adds code changes that do not affect the meaning of the code (white-space, formatting, missing semi-colons, etc)
- **test**: a commit of the type `test` adds missing tests or correcting existing tests

Base configuration used for this project is [commitlint-config-conventional (based on the Angular convention)](https://github.com/conventional-changelog/commitlint/tree/master/@commitlint/config-conventional#type-enum)

If you are a developer using vscode, [this](https://marketplace.visualstudio.com/items?itemName=joshbolduc.commitlint) plugin may be helpful.

`detect-secrets-hook` prevents new secrets from being introduced into the baseline. TODO: INSERT DOC LINK ABOUT HOOKS

In order for `pre-commit` hooks to work properly
- You need to have the pre-commit package manager installed. [Here](https://pre-commit.com/#install) are the installation instructions.
- `pre-commit` would install all the hooks when commit message is added by default except for `commitlint` hook. `commitlint` hook would need to be installed manually using the command below

```bash
pre-commit install --hook-type commit-msg
```

## To test the collection module locally

1. For development/enhancements to this module locally, you'll need to install all of its components. This is controlled by the `configure` target in the project's [`Makefile`](./Makefile). Before you can run `configure`, familiarize yourself with the variables in the `Makefile` and ensure they're pointing to the right places.

```bash
make configure
```

This adds in several files and directories that are ignored by `git`. They expose many new Make targets.

2. The first target you care about is `env`. This is the common interface for setting up environment variables. The values of the environment variables will be used to authenticate with cloud provider from local development workstation.

`make configure` command will bring down `azure_env.sh` file on local workstation. Developer would need to modify this file, replace the environment variable values with relevant values.

These environment variables are used by `terratest` integration suite.

Service principal used for authentication (value of ARM_CLIENT_ID) should have below privileges on resource group within the subscription.

```
"Microsoft.Resources/subscriptions/resourceGroups/write"
"Microsoft.Resources/subscriptions/resourceGroups/read"
"Microsoft.Resources/subscriptions/resourceGroups/delete"
"Microsoft.Network/dnsZones/write"
"Microsoft.Network/dnsZones/read"
"Microsoft.Network/dnsZones/delete"
```

Then run this make target to set the environment variables on developer workstation.

```bash
make env
```

3. The primary target for testing is `check`.

**Pre-requisites**

Before running this target it is important to ensure that, developer has created files mentioned below on local workstation under root directory of git repository that contains code for collection/segments. Note that these files are `azure` specific. If collection/segment under development uses any other cloud provider than azure, this section may not be relevant.

- A file named `provider.tf` with contents below

```hcl
provider "azurerm" {
  features {}
}
```

- A file named `terraform.tfvars` which contains key value pair of variables used.

Note that since these files are added in `gitignore` they would not be checked in into collection/segment's git repo.

After creating these files, for running tests associated with the collection/segment, run

```bash
make check
```

If `make check` target is successful, developer is good to commit the code to collection/segment's git repo.

`make check` target:
- runs `terraform` commands to `lint`, `validate` and `plan` terraform code.
- runs `conftest`. `conftest` makes sure `policy` checks are successful.
- runs `terratest`. This is integration test suite.
- runs `golangci-lint`. This validates Go test code.

## Usage

### Basic Example

```hcl
module "public_dns" {
  source  = "terraform.registry.launch.nttdata.com/module_collection/public_dns/azurerm"
  version = "~> 1.0"

  dns_zones = {
    primary = {
      zone_name           = "example.com"
      resource_group_name = "example-rg"
      a_records = {
        root = {
          name    = "@"
          ttl     = 300
          records = ["203.0.113.10"]
        }
        www = {
          name    = "www"
          ttl     = 300
          records = ["203.0.113.10"]
        }
      }
      cname_records = {}
      ns_records    = {}
      txt_records   = {}
    }
  }

  environment              = "dev"
  environment_number       = "001"
  logical_product_family   = "launch"
  logical_product_service  = "dns"
}
```

### Advanced Multi-Zone Example

```hcl
module "public_dns" {
  source  = "terraform.registry.launch.nttdata.com/module_collection/public_dns/azurerm"
  version = "~> 1.0"

  dns_zones = {
    primary = {
      zone_name           = "example.com"
      resource_group_name = "example-rg"
      a_records = {
        root = {
          name    = "@"
          ttl     = 300
          records = ["203.0.113.10"]
        }
        mail = {
          name    = "mail"
          ttl     = 300
          records = ["203.0.113.20"]
        }
      }
      cname_records = {}
      ns_records = {
        root = {
          name    = "@"
          ttl     = 3600
          records = ["ns1.example.com.", "ns2.example.com."]
        }
      }
      txt_records = {
        root = {
          name    = "@"
          ttl     = 300
          records = ["v=spf1 include:_spf.google.com ~all"]
        }
      }
    }
    secondary = {
      zone_name           = "example.org"
      resource_group_name = "example-rg"
      a_records = {
        root = {
          name    = "@"
          ttl     = 300
          records = ["203.0.113.30"]
        }
      }
      cname_records = {}
      ns_records    = {}
      txt_records   = {}
    }
  }

  environment              = "prod"
  environment_number       = "001"
  logical_product_family   = "launch"
  logical_product_service  = "dns"
}
```

## Input Variables

### `dns_zones`

**Description**: Map of Azure Public DNS zones with their configuration and records

**Type**:
```hcl
map(object({
  zone_name           = string
  resource_group_name = string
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
```

**Default**: `{}`

## Outputs

### `zone_ids`

**Description**: Map of DNS zone names to their resource IDs

**Value**: `map(string)` - Zone resource IDs for cross-module references

### `zone_name_servers`

**Description**: Map of DNS zone names to their assigned name servers

**Value**: `map(list(string))` - Azure-assigned name servers for DNS delegation

## Supported DNS Record Types

- **A**: IPv4 address record
- **CNAME**: Canonical name record
- **NS**: Name server record
- **TXT**: Text record
<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 3.77, < 5.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_public_dns_zones"></a> [public\_dns\_zones](#module\_public\_dns\_zones) | terraform.registry.launch.nttdata.com/module_primitive/dns_zone/azurerm | ~> 1.1 |
| <a name="module_public_dns_records"></a> [public\_dns\_records](#module\_public\_dns\_records) | terraform.registry.launch.nttdata.com/module_primitive/public_dns_records/azurerm | ~> 1.1 |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_dns_zones"></a> [dns\_zones](#input\_dns\_zones) | Map of Azure Public DNS zones with their configuration and records | <pre>map(object({<br/>    zone_name           = string<br/>    resource_group_name = string<br/>    tags                = optional(map(string), {})<br/>    a_records = optional(map(object({<br/>      name    = string<br/>      ttl     = optional(number, 300)<br/>      records = list(string)<br/>      tags    = optional(map(string))<br/>    })), {})<br/>    cname_records = optional(map(object({<br/>      name   = string<br/>      ttl    = optional(number, 300)<br/>      record = optional(string)<br/>      tags   = optional(map(string))<br/>    })), {})<br/>    ns_records = optional(map(object({<br/>      name    = string<br/>      ttl     = optional(number, 3600)<br/>      records = list(string)<br/>      tags    = optional(map(string))<br/>    })), {})<br/>    delegated_ns_records = optional(map(object({<br/>      name     = string<br/>      zone_key = string<br/>      ttl      = optional(number, 3600)<br/>      tags     = optional(map(string))<br/>    })), {})<br/>    txt_records = optional(map(object({<br/>      name    = string<br/>      ttl     = optional(number, 300)<br/>      records = list(string)<br/>      tags    = optional(map(string))<br/>    })), {})<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_zone_ids"></a> [zone\_ids](#output\_zone\_ids) | Map of zone key to zone resource ID |
| <a name="output_zone_name_servers"></a> [zone\_name\_servers](#output\_zone\_name\_servers) | Map of zone key to list of name servers assigned by Azure |
| <a name="output_a_record_ids"></a> [a\_record\_ids](#output\_a\_record\_ids) | Map of generated A record key to DNS record ID |
| <a name="output_a_record_fqdns"></a> [a\_record\_fqdns](#output\_a\_record\_fqdns) | Map of generated A record key to DNS record FQDN |
| <a name="output_cname_record_ids"></a> [cname\_record\_ids](#output\_cname\_record\_ids) | Map of generated CNAME record key to DNS record ID |
| <a name="output_cname_record_fqdns"></a> [cname\_record\_fqdns](#output\_cname\_record\_fqdns) | Map of generated CNAME record key to DNS record FQDN |
| <a name="output_ns_record_ids"></a> [ns\_record\_ids](#output\_ns\_record\_ids) | Map of generated NS record key to DNS record ID |
| <a name="output_ns_record_fqdns"></a> [ns\_record\_fqdns](#output\_ns\_record\_fqdns) | Map of generated NS record key to DNS record FQDN |
| <a name="output_txt_record_ids"></a> [txt\_record\_ids](#output\_txt\_record\_ids) | Map of generated TXT record key to DNS record ID |
| <a name="output_txt_record_fqdns"></a> [txt\_record\_fqdns](#output\_txt\_record\_fqdns) | Map of generated TXT record key to DNS record FQDN |
<!-- END_TF_DOCS -->
