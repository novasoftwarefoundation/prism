package org.novasoftwarefoundation.prism.checks

import android.graphics.Bitmap
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.material.icons.filled.Home
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asAndroidBitmap
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.junit4.v2.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.unit.dp
import java.io.File
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.novasoftwarefoundation.prism.Prism
import org.novasoftwarefoundation.prism.PrismNavigationBar
import org.novasoftwarefoundation.prism.PrismNavigationBarItem
import org.novasoftwarefoundation.prism.PrismTab
import org.novasoftwarefoundation.prism.PrismTabRow
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/**
 * The navigation bar and the tab row drawn on the JVM: the bar on its container color with
 * the selected item's pill, the row on its container color with the selected tab's line.
 * With PRISM_SNAPSHOTS set to a folder, each drawing is written there as a PNG.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], qualifiers = "w393dp-h852dp-xxhdpi")
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class NavigationTabsTest {
    @get:Rule
    val compose = createComposeRule()

    @Test
    fun drawsTheDesignsColors() {
        compose.setContent {
            Column(Modifier.width(393.dp)) {
                PrismTabRow(selectedTabIndex = 0, modifier = Modifier.testTag("tabs")) {
                    PrismTab(selected = true, onClick = {}) { Text("Profile") }
                    PrismTab(selected = false, onClick = {}) { Text("Payouts") }
                    PrismTab(selected = false, onClick = {}) { Text("Panl") }
                }
                PrismNavigationBar(Modifier.testTag("bar")) {
                    PrismNavigationBarItem(
                        selected = true,
                        onClick = {},
                        icon = { Icon(Icons.Filled.Home, contentDescription = null) },
                        label = { Text("Home") },
                    )
                    PrismNavigationBarItem(
                        selected = false,
                        onClick = {},
                        icon = { Icon(Icons.Filled.AccountCircle, contentDescription = null) },
                        label = { Text("Account") },
                    )
                }
            }
        }

        val tabs = draw("tabs")
        assertTrue("the row isn't grey5", tabs.has(Prism.Colors.grey5))
        assertTrue("the selected tab has no primary line", tabs.has(Prism.Colors.primary))
        assertTrue("the row has no grey3 divider", tabs.has(Prism.Colors.grey3))

        val bar = draw("bar")
        assertTrue("the bar isn't white", bar.has(Prism.Colors.white))
        assertTrue("the selected item has no primarylight pill", bar.has(Prism.Colors.primarylight))
        assertTrue("the selected item isn't primary", bar.has(Prism.Colors.primary))
        assertTrue("the other item isn't grey1", bar.has(Prism.Colors.grey1))
    }

    // The tab's and the item's labels fade to their selected color over the design's 150 ms,
    // as the web's transition does, rather than switch at once.
    @Test
    fun labelsFadeOverTheTransition() {
        var selected by mutableStateOf(false)
        compose.mainClock.autoAdvance = false
        compose.setContent {
            Column(Modifier.width(393.dp)) {
                PrismTabRow(selectedTabIndex = 0) {
                    PrismTab(selected = selected, onClick = {}) { Text("Profile") }
                }
                PrismNavigationBar {
                    PrismNavigationBarItem(
                        selected = selected,
                        onClick = {},
                        icon = { Icon(Icons.Filled.Home, contentDescription = null) },
                        label = { Text("Home") },
                    )
                }
            }
        }
        compose.mainClock.advanceTimeBy(500)

        selected = true
        compose.waitForIdle()
        // The flip recomposes on the next frame, where the fade starts; then half of it.
        compose.mainClock.advanceTimeByFrame()
        compose.mainClock.advanceTimeBy(75)
        assertFalse("the tab's label is primary at once", label("Profile").has(Prism.Colors.primary))
        assertFalse("the item's label is primary at once", label("Home").has(Prism.Colors.primary))

        compose.mainClock.advanceTimeBy(500)
        assertTrue("the tab's label doesn't end primary", label("Profile").has(Prism.Colors.primary))
        assertTrue("the item's label doesn't end primary", label("Home").has(Prism.Colors.primary))
    }

    private fun label(text: String): Bitmap =
        compose.onNodeWithText(text, useUnmergedTree = true).captureToImage().asAndroidBitmap()

    private fun draw(tag: String): Bitmap {
        val image = compose.onNodeWithTag(tag).captureToImage().asAndroidBitmap()
        System.getenv("PRISM_SNAPSHOTS")?.takeIf { it.isNotEmpty() }?.let { folder ->
            File(folder).mkdirs()
            File(folder, "navigation-tabs-android-$tag.png").outputStream().use {
                image.compress(Bitmap.CompressFormat.PNG, 100, it)
            }
        }
        return image
    }

    // Whether any pixel is exactly `color`.
    private fun Bitmap.has(color: Color): Boolean {
        val argb = color.toArgb()
        for (y in 0 until height) for (x in 0 until width) if (getPixel(x, y) == argb) return true
        return false
    }
}
