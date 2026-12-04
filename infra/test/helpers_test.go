package terratest

import (
	"context"
	"fmt"
	"net"
	"testing"
	"time"

	"github.com/gruntwork-io/terratest/modules/terraform"
	ycsdk "github.com/yandex-cloud/go-sdk"
	"github.com/yandex-cloud/go-sdk/iamkey"
)

// terraformOptions указывает на каталог infra, где уже выполнены init и apply.
func terraformOptions(t *testing.T) *terraform.Options {
	return terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "..",
		NoColor:      true,
	})
}

// newSDK создаёт клиент Yandex Cloud по ключу сервисного аккаунта, который CI кладёт в infra/authorized_key.json.
func newSDK(t *testing.T, ctx context.Context) *ycsdk.SDK {
	key, err := iamkey.ReadFromJSONFile("../authorized_key.json")
	if err != nil {
		t.Fatalf("read authorized_key.json: %v", err)
	}
	creds, err := ycsdk.ServiceAccountKey(key)
	if err != nil {
		t.Fatalf("build credentials: %v", err)
	}
	sdk, err := ycsdk.Build(ctx, ycsdk.Config{Credentials: creds})
	if err != nil {
		t.Fatalf("build SDK: %v", err)
	}
	return sdk
}

// waitTCP ждёт, пока на адресе откроется TCP-порт: ICMP может быть закрыт группой безопасности.
func waitTCP(address string, port int, timeout time.Duration) error {
	deadline := time.Now().Add(timeout)
	target := net.JoinHostPort(address, fmt.Sprint(port))
	var lastErr error
	for time.Now().Before(deadline) {
		conn, err := net.DialTimeout("tcp", target, 5*time.Second)
		if err == nil {
			conn.Close()
			return nil
		}
		lastErr = err
		time.Sleep(5 * time.Second)
	}
	return fmt.Errorf("%s is not reachable: %v", target, lastErr)
}
