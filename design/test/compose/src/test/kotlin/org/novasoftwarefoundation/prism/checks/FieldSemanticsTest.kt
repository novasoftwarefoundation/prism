package org.novasoftwarefoundation.prism.checks

import androidx.compose.foundation.text.input.rememberTextFieldState
import androidx.compose.material3.Text
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertCountEquals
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
 * tree), holds the field's label and, while the field is invalid, its error message, so the
 * value is never read without them; the label and the message are no stops of their own then.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class FieldSemanticsTest {
    @get:Rule
    val compose = createComposeRule()

    private val noError = SemanticsMatcher.keyNotDefined(SemanticsProperties.Error)

    private fun error(message: String) = SemanticsMatcher.expectValue(SemanticsProperties.Error, message)

    @Test
    fun aTextFieldIsReadWithItsLabel() {
        compose.setContent {
            PrismField(label = "Email") {
                PrismTextField(rememberTextFieldState("someone@example.org"))
            }
        }
        compose.onNode(hasSetTextAction()).assert(hasText("Email")).assert(noError)
        compose.onAllNodesWithText("Email").assertCountEquals(1)
    }

    @Test
    fun anInvalidTextFieldIsReadWithItsLabelAndItsErrorMessage() {
        compose.setContent {
            PrismField(invalid = true, label = "Email", errorMessage = "Enter a valid email address") {
                PrismTextField(rememberTextFieldState("someone@"), invalid = true)
            }
        }
        compose.onNode(hasSetTextAction())
            .assert(hasText("Email"))
            .assert(error("Enter a valid email address"))
        compose.onAllNodesWithText("Email").assertCountEquals(1)
        compose.onAllNodesWithText("Enter a valid email address").assertCountEquals(0)
    }

    @Test
    fun aMessageOnAValidFieldStaysANodeOfItsOwn() {
        compose.setContent {
            PrismField(label = "Email", errorMessage = "We send a code to it") {
                PrismTextField(rememberTextFieldState(""))
            }
        }
        compose.onNode(hasSetTextAction()).assert(hasText("Email")).assert(noError)
        compose.onAllNodesWithText("We send a code to it").assertCountEquals(1)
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
    fun aControlOfTheAppsOwnKeepsTheLabelAsANode() {
        compose.setContent {
            PrismField(label = "Email") { Text("Not a control") }
        }
        compose.onAllNodesWithText("Email").assertCountEquals(1)
    }
}
