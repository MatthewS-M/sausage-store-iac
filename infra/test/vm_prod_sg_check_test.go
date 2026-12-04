package terratest

import (
	"context"
	"testing"
	"time"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"github.com/yandex-cloud/go-genproto/yandex/cloud/compute/v1"
	"github.com/yandex-cloud/go-genproto/yandex/cloud/vpc/v1"
)

// TestProdVMHasSecurityGroup проверяет, что у prod-ВМ есть группа безопасности, её имя совпадает с описанным в Terraform,
// а входящие правила открывают только порты 22, 80 и 8200 (80 — Vault для backend из Kubernetes).
func TestProdVMHasSecurityGroup(t *testing.T) {
	opts := terraformOptions(t)
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Minute)
	defer cancel()
	sdk := newSDK(t, ctx)

	vmID := terraform.Output(t, opts, "vm_prod_id")
	sgID := terraform.Output(t, opts, "security_group_id")
	sgName := terraform.Output(t, opts, "security_group_name")

	instance, err := sdk.Compute().Instance().Get(ctx, &compute.GetInstanceRequest{InstanceId: vmID})
	require.NoError(t, err)
	require.NotEmpty(t, instance.GetNetworkInterfaces(), "prod VM has no network interfaces")

	attached := instance.GetNetworkInterfaces()[0].GetSecurityGroupIds()
	require.Contains(t, attached, sgID, "security group is not attached to prod VM")

	sg, err := sdk.VPC().SecurityGroup().Get(ctx, &vpc.GetSecurityGroupRequest{SecurityGroupId: sgID})
	require.NoError(t, err)
	assert.Equal(t, "sausage-store-sg", sg.GetName())
	assert.Equal(t, sgName, sg.GetName())

	ingressPorts := map[int64]bool{}
	for _, rule := range sg.GetRules() {
		if rule.GetDirection() == vpc.SecurityGroupRule_INGRESS {
			ingressPorts[rule.GetPorts().GetFromPort()] = true
		}
	}
	assert.Equal(t, map[int64]bool{22: true, 80: true, 8200: true}, ingressPorts)
}
