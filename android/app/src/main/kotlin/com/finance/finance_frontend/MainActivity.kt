package com.finance.finance_frontend

import android.util.Log
import androidx.camera.core.CameraInfo
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val observed = mutableSetOf<CameraInfo>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "finance_tracker/camera")
            .setMethodCallHandler { call, result ->
                if (call.method != "observe") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                // Observe the plugin's shared provider. Never bind or open a second camera.
                val provider = ProcessCameraProvider.getInstance(this)
                provider.addListener({
                    try {
                        if (!isDestroyed) {
                            val cameras = provider.get().availableCameraInfos
                            Log.i("FinanceCamera", "CameraX discovered ${cameras.size} cameras")
                            cameras.forEach { info ->
                                if (observed.add(info)) {
                                    info.cameraState.observe(this) { state ->
                                        val error = state.error
                                        if (error == null) {
                                            Log.i("FinanceCamera", "Camera state: ${state.type}")
                                        } else {
                                            Log.e("FinanceCamera", "CameraX ${state.type} code=${error.code}", error.cause)
                                        }
                                    }
                                }
                            }
                        }
                        result.success(null)
                    } catch (failure: Exception) {
                        Log.e("FinanceCamera", "CameraX discovery failed", failure)
                        result.error("camera_discovery", failure.message, failure.cause?.toString())
                    }
                }, ContextCompat.getMainExecutor(this))
            }
    }
}
