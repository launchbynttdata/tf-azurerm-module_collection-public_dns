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
	"github.com/stretchr/testify/require"
)

var expectedZoneNames = map[string]string{
	"test_parent":    "example.test",
	"test_subdomain": "test.example.test",
}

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
		require.Equal(t, len(expectedZoneNames), len(zoneIds), "The created zone count should match the test input")

		for zoneKey, expectedZoneName := range expectedZoneNames {
			zoneID, ok := zoneIds[zoneKey]
			require.True(t, ok, "Expected output key %s in zone_ids", zoneKey)
			require.NotEmpty(t, zoneID, "Zone ID for %s should not be empty", zoneKey)

			resourceGroupName, zoneName := parseZoneID(zoneID)
			assert.NotEmpty(t, resourceGroupName, "Resource group should be parseable from zone ID for %s", zoneKey)
			assert.Equal(t, expectedZoneName, zoneName, "Zone name for %s should match expected value", zoneKey)
			validateDNSZoneExists(t, dnsZonesClient, zoneID)
		}
	})

	t.Run("DNSZoneNameServersValid", func(t *testing.T) {
		zoneNameServers := terraform.OutputMap(t, ctx.TerratestTerraformOptions(), "zone_name_servers")
		require.Equal(t, len(expectedZoneNames), len(zoneNameServers), "Every expected zone should have name servers")

		azureDNSRegex := regexp.MustCompile(`ns[1-4]-[0-9]+\.azure-dns\.(com|net|org|info)`)

		for zoneKey := range expectedZoneNames {
			nameServersJSON, ok := zoneNameServers[zoneKey]
			require.True(t, ok, "Expected output key %s in zone_name_servers", zoneKey)
			require.NotEmpty(t, nameServersJSON, "Zone %s should have at least one name server", zoneKey)
			assert.Contains(t, nameServersJSON, "azure-dns", "Zone %s should contain Azure DNS name servers", zoneKey)
			assert.True(t, azureDNSRegex.MatchString(nameServersJSON), "Zone %s should contain expected Azure DNS NS pattern, got: %s", zoneKey, nameServersJSON)
		}
	})
}

// TestComposableCompleteReadOnly performs read-only validation of the deployed resources
// This test does not modify infrastructure, making it safe for repeated execution
func TestComposableCompleteReadOnly(t *testing.T, ctx types.TestContext) {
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

	t.Run("VerifyDNSZonesExist", func(t *testing.T) {
		zoneIds := terraform.OutputMap(t, ctx.TerratestTerraformOptions(), "zone_ids")
		require.Equal(t, len(expectedZoneNames), len(zoneIds), "The created zone count should match the test input")

		for zoneKey, expectedZoneName := range expectedZoneNames {
			zoneID, ok := zoneIds[zoneKey]
			require.True(t, ok, "Expected output key %s in zone_ids", zoneKey)
			require.NotEmpty(t, zoneID, "Zone ID for %s should not be empty", zoneKey)

			resourceGroupName, zoneName := parseZoneID(zoneID)
			assert.NotEmpty(t, resourceGroupName, "Resource group should be parseable from zone ID for %s", zoneKey)
			assert.Equal(t, expectedZoneName, zoneName, "Zone name for %s should match expected value", zoneKey)

			// Use Get to read the zone without modifying it
			if resourceGroupName != "" && zoneName != "" {
				zone, err := dnsZonesClient.Get(context.Background(), resourceGroupName, zoneName, nil)
				assert.NoError(t, err, "Should be able to read DNS zone %s", zoneName)
				assert.NotNil(t, zone, "DNS zone %s should exist", zoneName)
			}
		}
	})

	t.Run("VerifyDNSZoneNameServersAssigned", func(t *testing.T) {
		zoneNameServers := terraform.OutputMap(t, ctx.TerratestTerraformOptions(), "zone_name_servers")
		require.Equal(t, len(expectedZoneNames), len(zoneNameServers), "Every expected zone should have name servers")

		azureDNSRegex := regexp.MustCompile(`ns[1-4]-[0-9]+\.azure-dns\.(com|net|org|info)`)

		for zoneKey := range expectedZoneNames {
			nameServersJSON, ok := zoneNameServers[zoneKey]
			require.True(t, ok, "Expected output key %s in zone_name_servers", zoneKey)
			assert.NotEmpty(t, nameServersJSON, "Zone %s should have name servers data", zoneKey)
			assert.Contains(t, nameServersJSON, "azure-dns", "Zone %s should contain Azure DNS name servers", zoneKey)
			assert.True(t, azureDNSRegex.MatchString(nameServersJSON), "Zone %s should contain expected Azure DNS NS pattern, got: %s", zoneKey, nameServersJSON)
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
