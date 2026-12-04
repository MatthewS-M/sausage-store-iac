package terratest

import (
	"context"
	"testing"
	"time"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"github.com/yandex-cloud/go-genproto/yandex/cloud/compute/v1"
)

// TestVirtualMachineAvailability проверяет, что ВМ dev и prod созданы с ожидаемыми именами, запущены и доступны по SSH-порту.
func TestVirtualMachineAvailability(t *testing.T) {
	opts := terraformOptions(t)
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Minute)
	defer cancel()
	sdk := newSDK(t, ctx)

	cases := []struct {
		env          string
		expectedName string
	}{
		{"dev", "sausage-store-vm-dev"},
		{"prod", "sausage-store-vm-prod"},
	}

	for _, tc := range cases {
		t.Run(tc.env, func(t *testing.T) {
			id := terraform.Output(t, opts, "vm_"+tc.env+"_id")
			ip := terraform.Output(t, opts, "vm_"+tc.env+"_external_ip")
			require.NotEmpty(t, ip, "VM %s has no external IP", tc.env)

			instance, err := sdk.Compute().Instance().Get(ctx, &compute.GetInstanceRequest{InstanceId: id})
			require.NoError(t, err)
			assert.Equal(t, tc.expectedName, instance.GetName())
			assert.Equal(t, compute.Instance_RUNNING, instance.GetStatus())

			assert.NoError(t, waitTCP(ip, 22, 3*time.Minute), "VM %s is not reachable", tc.env)
		})
	}
}
