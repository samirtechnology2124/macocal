package com.macoprimeventures.macocalc

import android.app.Activity
import android.app.Instrumentation
import android.os.Bundle

class HistoryTest : Instrumentation() {
    override fun onCreate(arguments: Bundle?) {
        super.onCreate(arguments)
        start()
    }

    override fun onStart() {
        val name = "history-test.db"
        val context = targetContext
        context.deleteDatabase(name)
        var db = HistoryDb(context, name)
        try {
            for (i in 1..501) db.save("$i+1", (i+1).toString(), true)
            db.close()
            db = HistoryDb(context, name)
            val rows = db.list()
            check(rows.size == 500)
            check(rows.first()[1] == "501+1" && rows.first()[2] == "502")
            check(rows.last()[1] == "2+1")
            db.remove(rows.first()[0] as Long)
            check(db.list().size == 499)
            db.remove(null)
            check(db.list().isEmpty())
        } finally {
            db.close()
            context.deleteDatabase(name)
        }
        finish(Activity.RESULT_OK, Bundle().apply { putString("stream", "SQLite checks passed") })
    }
}