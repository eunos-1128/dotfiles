import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


FISH = shutil.which("fish")
CONFIG = Path(__file__).resolve().parents[1] / "fish" / "config.fish"


@unittest.skipUnless(FISH, "fish is not installed")
class FishConfigTests(unittest.TestCase):
    def setUp(self):
        self.temporary_home = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary_home.cleanup)
        self.home = Path(self.temporary_home.name)
        self.bin = self.home / "bin"
        self.bin.mkdir()
        self.env = os.environ.copy()
        self.env.update(
            HOME=str(self.home),
            XDG_CONFIG_HOME=str(self.home / ".config"),
            XDG_DATA_HOME=str(self.home / ".local" / "share"),
            PATH=str(self.bin),
            TERM="dumb",
        )

    def run_fish(self, command, interactive=True):
        args = [FISH, "--no-config"]
        if interactive:
            args.append("--interactive")
        return subprocess.run(
            [*args, "--command", command],
            env=self.env,
            capture_output=True,
            text=True,
            check=False,
        )

    def test_missing_fastfetch_and_existing_tool_paths(self):
        for path in (".cargo/bin", ".juliaup/bin"):
            (self.home / path).mkdir(parents=True)

        result = self.run_fish(
            f'source "{CONFIG}"; '
            'contains -- "$HOME/.cargo/bin" $PATH; and '
            'contains -- "$HOME/.juliaup/bin" $PATH'
        )

        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertNotIn("fastfetch", result.stderr)

    def test_fastfetch_runs_only_interactively(self):
        fastfetch = self.bin / "fastfetch"
        fastfetch.write_text("#!/bin/sh\nprintf 'fastfetch-ran\\n'\n")
        fastfetch.chmod(0o755)

        interactive = self.run_fish(f'source "{CONFIG}"')
        noninteractive = self.run_fish(f'source "{CONFIG}"', interactive=False)

        self.assertEqual(interactive.returncode, 0, interactive.stderr)
        self.assertIn("fastfetch-ran", interactive.stdout)
        self.assertEqual(noninteractive.returncode, 0, noninteractive.stderr)
        self.assertNotIn("fastfetch-ran", noninteractive.stdout)

    def test_local_config_uses_xdg_config_home(self):
        config_home = Path(self.env["XDG_CONFIG_HOME"])
        fish_config = config_home / "fish"
        fish_config.mkdir(parents=True)
        (fish_config / "config.local.fish").write_text(
            "set -g DOTFILES_LOCAL_CONFIG_LOADED yes\n"
        )

        result = self.run_fish(
            f'source "{CONFIG}"; test "$DOTFILES_LOCAL_CONFIG_LOADED" = yes'
        )

        self.assertEqual(result.returncode, 0, result.stderr)

    def test_empty_xdg_config_home_falls_back_to_default(self):
        self.env["XDG_CONFIG_HOME"] = ""
        fish_config = self.home / ".config" / "fish"
        fish_config.mkdir(parents=True)
        (fish_config / "config.local.fish").write_text(
            "set -g DOTFILES_LOCAL_CONFIG_LOADED yes\n"
        )

        result = self.run_fish(
            f'source "{CONFIG}"; test "$DOTFILES_LOCAL_CONFIG_LOADED" = yes'
        )

        self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == "__main__":
    unittest.main()
