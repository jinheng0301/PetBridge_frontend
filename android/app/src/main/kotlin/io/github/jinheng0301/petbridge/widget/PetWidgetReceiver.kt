package io.github.jinheng0301.petbridge.widget

import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver

/** Named in the manifest and in Dart's `petWidgetReceiver`. */
class PetWidgetReceiver : HomeWidgetGlanceWidgetReceiver<PetWidget>() {
    override val glanceAppWidget = PetWidget()
}
