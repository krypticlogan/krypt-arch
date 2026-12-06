from datetime import date
from pathlib import Path

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, Gtk, GtkLayerShell


def toggle_calendar(app):
    windows = app.get_windows()
    if windows:
        windows[0].destroy()
        return

    today = date.today()
    window = Gtk.ApplicationWindow(application=app, title="Calendar")
    window.set_name("krypt-calendar")
    window.set_decorated(False)
    window.set_resizable(False)

    GtkLayerShell.init_for_window(window)
    GtkLayerShell.set_namespace(window, "krypt-calendar")
    GtkLayerShell.set_layer(window, GtkLayerShell.Layer.OVERLAY)
    GtkLayerShell.set_anchor(window, GtkLayerShell.Edge.TOP, True)
    GtkLayerShell.set_exclusive_zone(window, 0)
    GtkLayerShell.set_keyboard_mode(window, GtkLayerShell.KeyboardMode.ON_DEMAND)

    style = Gtk.CssProvider()
    style.load_from_path(str(Path(__file__).with_name("calendar.css")))
    Gtk.StyleContext.add_provider_for_screen(
        window.get_screen(), style, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
    )

    content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
    content.set_name("calendar-panel")

    # Keep the visual gap inside the popup's input surface.
    content.set_margin_top(6)
    window.add(content)

    heading = Gtk.Label(label=today.strftime("%A, %B %-d, %Y"))
    heading.set_name("calendar-date")
    content.pack_start(heading, False, False, 0)

    calendar = Gtk.Calendar()
    calendar.select_month(today.month - 1, today.year)
    calendar.select_day(today.day)

    def mark_today(widget):
        year, month, _ = widget.get_date()
        widget.clear_marks()
        if (year, month + 1) == (today.year, today.month):
            widget.mark_day(today.day)

    calendar.connect("month-changed", mark_today)
    mark_today(calendar)
    content.pack_start(calendar, False, False, 0)

    def close_on_escape(widget, event):
        if event.keyval == Gdk.KEY_Escape:
            widget.destroy()
            return True
        return False

    window.connect("key-press-event", close_on_escape)
    window.connect("focus-out-event", lambda widget, _event: widget.destroy())
    window.show_all()


app = Gtk.Application(application_id="io.github.krypticlogan.WaybarCalendar")
app.connect("activate", toggle_calendar)
app.run()
