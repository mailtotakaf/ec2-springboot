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