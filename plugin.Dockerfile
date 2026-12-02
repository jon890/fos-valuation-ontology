# 워크벤치 Hermes 플러그인(plugin/)만 담는 이미지다. 실행 명령은 없다.
# 홈서버는 이 이미지에서 /plugin/ 을 꺼내 쓴다(docker create <이미지> x 뒤 docker cp).
# 빌드 문맥은 plugin/ 디렉터리다: docker build -f plugin.Dockerfile plugin
FROM scratch
COPY . /plugin/
