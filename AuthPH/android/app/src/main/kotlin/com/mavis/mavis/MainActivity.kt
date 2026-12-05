package com.mavis.mavis

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
    private var cryptoHandler: HardwareCryptoHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        cryptoHandler = HardwareCryptoHandler(this).also {
            it.register(flutterEngine.dartExecutor.binaryMessenger)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        cryptoHandler?.dispose()
        cryptoHandler = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
