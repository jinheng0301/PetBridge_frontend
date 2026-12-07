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

// Colours of the app's cabin (RoomBackdropPainter, the name tags).
private val wall = ColorProvider(Color(0xFFF6E4CC))
private val ink = ColorProvider(Color(0xFF5A4636))
private val muted = ColorProvider(Color(0xFF9A8572))
private val tag = ColorProvider(Color.White)
private val divider = ColorProvider(Color(0xFFEBC3B8))

/**
 * The medium (4×2) PetBridge widget (F5b spec 6.5). It only lays out the
 * `widget_view` JSON the app wrote; it decides and translates nothing.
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
        val open = open(context, view.rooms.firstOrNull()?.roomId)
        Column(
            modifier = GlanceModifier
                .fillMaxSize()
                .background(wall)
                .cornerRadius(20.dp)
                .padding(horizontal = 12.dp, vertical = 10.dp),
        ) {
            when (view.state) {
                WidgetView.SOLO -> Solo(context, view, open)
                WidgetView.ONE_ROOM -> OneRoom(context, view, open)
                WidgetView.TWO_ROOMS -> TwoRooms(context, view)
                else -> SignedOut(context, view, open(context, null))
            }
        }
    }

    @Composable
    private fun Header(title: String, updated: String) {
        Row(
            modifier = GlanceModifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                title,
                maxLines = 1,
                style = TextStyle(color = ink, fontSize = 13.sp, fontWeight = FontWeight.Medium),
                modifier = GlanceModifier.defaultWeight(),
            )
            Text(updated, maxLines = 1, style = TextStyle(color = muted, fontSize = 11.sp))
        }
    }

    @Composable
    private fun ColumnScope.Solo(context: Context, view: WidgetView, open: Action) {
        Header("", view.updated)
        Column(
            modifier = GlanceModifier.fillMaxWidth().defaultWeight().clickable(open),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Image(pet(context, view.mePet, "pet_default_sleep"), null, GlanceModifier.size(64.dp))
            Text(view.soloText, maxLines = 1, style = TextStyle(color = muted, fontSize = 12.sp))
        }
    }

    @Composable
    private fun ColumnScope.OneRoom(context: Context, view: WidgetView, open: Action) {
        val room = view.rooms.first()
        Header(room.title, view.updated)
        Box(
            modifier = GlanceModifier.fillMaxWidth().defaultWeight().clickable(open),
            contentAlignment = Alignment.Center,
        ) {
            Image(
                ImageProvider(R.drawable.widget_rug),
                null,
                GlanceModifier.fillMaxSize().padding(vertical = 4.dp),
                contentScale = ContentScale.FillBounds,
            )
            Row(verticalAlignment = Alignment.Bottom) {
                room.members.forEach { Pet(context, it.pet, it.name) }
                Pet(context, view.mePet, null)
            }
        }
        val letter = room.letter
        if (letter != null) {
            Row(
                modifier = GlanceModifier
                    .fillMaxWidth()
                    .background(tag)
                    .cornerRadius(10.dp)
                    .padding(horizontal = 8.dp, vertical = 4.dp)
                    .clickable(open),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    "✉ $letter",
                    maxLines = 1,
                    style = TextStyle(color = ink, fontSize = 12.sp),
                    modifier = GlanceModifier.defaultWeight(),
                )
                Text(room.letterTime ?: "", style = TextStyle(color = muted, fontSize = 11.sp))
            }
        }
    }

    // Five 42 dp columns (4 members + the user, 210 dp) fit the 226 dp
    // inside the narrowest 4×2 widget.
    @Composable
    private fun Pet(context: Context, pet: String?, name: String?) {
        Column(
            modifier = GlanceModifier.width(42.dp).padding(horizontal = 1.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Image(pet(context, pet, "pet_default_awake"), null, GlanceModifier.size(40.dp))
            if (name != null) {
                Text(
                    name,
                    maxLines = 1,
                    style = TextStyle(color = ink, fontSize = 10.sp),
                    modifier = GlanceModifier
                        .background(tag)
                        .cornerRadius(8.dp)
                        .padding(horizontal = 3.dp)
                        .fillMaxWidth(),
                )
            }
        }
    }

    @Composable
    private fun ColumnScope.TwoRooms(context: Context, view: WidgetView) {
        Header("PetBridge", view.updated)
        Spacer(GlanceModifier.height(4.dp))
        view.rooms.forEachIndexed { i, room ->
            if (i > 0) {
                Spacer(
                    GlanceModifier.fillMaxWidth().height(1.dp).background(divider),
                )
            }
            Column(
                modifier = GlanceModifier
                    .fillMaxWidth()
                    .defaultWeight()
                    .padding(vertical = 2.dp)
                    .clickable(open(context, room.roomId)),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Row(modifier = GlanceModifier.fillMaxWidth()) {
                    Text(
                        room.title,
                        maxLines = 1,
                        style = TextStyle(color = ink, fontSize = 12.sp, fontWeight = FontWeight.Medium),
                        modifier = GlanceModifier.defaultWeight(),
                    )
                    Text(room.summary, maxLines = 1, style = TextStyle(color = muted, fontSize = 11.sp))
                }
                Row(modifier = GlanceModifier.fillMaxWidth()) {
                    Text(
                        "✉ ${room.letter ?: ""}",
                        maxLines = 1,
                        style = TextStyle(color = ink, fontSize = 11.sp),
                        modifier = GlanceModifier.defaultWeight(),
                    )
                    Text(room.letterTime ?: "", style = TextStyle(color = muted, fontSize = 11.sp))
                }
            }
        }
    }

    @Composable
    private fun SignedOut(context: Context, view: WidgetView, open: Action) {
        Column(
            modifier = GlanceModifier.fillMaxSize().clickable(open),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Image(ImageProvider(R.drawable.pet_default_sleep), null, GlanceModifier.size(56.dp))
            Text(view.signedOutText, maxLines = 1, style = TextStyle(color = ink, fontSize = 12.sp))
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
