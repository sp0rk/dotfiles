from os import X_OK, access
from pathlib import Path

from kittens.tui.handler import result_handler
from kitty.constants import kitty_exe


def main(args):
    pass


@result_handler(no_ui=True)
def handle_result(args, data, target_window_id, boss):
    # The cdx launcher loads this config and starts Kitty with --class cdx.
    if boss.args.cls == "cdx":
        boss.launch("--type=background", kitty_exe(), "--detach", "--session=none")
        return

    launcher = Path.home() / ".local/bin/cdx"
    if not access(launcher, X_OK):
        boss.show_error("Cannot open cdx", f"Install the cdx launcher at {launcher}.")
        return

    boss.launch("--type=background", str(launcher), "open")
