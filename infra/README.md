https://chatgpt.com/c/69b4ecd5-3124-83a6-8071-8b0b1df8eff7

### create-key-pair
```
aws ec2 create-key-pair \
  --key-name tak-ec2-key \
  --query 'KeyMaterial' \
  --output text > tak-ec2-key.pem
```

秘密鍵600にする
```
mkdir -p ~/.ssh
cp secret/tak-ec2-key.pem ~/.ssh/tak-ec2-key.pem
chmod 600 ~/.ssh/tak-ec2-key.pem
```
EC2接続
```
ssh -i ~/.ssh/tak-ec2-key.pem ec2-user@<PublicIp>
```
ログ確認
```
sudo systemctl status myapp
```
app.jarあるか確認
```
ls -l /opt/myapp
## ポート確認
sudo ss -tulnp | grep 8080
```

==============================
### ec2-springboot-alb-ssm-cw.yaml
```
aws cloudformation deploy \
  --template-file ec2-springboot-alb-ssm-cw.yaml \
  --stack-name springboot-ec2-api-alb \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides \
    VpcId=<Your-VPC-ID> \
    PublicSubnet1=<YourPublicSubnet1> \
    PublicSubnet2=<YourPublicSubnet2> \
    KeyName=<YourKeyName> \
    JarBucket=<YourS3BucketName> \
    JarKey=myapp/myapp.jar
```

```
aws ssm start-session --target <EC2インスタンスID>

# 入ったら
sudo systemctl status myapp
# ログ確認
sudo journalctl -u myapp -n 50 --no-pager
# アプリログ
sudo tail -n 100 /var/log/myapp/application.log
# 中から確認
curl http://localhost:8080/actuator/health
# 外から確認（HTTPS）
curl https://api.<Your-Domain>.com/actuator/health
# ブラウザで
https://api.comoyori.com/actuator/health
```

====================== RDS追加
デプロイ後の確認
```
# endpoint を確認
aws cloudformation describe-stacks \
  --stack-name springboot-ec2-api-alb \
  --query 'Stacks[0].Outputs'

aws ssm start-session --target <EC2インスタンスID>
sudo dnf install -y postgresql17
psql "host=<DB_ENDPOINT> port=5432 dbname=appdb user=appuser sslmode=require"
```
TODO:
- DB subnet group を private subnet にする
- DbPassword の直パラメータ渡しをやめて Secrets Manager に寄せる
- EC2 と RDS を private 寄りに整理する

=============Flyway追加
```
aws cloudformation deploy \
  --template-file ec2-springboot-alb-ssm-cw.yaml \
  --stack-name springboot-ec2-api-alb \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides \
    VpcId=<Your-VPC-ID> \
    PublicSubnet1=<Your-> \
    PublicSubnet2=<Your-> \
    KeyName=tak-ec2-key \
    JarBucket=<Your-> \
    JarKey=myapp/myapp.jar \
    DomainName=api.<Your->.com \
    HostedZoneId=<Your-> \
    DbName=appdb \
    DbUsername=appuser \
    DbPassword='<Your->' \
    DbInstanceClass=db.t4g.micro


./mvnw clean package -DskipTests
aws s3 cp target/demoapi-0.0.1-SNAPSHOT.jar s3://<Your->-20260314/myapp/myapp.jar

aws ssm start-session --target <Your->

sudo journalctl -u myapp -n 100 --no-pager


sudo dnf install -y postgresql17
psql "host=<Your->.ap-northeast-1.rds.amazonaws.com port=5432 dbname=appdb user=appuser sslmode=require"

aws s3 cp s3://${JarBucket}/${JarKey} /opt/myapp/app.jar

sudo tail -n 100 /var/log/myapp/application.log

curl http://localhost:8080/db-check
```