#!/usr/bin/env python3
import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, GdkPixbuf
from pathlib import Path
import subprocess

class PhoenixWelcome(Gtk.Window):
    def __init__(self):
        super().__init__(title="Welcome to Phoenix OS")
        self.set_default_size(620, 430)
        self.set_border_width(24)
        self.set_position(Gtk.WindowPosition.CENTER)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=14)
        self.add(box)
        logo_path = Path("/usr/local/share/phoenix-welcome/logo.svg")
        try:
            pix = GdkPixbuf.Pixbuf.new_from_file_at_scale(str(logo_path), 112, 112, True)
            image = Gtk.Image.new_from_pixbuf(pix)
            box.pack_start(image, False, False, 0)
        except Exception:
            pass
        title = Gtk.Label()
        title.set_markup("<span size='xx-large' weight='bold' foreground='#75ff3b'>Phoenix OS</span>")
        box.pack_start(title, False, False, 0)
        subtitle = Gtk.Label(label="Rise. Explore. Create.")
        box.pack_start(subtitle, False, False, 0)
        desc = Gtk.Label(label="Your Phoenix desktop is ready. Explore settings, updates and applications.")
        desc.set_line_wrap(True)
        box.pack_start(desc, False, False, 8)
        for label, command in [
            ("Desktop settings", ["cinnamon-settings"]),
            ("Update manager", ["mintupdate"]),
            ("Software manager", ["mintinstall"]),
        ]:
            button = Gtk.Button(label=label)
            button.connect("clicked", self.launch, command)
            box.pack_start(button, False, False, 0)
        close = Gtk.Button(label="Get started")
        close.connect("clicked", lambda *_: Gtk.main_quit())
        box.pack_start(close, False, False, 8)
        self.connect("destroy", Gtk.main_quit)

    @staticmethod
    def launch(_button, command):
        try:
            subprocess.Popen(command)
        except FileNotFoundError:
            pass

if __name__ == "__main__":
    win = PhoenixWelcome()
    win.show_all()
    Gtk.main()
