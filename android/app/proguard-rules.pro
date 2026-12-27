# Keep Flutter embedding & plugin registrant
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep audio_service & just_audio
-keep class com.ryanheise.audioservice.** { *; }
-keep class com.ryanheise.just_audio.** { *; }
-keep class com.ryanheise.audio_session.** { *; }

# Keep media_kit, flutter_js, isar
-keep class com.alexmercerind.** { *; }
-keep class io.abner.flutter_js.** { *; }
-keep class dev.isar.** { *; }

# Keep Glance / home_widget & Gson models
-keep class com.yours.pyromusic.** { *; }
-keep class es.antonborri.home_widget.** { *; }
-keepattributes Signature, *Annotation*
-keep class com.google.gson.** { *; }
