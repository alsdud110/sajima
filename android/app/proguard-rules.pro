# 카카오맵 SDK(v2): 네이티브 엔진(libK3fAndroid.so)이 JNI로 클래스·필드를 이름으로 찾는다.
# release 빌드의 R8이 이름을 바꾸거나 지우면 지도 화면을 여는 순간 앱이 죽는다.
-keep class com.kakao.vectormap.** { *; }
-keep interface com.kakao.vectormap.** { *; }
-keep class com.kakao.sdk.** { *; }
-dontwarn com.kakao.vectormap.**
-dontwarn com.kakao.sdk.**
