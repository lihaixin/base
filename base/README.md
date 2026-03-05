## 构建镜像

```
docker buildx build --platform linux/arm64,linux/amd64  -t lihaixin/base:base . --push
docker buildx build --platform linux/amd64 -t lihaixin/base:base . 
docker buildx build --platform linux/arm64 -t lihaixin/base:base . 
docker buildx build --platform linux/arm -t lihaixin/base:base .
docker buildx build --platform linux/386 -t lihaixin/base:base . 
```
## 版本

base 大更新
2025-7-5 add gen_no 自动算出NO
## 运行

```
docker pull lihaixin/base:base
docker stop base  && docker rm base 
docker run -itd \
--name base \
--restart=always \
lihaixin/base:latest


docker pull lihaixin/base:base
docker stop base  && docker rm base 
docker run -itd \
--privileged \
--pid=host \
--name base \
--restart=always \
--net=host \
lihaixin/base:latest

docker pull ikuaiapp/base:base.03
docker stop base  && docker rm base 
docker run -itd \
--name base \
--restart=always \
ikuaiapp/base:latest


docker pull ikuaiapp/base:base.04
docker stop base  && docker rm base 
docker run -itd \
--privileged \
--name base \
--restart=always \
-e DEBUG=4 \
ikuaiapp/base:latest

```

## 测试

### 会员

```
TTYD=0
QQ=1505099
export QQ
ntp

TTYD=1
QQ=1505099
export TTYD QQ 
ntp
```
### 非会员
```
ntp


```
### 计算方法
```
gen_no.sh <<< "000921001230128011"
一个整数除以9的余数（即模9）可以通过各位数字之和来快速计算，这是一种常见的“数算法”技巧，原理如下：

计算法则
将该整数的各位数字相加。
若结果大于等于9，继续将新得到的数的各位相加，直到结果小于9或等于9。
最终的结果就是这个整数除以9的余数。如果最终结果是9，则余数为0。
示例
示例1：计算 123456 除以 9 的余数
各位相加：1+2+3+4+5+6 = 21
继续相加：2+1 = 3
结果：余数为3
示例2：计算 98765432 除以 9 的余数
各位相加：9+8+7+6+5+4+3+2 = 44
继续相加：4+4 = 8
结果：余数为8
示例3：如果各位和是9或18或27等
比如 234234

各位相加：2+3+4+2+3+4 = 18
继续相加：1+8=9
结果为9，则余数为0
总结
任何一个整数除以9的余数等于它各位数字之和除以9的余数。

这种方法非常适合手算和验证校验码！
```
