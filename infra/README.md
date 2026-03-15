https://chatgpt.com/c/69b4ecd5-3124-83a6-8071-8b0b1df8eff7

### create-key-pair
```
aws ec2 create-key-pair \
  --key-name tak-ec2-key \
  --query 'KeyMaterial' \
  --output text > tak-ec2-key.pem

chmod 400 tak-ec2-key.pem
```

### デプロイ
```
aws cloudformation deploy \
  --template-file ec2-springboot.yaml \
  --stack-name springboot-ec2-api \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides \
    KeyName=your-keypair \
    VpcId=vpc-xxxxxxxx \
    SubnetId=subnet-xxxxxxxx \
    MyIp=YOUR_GLOBAL_IP/32 \
    JarBucket=your-bucket \
    JarKey=myapp/myapp.jar
```
### デプロイ確認
```
aws cloudformation describe-stacks \
  --stack-name springboot-ec2-api \
  --query 'Stacks[0].Outputs'
```
### API疎通確認(8080直公開)
PublicIp、ApiUrl確認
```
aws cloudformation describe-stacks \
  --stack-name springboot-ec2-api \
  --query 'Stacks[0].Outputs'
```
```
curl http://<PublicIp>:8080/api/hello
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
1. EC2 の 8080 を世界に公開していない
2. 22番を開けていない
3. CloudWatch Logs に2種類送る
4. cfn-signal を入れている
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
# localhost 健康確認
curl http://localhost:8080/actuator/health

# 外から確認（HTTPS）
curl https://api.<Your-Domain>.com/actuator/health
```
===========更新
中から確認
```
aws ssm start-session --target <EC2インスタンスID>

sudo systemctl status myapp

sudo journalctl -u myapp -n 50 --no-pager
sudo tail -n 100 /var/log/myapp/application.log
curl http://localhost:8080/actuator/health
```
外から確認
```
curl https://api.<Your-Domain>/actuator/health
curl -I http://api.<Your-Domain>
curl -I https://api.<Your-Domain>
dig api.<Your-Domain>
openssl s_client -connect api.<Your-Domain>:443 -servername api.<Your-Domain>
```
ブラウザで
```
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