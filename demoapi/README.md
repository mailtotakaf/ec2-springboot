起動
```
./mvnw spring-boot:run
```
<br>
hello spring boot
```
curl http://localhost:8080/api/hello

curl http://localhost:8080/actuator/health
```
<br>
jar作成
```
./mvnw clean package
```
jar起動
```
java -jar target/demoapi-0.0.1-SNAPSHOT.jar
```
<br>
JarBucket作成
```
aws s3api create-bucket \
  --bucket <your-bucket-name> \
  --region ap-northeast-1 \
  --create-bucket-configuration LocationConstraint=ap-northeast-1
```
jar アップロード
```
aws s3 cp target/myapp.jar s3://<your-bucket-name>/myapp/myapp.jar
```