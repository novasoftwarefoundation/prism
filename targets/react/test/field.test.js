// A field names the form control inside it: the control is labelled by the field's label and
// described by its error message, and an invalid control says so (Flux 10557890343).
import assert from "node:assert/strict";
import { test } from "node:test";
import { createElement as h } from "react";
import { renderToStaticMarkup } from "react-dom/server";

import * as Prism from "../dist/index.js";

const attrs = (markup, tag) => {
  const match = markup.match(new RegExp(`<${tag}\\b([^>]*)>`));
  assert.ok(match, `no <${tag}> in ${markup}`);
  return Object.fromEntries([...match[1].matchAll(/([\w-]+)="([^"]*)"/g)].map(([, k, v]) => [k, v]));
};

test("a text field is labelled by its field's label and described by its error message", () => {
  const markup = renderToStaticMarkup(
    h(
      Prism.Field,
      { invalid: true, label: "Email", errorMessage: "Enter a valid email address" },
      h(Prism.TextField, { invalid: true, defaultValue: "someone@" }),
    ),
  );
  const label = attrs(markup, "label");
  const error = attrs(markup, "p");
  const input = attrs(markup, "input");

  assert.ok(label.id && error.id);
  assert.equal(input["aria-labelledby"], label.id);
  assert.equal(input["aria-describedby"], error.id);
  assert.equal(input["aria-invalid"], "true");
});

test("a valid text field without a message is only labelled", () => {
  const markup = renderToStaticMarkup(
    h(Prism.Field, { label: "Email" }, h(Prism.TextField, { defaultValue: "someone@example.org" })),
  );
  const input = attrs(markup, "input");

  assert.equal(input["aria-labelledby"], attrs(markup, "label").id);
  assert.equal(input["aria-describedby"], undefined);
  assert.equal(input["aria-invalid"], undefined);
});

test("the app's own attributes win, and its ids are kept", () => {
  const markup = renderToStaticMarkup(
    h(
      Prism.Field,
      { label: "Email", labelProps: { id: "email-label" } },
      h(Prism.TextField, { "aria-labelledby": "elsewhere" }),
    ),
  );

  assert.equal(attrs(markup, "label").id, "email-label");
  assert.equal(attrs(markup, "input")["aria-labelledby"], "elsewhere");
});

test("a text area is labelled by its field's label", () => {
  const markup = renderToStaticMarkup(
    h(Prism.Field, { label: "Notes" }, h(Prism.TextArea, { defaultValue: "About the visit" })),
  );

  assert.equal(attrs(markup, "textarea")["aria-labelledby"], attrs(markup, "label").id);
});

test("a select's field is labelled by the field's label, then its own choice", () => {
  const markup = renderToStaticMarkup(
    h(Prism.Field, { label: "Language" }, h(Prism.Select, null, "Nederlands")),
  );
  const button = attrs(markup, "button");

  assert.equal(button["aria-labelledby"], `${attrs(markup, "label").id} ${button.id}`);
});

test("a select's own aria props go on its field, and win over the field's", () => {
  const markup = renderToStaticMarkup(
    h(
      Prism.Field,
      { label: "Language" },
      h(Prism.Select, { id: "language", "aria-describedby": "hint" }, "Nederlands"),
    ),
  );

  assert.equal(attrs(markup, "button")["aria-describedby"], "hint");
  assert.match(markup, /<div id="language" class="prism-select">/);
});

test("a select as a text field's prefix is no control of the field", () => {
  const markup = renderToStaticMarkup(
    h(
      Prism.Field,
      { label: "Amount" },
      h(Prism.TextField, { prefix: h(Prism.Select, null, "EUR"), defaultValue: "100" }),
    ),
  );

  assert.equal(attrs(markup, "input")["aria-labelledby"], attrs(markup, "label").id);
  assert.equal(attrs(markup, "button")["aria-labelledby"], undefined);
});

test("outside a field, an invalid text field is only marked invalid", () => {
  const input = attrs(renderToStaticMarkup(h(Prism.TextField, { invalid: true })), "input");

  assert.equal(input["aria-invalid"], "true");
  assert.equal(input["aria-labelledby"], undefined);
});
