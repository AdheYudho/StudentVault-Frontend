package com.example.student_vault // Sesuaikan jika nama package-mu berbeda

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity

// [SECURITY P1] Menggunakan FlutterFragmentActivity agar Biometrik bisa menyala
class MainActivity: FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // [SECURITY P7] Native Screenshot & Screen Recording Protection
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
}