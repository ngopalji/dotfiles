// Shows a markdown or simple HTML file as rendered text in a pane, and
// re-reads it when it changes. Opened with props { file }:
//   herdr-app do pane.split --direction right --mod viewer --props '{"file":"/abs/path.md"}'
// HTML is Herdr's basic rich text (headings, lists, tables, links): no CSS or scripts.

import { View, div } from "gpui-kit";
import { v_flex, h_flex, TextView } from "gpui-base";
import { props, theme, readTextFile, home } from "herdr";

const WIDTH = 820; // reading column, px

export default class Viewer extends View {
  init(_props, cx) {
    this.text = null;
    this.error = null;
    this.handle = cx.focus_handle();
    this.load(cx);
    cx.timer.every(1500, (cx) => this.load(cx));
  }

  load(cx) {
    const file = props()?.file;
    if (!file) { this.error = "No file given"; return; }
    readTextFile(file).then((text) => {
      const error = text == null ? "Cannot read " + file : null;
      if (text === this.text && error === this.error) return;
      this.text = text;
      this.error = error;
      cx.notify();
    }).catch(() => {});
  }

  render(cx) {
    const t = theme();
    const file = props()?.file ?? "";
    const html = /\.html?$/i.test(file);
    const shown = file.startsWith(home()) ? "~" + file.slice(home().length) : file;
    const body = this.error
      ? div().text_color(t.dim).child(this.error)
      : this.text == null
        ? div()
        : (html ? TextView.html("viewer-" + file, this.text) : TextView.markdown("viewer-" + file, this.text)).selectable(true);
    return v_flex()
      .id("viewer")
      .track_focus(this.handle)
      .size_full()
      .min_h(0)
      .bg(t.background)
      .text_color(t.foreground)
      .text_size(14)
      .child(h_flex().flex_none().h(26).px(14).items_center().text_size(11).text_color(t.dim).child(div().truncate().child(shown)))
      .child(
        div().id("viewer-scroll").flex_1().min_h(0).overflow_y_scrollbar()
          .child(h_flex().justify_center().child(div().w_full().max_w(WIDTH).px(24).pb(40).child(body))),
      );
  }
}
