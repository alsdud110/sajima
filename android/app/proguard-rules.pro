# 카카오맵 SDK(v2): 네이티브 엔진(libK3fAndroid.so)이 JNI로 클래스·필드를 이름으로 찾는다.
# release 빌드의 R8이 이름을 바꾸거나 지우면 지도 화면을 여는 순간 앱이 죽는다.
-keep class com.kakao.vectormap.** { *; }
-keep interface com.kakao.vectormap.** { *; }
-keep class com.kakao.sdk.** { *; }
-dontwarn com.kakao.vectormap.**
-dontwarn com.kakao.sdk.**

# WorkManager / Room (AdMob이 끌고 옴): Room은 생성된 *_Impl 클래스를 리플렉션(no-arg 생성자)으로 만든다.
# R8 full mode가 생성자를 지우면 release 앱이 켜지자마자 죽는다(2026-12-31 에뮬레이터에서 확인).
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
