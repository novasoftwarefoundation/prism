package org.novasoftwarefoundation.prism.checks

import androidx.compose.foundation.text.input.rememberTextFieldState
import androidx.compose.material3.Text
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.hasAnyAncestor
import androidx.compose.ui.test.hasAnyDescendant
import androidx.compose.ui.test.hasClickAction
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.v2.createComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.novasoftwarefoundation.prism.PrismField
import org.novasoftwarefoundation.prism.PrismSelect
import org.novasoftwarefoundation.prism.PrismTextArea
import org.novasoftwarefoundation.prism.PrismTextField
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * A field names its control for TalkBack: the control's node, as TalkBack reads it (the merged
 * tree), holds the field's label, which is then no node of its own. The error message is a
 * live region, which TalkBack reads when it appears (Flux 10557890343).
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class FieldSemanticsTest {
    @get:Rule
    val compose = createComposeRule()

    private val announced =
        hasAnyAncestor(SemanticsMatcher.expectValue(SemanticsProperties.LiveRegion, LiveRegionMode.Polite))

    @Test
    fun aTextFieldIsReadWithItsLabel() {
        compose.setContent {
            PrismField(label = "Email") {
                PrismTextField(rememberTextFieldState("someone@example.org"))
            }
        }
        compose.onNode(hasSetTextAction()).assert(hasText("Email"))
        compose.onAllNodesWithText("Email").assertCountEquals(1)
    }

    @Test
    fun theErrorMessageIsAnnouncedWhenItAppears() {
        compose.setContent {
            PrismField(invalid = true, label = "Email", errorMessage = { Text("Enter a valid email address") }) {
                PrismTextField(rememberTextFieldState("someone@"), invalid = true)
            }
        }
        compose.onNode(hasSetTextAction()).assert(hasText("Email"))
        compose.onNode(hasText("Enter a valid email address"), useUnmergedTree = true).assert(announced)
    }

    @Test
    fun aTextAreaIsReadWithItsLabel() {
        compose.setContent {
            PrismField(label = "Notes") {
                PrismTextArea(rememberTextFieldState("About the visit"))
            }
        }
        compose.onNode(hasSetTextAction()).assert(hasText("Notes"))
        compose.onAllNodesWithText("Notes").assertCountEquals(1)
    }

    @Test
    fun aSelectIsReadWithItsLabelAndItsChoice() {
        compose.setContent {
            PrismField(label = "Language") {
                PrismSelect(expanded = false, onExpandedChange = {}, label = { Text("Nederlands") }) {}
            }
        }
        // The choice is the anchor's child, which TalkBack reads with it, as before.
        compose.onNode(hasClickAction())
            .assert(hasText("Language"))
            .assert(hasAnyDescendant(hasText("Nederlands")))
        compose.onAllNodesWithText("Language").assertCountEquals(1)
    }

    @Test
    fun aSelectAsAPrefixIsNoControlOfTheField() {
        compose.setContent {
            PrismField(label = "Amount") {
                PrismTextField(
                    rememberTextFieldState("100"),
                    prefix = {
                        PrismSelect(expanded = false, onExpandedChange = {}, label = { Text("EUR") }) {}
                    },
                )
            }
        }
        compose.onNode(hasSetTextAction()).assert(hasText("Amount"))
        // The prefix is inside the text field's node; on its own node the select has no label.
        compose.onNode(hasClickAction() and !hasSetTextAction(), useUnmergedTree = true)
            .assert(!hasText("Amount"))
        compose.onAllNodesWithText("Amount").assertCountEquals(1)
    }

    @Test
    fun aControlOfTheAppsOwnKeepsTheLabelAsANode() {
        compose.setContent {
            PrismField(label = "Email") { Text("Not a control") }
        }
        compose.onAllNodesWithText("Email").assertCountEquals(1)
    }
}
