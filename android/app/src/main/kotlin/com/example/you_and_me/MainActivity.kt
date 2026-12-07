package com.example.you_and_me

import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity

// FragmentActivity: lo exige el diálogo de huella o rostro.
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // La lista de apps recientes no muestra lo que había en pantalla.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false) // las capturas de pantalla siguen funcionando
        } else {
            // Antes de Android 13 la única forma es esta, que además impide las capturas.
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }
}
