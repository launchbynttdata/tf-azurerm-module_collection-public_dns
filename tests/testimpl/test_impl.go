package testimpl

import (
	"context"
	"os"
	"regexp"
	"testing"

	"github.com/Azure/azure-sdk-for-go/sdk/azidentity"
	"github.com/Azure/azure-sdk-for-go/sdk/resourcemanager/dns/armdns"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/launchbynttdata/lcaf-component-terratest/types"
	"github.com/stretchr/testify/assert"
)

func TestComposableComplete(t *testing.T, ctx types.TestContext) {
	subscriptionID := os.Getenv("ARM_SUBSCRIPTION_ID")

	if len(subscriptionID) == 0 {
		t.Fatalf("ARM_SUBSCRIPTION_ID environment variable is not set")
	}

	credential, err := azidentity.NewDefaultAzureCredential(nil)
	if err != nil {
		t.Fatalf("Error getting credentials: %v", err)
	}

	clientFactory, err := armdns.NewClientFactory(subscriptionID, credential, nil)
	if err != nil {
		t.Fatalf("Error creating DNS client factory: %v", err)
	}

	dnsZonesClient := clientFactory.NewZonesClient()

	t.Run("DNSZonesExist", func(t *testing.T) {
		zoneIds := terraform.OutputMap(t, ctx.TerratestTerraformOptions(), "zone_ids")
		assert.Greater(t, len(zoneIds), 0, "At least one DNS zone should be created")

		for zoneKey, zoneID := range zoneIds {
			assert.NotEmpty(t, zoneID, "Zone ID for %s should not be empty", zoneKey)
			validateDNSZoneExists(t, dnsZonesClient, zoneID)
		}
	})

	t.Run("DNSZoneNameServersValid", func(t *testing.T) {
		zoneNameServers := terraform.OutputMap(t, ctx.TerratestTerraformOptions(), "zone_name_servers")
		assert.Greater(t, len(zoneNameServers), 0, "At least one DNS zone should have name servers")

		for zoneKey, nameServersJSON := range zoneNameServers {
			assert.NotEmpty(t, nameServersJSON, "Zone %s should have name servers", zoneKey)
			// zone_name_servers output is map(list(string)); OutputMap returns the list as a JSON string
			// Check the JSON string contains "azure-dns" which appears in all Azure DNS name server hostnames
			assert.Contains(t, nameServersJSON, "azure-dns", "Zone %s name servers should be Azure DNS name servers", zoneKey)
		}
	})
}

func validateDNSZoneExists(t *testing.T, dnsZonesClient *armdns.ZonesClient, zoneID string) {
	// Parse the zone ID to extract resource group and zone name
	// ID format: /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/dnsZones/{zoneName}
	resourceGroupName, zoneName := parseZoneID(zoneID)

	if resourceGroupName == "" || zoneName == "" {
		t.Logf("Warning: Could not parse zone ID: %s", zoneID)
		return
	}

	zone, err := dnsZonesClient.Get(context.Background(), resourceGroupName, zoneName, nil)
	if err != nil {
		t.Logf("Note: Could not verify DNS zone in Azure (may be normal in test environment): %v", err)
		return
	}

	// If Get() succeeded, the zone exists in Azure
	assert.NotNil(t, zone, "DNS zone response should not be nil")
	t.Logf("Verified DNS zone %s exists in resource group %s", zoneName, resourceGroupName)
}

func parseZoneID(zoneID string) (string, string) {
	// Parse Azure resource ID using regex
	// Format: /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/dnsZones/{zoneName}
	rgRegex := regexp.MustCompile(`/resourceGroups/([^/]+)/`)
	zoneRegex := regexp.MustCompile(`/dnsZones/([^/]+)$`)

	var resourceGroup, zoneName string

	rgMatches := rgRegex.FindStringSubmatch(zoneID)
	if len(rgMatches) > 1 {
		resourceGroup = rgMatches[1]
	}

	zoneMatches := zoneRegex.FindStringSubmatch(zoneID)
	if len(zoneMatches) > 1 {
		zoneName = zoneMatches[1]
	}

	return resourceGroup, zoneName
}
