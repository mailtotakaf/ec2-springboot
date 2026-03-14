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