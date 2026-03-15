#!/usr/bin/env bash
set -euo pipefail

# ===== 設定 =====
STACK_NAME="springboot-ec2-api-alb"
APP_NAME="myapp"
S3_BUCKET="tak-springboot-artifacts-20260314"
S3_KEY="myapp/myapp.jar"
JAR_PATH="target/demoapi-0.0.1-SNAPSHOT.jar"
HEALTH_URL="https://api.comoyori.com/actuator/health"

# ===== 事前チェック =====
command -v aws >/dev/null 2>&1 || { echo "aws CLI が見つかりません"; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "curl が見つかりません"; exit 1; }

if [ ! -f "./mvnw" ]; then
  echo "./mvnw が見つかりません。プロジェクトルートで実行してください。"
  exit 1
fi

# ===== EC2 InstanceId を Stack から取得 =====
INSTANCE_ID="$(aws cloudformation describe-stack-resources \
  --stack-name "$STACK_NAME" \
  --query "StackResources[?ResourceType=='AWS::EC2::Instance'].PhysicalResourceId" \
  --output text)"

if [ -z "$INSTANCE_ID" ] || [ "$INSTANCE_ID" = "None" ]; then
  echo "EC2 InstanceId を取得できませんでした"
  exit 1
fi

echo "InstanceId: $INSTANCE_ID"

# ===== Build =====
echo "==> Maven build"
./mvnw clean package -DskipTests

if [ ! -f "$JAR_PATH" ]; then
  echo "jar が見つかりません: $JAR_PATH"
  exit 1
fi

# ===== Upload =====
echo "==> Upload to S3"
aws s3 cp "$JAR_PATH" "s3://${S3_BUCKET}/${S3_KEY}"

# ===== Deploy on EC2 via SSM =====
echo "==> Refresh jar on EC2 and restart service"

COMMAND_ID="$(aws ssm send-command \
  --instance-ids "$INSTANCE_ID" \
  --document-name "AWS-RunShellScript" \
  --comment "Deploy Spring Boot jar" \
  --parameters "commands=[
    \"set -e\",
    \"aws s3 cp s3://${S3_BUCKET}/${S3_KEY} /opt/${APP_NAME}/app.jar\",
    \"sudo systemctl restart ${APP_NAME}\",
    \"ok=0; for i in {1..24}; do if curl -fsS http://localhost:8080/actuator/health >/dev/null; then ok=1; break; fi; sleep 5; done; test \\\"$ok\\\" -eq 1\",
    \"sudo systemctl status ${APP_NAME} --no-pager\"
  ]" \
  --query "Command.CommandId" \
  --output text)"

if [ -z "$COMMAND_ID" ] || [ "$COMMAND_ID" = "None" ]; then
  echo "SSM send-command に失敗しました"
  exit 1
fi

echo "CommandId: $COMMAND_ID"

# ===== SSM 完了待ち =====
echo "==> Waiting for SSM command..."
if ! aws ssm wait command-executed \
  --command-id "$COMMAND_ID" \
  --instance-id "$INSTANCE_ID"; then
  echo "==> SSM command failed, fetching details..."
  aws ssm list-command-invocations \
    --command-id "$COMMAND_ID" \
    --details \
    --output json
  exit 1
fi
aws ssm wait command-executed \
  --command-id "$COMMAND_ID" \
  --instance-id "$INSTANCE_ID"

echo "==> SSM command result"
aws ssm get-command-invocation \
  --command-id "$COMMAND_ID" \
  --instance-id "$INSTANCE_ID" \
  --query "{Status:Status,Stdout:StandardOutputContent,Stderr:StandardErrorContent}" \
  --output json

# ===== 外形監視 =====
echo "==> External health check"
curl -f "$HEALTH_URL"
echo
echo "Deploy completed successfully"