package io.github.jinheng0301.petbridge.widget

import android.annotation.SuppressLint
import android.content.Context
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.action.Action
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.ColumnScope
import androidx.glance.layout.ContentScale
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import es.antonborri.home_widget.actionStartActivity
import io.github.jinheng0301.petbridge.MainActivity
import io.github.jinheng0301.petbridge.R

// Name tags and letter bubbles: white with the app's brown ink.
private val tag = ColorProvider(Color.White)
private val tagInk = ColorProvider(Color(0xFF5A4636))
private val tagMuted = ColorProvider(Color(0xFF9A8572))

/** Text colours on the day or night sky (F5b spec 11). */
private class Palette(night: Boolean) {
    val ink = ColorProvider(if (night) Color(0xFFF1EFE8) else Color(0xFF5A4636))
    val muted = ColorProvider(if (night) Color(0xFFD3D1C7) else Color(0xFF9A8572))
    val divider = ColorProvider(if (night) Color(0xFF4A5A8A) else Color(0xFFEBC3B8))
}

/**
 * The medium (4×2) PetBridge widget (F5b spec 6.5, 11). It only lays out
 * the `widget_view` JSON the app wrote; it decides and translates nothing.
 */
class PetWidget : GlanceAppWidget() {
    override val stateDefinition = HomeWidgetGlanceStateDefinition()
    override val sizeMode = SizeMode.Single

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val state = currentState<HomeWidgetGlanceState>()
            val view = WidgetView.parse(state.preferences.getString("widget_view", null))
            Content(context, view)
        }
    }

    @Composable
    private fun Content(context: Context, view: WidgetView) {
        val night = view.scene != WidgetView.DAY
        val p = Palette(night)
        Box(modifier = GlanceModifier.fillMaxSize().cornerRadius(20.dp)) {
            Image(
                ImageProvider(if (night) R.drawable.widget_sky_night else R.drawable.widget_sky_day),
                null,
                GlanceModifier.fillMaxSize(),
                contentScale = ContentScale.Crop,
            )
            Column(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .padding(horizontal = 12.dp, vertical = 8.dp),
            ) {
                when (view.state) {
                    WidgetView.SOLO -> Solo(context, view, p)
                    WidgetView.ONE_ROOM -> OneRoom(context, view, p)
                    WidgetView.TWO_ROOMS -> TwoRooms(context, view, p)
                    else -> SignedOut(context, view, p)
                }
            }
        }
    }

    @Composable
    private fun Small(text: String, color: ColorProvider, modifier: GlanceModifier = GlanceModifier) {
        Text(text, maxLines = 1, style = TextStyle(color = color, fontSize = 10.sp), modifier = modifier)
    }

    @Composable
    private fun ColumnScope.Solo(context: Context, view: WidgetView, p: Palette) {
        // Top left: the moon is top right.
        Small(view.updated, p.muted)
        Column(
            modifier = GlanceModifier.fillMaxWidth().defaultWeight().clickable(open(context, null)),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Image(pet(context, view.mePet, "pet_default_sleep"), null, GlanceModifier.size(84.dp))
            Text(view.soloText, maxLines = 1, style = TextStyle(color = p.ink, fontSize = 12.sp))
        }
    }

    @Composable
    private fun ColumnScope.OneRoom(context: Context, view: WidgetView, p: Palette) {
        val room = view.rooms.first()
        val open = open(context, room.roomId)
        // Clear of the sun / moon in the top-right corner.
        Row(modifier = GlanceModifier.fillMaxWidth().padding(end = 60.dp)) {
            Text(
                room.title,
                maxLines = 1,
                style = TextStyle(color = p.ink, fontSize = 13.sp, fontWeight = FontWeight.Medium),
                modifier = GlanceModifier.defaultWeight(),
            )
            Small(view.updated, p.muted)
        }
        Box(
            modifier = GlanceModifier.fillMaxWidth().defaultWeight().clickable(open),
            contentAlignment = Alignment.Center,
        ) {
            Image(
                ImageProvider(R.drawable.widget_rug),
                null,
                GlanceModifier.fillMaxSize().padding(vertical = 6.dp),
                contentScale = ContentScale.FillBounds,
            )
            Row(verticalAlignment = Alignment.Bottom) {
                room.members.forEach { Pet(context, it.pet, it.name, 40, 42) }
                Pet(context, view.mePet, null, 40, 42)
            }
        }
        val letter = room.letter
        if (letter != null) {
            Row(
                modifier = GlanceModifier
                    .fillMaxWidth()
                    .background(tag)
                    .cornerRadius(10.dp)
                    .padding(horizontal = 8.dp, vertical = 3.dp)
                    .clickable(open),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    "✉ $letter",
                    maxLines = 1,
                    style = TextStyle(color = tagInk, fontSize = 11.sp),
                    modifier = GlanceModifier.defaultWeight(),
                )
                Small(room.letterTime ?: "", tagMuted)
            }
        }
    }

    /** A pet [size] dp tall in a [column] dp wide column, a name tag under it. */
    @Composable
    private fun Pet(context: Context, pet: String?, name: String?, size: Int, column: Int) {
        Column(
            modifier = GlanceModifier.width(column.dp).padding(horizontal = 1.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Image(pet(context, pet, "pet_default_awake"), null, GlanceModifier.size(size.dp))
            if (name != null) {
                Text(
                    name,
                    maxLines = 1,
                    style = TextStyle(color = tagInk, fontSize = 9.sp),
                    modifier = GlanceModifier
                        .background(tag)
                        .cornerRadius(6.dp)
                        .padding(horizontal = 3.dp)
                        .fillMaxWidth(),
                )
            }
        }
    }

    // Two rooms (spec 11, layout A): per room a line with the title and the
    // newest letter, then up to 4 pets with name tags; the update time sits
    // in the bottom-right corner, where the pets leave room.
    @Composable
    private fun ColumnScope.TwoRooms(context: Context, view: WidgetView, p: Palette) {
        Box(modifier = GlanceModifier.fillMaxWidth().defaultWeight()) {
            Column(modifier = GlanceModifier.fillMaxSize()) {
                view.rooms.forEachIndexed { i, room ->
                    if (i > 0) {
                        Spacer(GlanceModifier.fillMaxWidth().height(1.dp).background(p.divider))
                    }
                    Column(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .defaultWeight()
                            .padding(vertical = 2.dp)
                            .clickable(open(context, room.roomId)),
                    ) {
                        Row(modifier = GlanceModifier.fillMaxWidth()) {
                            Text(
                                room.title,
                                maxLines = 1,
                                style = TextStyle(color = p.ink, fontSize = 12.sp, fontWeight = FontWeight.Medium),
                                modifier = GlanceModifier.defaultWeight(),
                            )
                            val time = room.letterTime
                            Small(
                                if (time == null) room.letter ?: "" else "✉ ${room.letter} · $time",
                                p.muted,
                            )
                        }
                        Row(verticalAlignment = Alignment.Bottom) {
                            room.members.forEach { Pet(context, it.pet, it.name, 22, 40) }
                        }
                    }
                }
            }
            Box(modifier = GlanceModifier.fillMaxSize(), contentAlignment = Alignment.BottomEnd) {
                Small(view.updated, p.muted)
            }
        }
    }

    @Composable
    private fun ColumnScope.SignedOut(context: Context, view: WidgetView, p: Palette) {
        Column(
            modifier = GlanceModifier.fillMaxWidth().defaultWeight().clickable(open(context, null)),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Image(ImageProvider(R.drawable.pet_default_sleep), null, GlanceModifier.size(64.dp))
            Text(view.signedOutText, maxLines = 1, style = TextStyle(color = p.ink, fontSize = 12.sp))
        }
    }

    /** Opens the app on [roomId] (or home); read by Dart's WidgetLaunches. */
    private fun open(context: Context, roomId: String?): Action {
        val uri = if (roomId == null) "petbridge://widget" else "petbridge://widget?room=${Uri.encode(roomId)}"
        return actionStartActivity<MainActivity>(context, Uri.parse(uri))
    }

    /** The drawable called [name], or [fallback] if there is none. */
    @SuppressLint("DiscouragedApi")
    private fun pet(context: Context, name: String?, fallback: String): ImageProvider {
        val res = context.resources
        val id = name?.let { res.getIdentifier(it, "drawable", context.packageName) } ?: 0
        val use = if (id != 0) id else res.getIdentifier(fallback, "drawable", context.packageName)
        return ImageProvider(use)
    }
}
