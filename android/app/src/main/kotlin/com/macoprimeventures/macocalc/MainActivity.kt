package com.macoprimeventures.macocalc

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class HistoryDb(context: Context, name: String = "history.db") :
    SQLiteOpenHelper(context, name, null, 1) {
    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL("CREATE TABLE history(id INTEGER PRIMARY KEY AUTOINCREMENT, expression TEXT NOT NULL, result TEXT NOT NULL, timestamp INTEGER NOT NULL, degrees INTEGER NOT NULL)")
    }

    override fun onUpgrade(db: SQLiteDatabase, old: Int, new: Int) = Unit

    fun save(expression: String, result: String, degrees: Boolean) {
        val db = writableDatabase
        db.beginTransaction()
        try {
            db.insertOrThrow("history", null, ContentValues().apply {
                put("expression", expression)
                put("result", result)
                put("timestamp", System.currentTimeMillis())
                put("degrees", degrees)
            })
            db.execSQL("DELETE FROM history WHERE id NOT IN (SELECT id FROM history ORDER BY id DESC LIMIT 500)")
            db.setTransactionSuccessful()
        } finally {
            db.endTransaction()
        }
    }

    fun list() = readableDatabase.rawQuery("SELECT id,expression,result,timestamp,degrees FROM history ORDER BY id DESC", null).use { c ->
        buildList {
            while (c.moveToNext()) add(listOf(c.getLong(0), c.getString(1), c.getString(2), c.getLong(3), c.getInt(4) == 1))
        }
    }

    fun remove(id: Long?) = if (id == null) writableDatabase.delete("history", null, null)
        else writableDatabase.delete("history", "id=?", arrayOf(id.toString()))
}

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        // No generated plugins. Register only our private platform channel.
        val messenger = engine.dartExecutor.binaryMessenger
        val db = HistoryDb(applicationContext)
        val prefs = getSharedPreferences("display", Context.MODE_PRIVATE)
        MethodChannel(messenger, "com.macoprimeventures.macocalc/local",
            io.flutter.plugin.common.StandardMethodCodec.INSTANCE, messenger.makeBackgroundTaskQueue()
        ).setMethodCallHandler { call, reply ->
            try {
                when (call.method) {
                    "settings" -> reply.success(prefs.all)
                    "update" -> reply.success(prefs.edit()
                        .putInt("theme", call.argument<Int>("theme")!!)
                        .putInt("precision", call.argument<Int>("precision")!!)
                        .putBoolean("degrees", call.argument<Boolean>("degrees")!!).commit())
                    "history" -> reply.success(db.list())
                    "save" -> {
                        db.save(call.argument<String>("expression")!!, call.argument<String>("result")!!, call.argument<Boolean>("degrees")!!)
                        reply.success(null)
                    }
                    "delete" -> reply.success(db.remove((call.arguments as Number).toLong()))
                    "clear" -> reply.success(db.remove(null))
                    else -> reply.notImplemented()
                }
            } catch (_: Exception) {
                reply.error("storage", "Local storage unavailable", null)
            } finally {
                db.close()
            }
        }
    }
}