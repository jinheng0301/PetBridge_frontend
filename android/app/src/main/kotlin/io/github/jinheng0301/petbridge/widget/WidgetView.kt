package io.github.jinheng0301.petbridge.widget

import org.json.JSONObject

/** One member on the rug: drawable name, awake or asleep, label. */
data class MemberView(val pet: String, val awake: Boolean, val name: String)

data class RoomView(
    val roomId: String,
    val title: String,
    val members: List<MemberView>,
    val summary: String,
    val letter: String?,
    val letterTime: String?,
)

/**
 * What the Flutter side wrote under `widget_view` (F5b spec 6.2): already
 * worded and formatted, privacy mode applied. Anything unreadable or of
 * another version is drawn as signed out.
 */
data class WidgetView(
    val state: String,
    val updated: String,
    val mePet: String?,
    val rooms: List<RoomView>,
    val soloText: String,
    val signedOutText: String,
) {
    companion object {
        const val VERSION = 1
        const val SIGNED_OUT = "signed_out"
        const val SOLO = "solo"
        const val ONE_ROOM = "one_room"
        const val TWO_ROOMS = "two_rooms"

        private val fallback =
            WidgetView(SIGNED_OUT, "", null, emptyList(), "", "PetBridge")

        fun parse(raw: String?): WidgetView {
            if (raw == null) return fallback
            return try {
                val o = JSONObject(raw)
                if (o.optInt("v") != VERSION) return fallback
                val rooms = o.optJSONArray("rooms")
                WidgetView(
                    state = o.getString("state"),
                    updated = o.optString("updated"),
                    mePet = o.optNullableString("me_pet"),
                    rooms = List(rooms?.length() ?: 0) { i ->
                        val r = rooms!!.getJSONObject(i)
                        val members = r.optJSONArray("members")
                        RoomView(
                            roomId = r.getString("room_id"),
                            title = r.optString("title"),
                            members = List(members?.length() ?: 0) { j ->
                                val m = members!!.getJSONObject(j)
                                MemberView(
                                    m.getString("pet"),
                                    m.optBoolean("awake"),
                                    m.optString("name"),
                                )
                            },
                            summary = r.optString("summary"),
                            letter = r.optNullableString("letter"),
                            letterTime = r.optNullableString("letter_time"),
                        )
                    },
                    soloText = o.optString("solo_text"),
                    signedOutText = o.optString("signed_out_text", "PetBridge"),
                )
            } catch (e: Exception) {
                fallback
            }
        }

        private fun JSONObject.optNullableString(key: String): String? =
            if (isNull(key)) null else optString(key)
    }
}
