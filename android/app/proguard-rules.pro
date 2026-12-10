# WorkManager crea su base de datos por reflexión: R8 no debe quitar sus constructores.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class androidx.work.** { *; }
