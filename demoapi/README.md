起動
```
./mvnw spring-boot:run
```
<br>
hello spring boot
```
curl http://localhost:8080/api/hello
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