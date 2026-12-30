package id.orrery.v4

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "id.orrery.v4/home_widget",
        ).setMethodCallHandler { call, result ->
            if (call.method == "update") {
                val data = mutableMapOf<String, String>()
                val raw = call.arguments as? Map<*, *>
                if (raw != null) {
                    for ((key, value) in raw) {
                        if (key is String && value is String) data[key] = value
                    }
                }
                OrreryHomeWidgetProvider.saveAndUpdate(applicationContext, data)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }
}
