# Picked up automatically by the Flutter Gradle plugin for release builds.

# AGP 9 turns on R8 strict full mode: `-keep class X` no longer keeps X's
# no-arg constructor. Older Room keep rules (pulled in via WorkManager, used by
# Firebase / Google Mobile Ads) rely on the old behavior, so R8 stripped
# WorkDatabase_Impl's constructor and the app crashed on launch in
# androidx.startup.InitializationProvider ("Failed to create an instance of
# class androidx.work.impl.WorkDatabase").
-keep class * extends androidx.room.RoomDatabase { <init>(); }
