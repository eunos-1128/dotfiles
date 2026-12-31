import os
from pathlib import Path
import re
import subprocess
import tempfile
import unittest


INSTALLER = Path(__file__).resolve().parents[1] / "install.sh"


class InstallCheckTests(unittest.TestCase):
    def setUp(self):
        self.temporary_home = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary_home.cleanup)
        self.home = Path(self.temporary_home.name)
        self.env = os.environ.copy()
        self.env.update(HOME=str(self.home), XDG_CONFIG_HOME=str(self.home / ".config"))

    def run_installer(self, *args):
        return subprocess.run(
            [str(INSTALLER), *args],
            env=self.env,
            capture_output=True,
            text=True,
            check=False,
        )

    def snapshot_home(self):
        entries = {}
        for root, dirs, files in os.walk(self.home):
            for name in dirs + files:
                path = Path(root) / name
                relative = path.relative_to(self.home)
                if path.is_symlink():
                    entries[relative] = ("link", os.readlink(path))
                elif path.is_file():
                    entries[relative] = ("file", path.read_bytes())
                else:
                    entries[relative] = ("directory",)
        return entries

    def test_missing_links_are_reported_without_changes(self):
        before = self.snapshot_home()

        result = self.run_installer("--check")

        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn("Not linked:", result.stdout)
        self.assertIn(str(self.home / ".bashrc"), result.stdout)
        self.assertEqual(self.snapshot_home(), before)

    def test_correct_links_pass_without_changes(self):
        install = self.run_installer()
        self.assertEqual(install.returncode, 0, install.stderr)
        before = self.snapshot_home()

        result = self.run_installer("--check")

        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("Dotfiles links are up to date.", result.stdout)
        self.assertEqual(self.snapshot_home(), before)

    def test_xdg_config_home_is_used_for_config_links(self):
        config_home = self.home / "xdg-config"
        self.env["XDG_CONFIG_HOME"] = str(config_home)

        result = self.run_installer()

        self.assertEqual(result.returncode, 0, result.stderr)
        for name in ("fish/config.fish", "elvish", "pixi"):
            destination = config_home / name
            self.assertTrue(destination.is_symlink(), destination)
        self.assertFalse((self.home / ".config/fish/config.fish").exists())
        self.assertFalse((self.home / ".config/elvish").exists())
        self.assertFalse((self.home / ".config/pixi").exists())

    def test_incorrect_links_and_files_are_reported_without_changes(self):
        install = self.run_installer()
        self.assertEqual(install.returncode, 0, install.stderr)
        bashrc = self.home / ".bashrc"
        bashrc.unlink()
        bashrc.symlink_to(self.home / "missing-target")
        zshrc = self.home / ".zshrc"
        zshrc.unlink()
        zshrc.write_text("local settings\n")
        before = self.snapshot_home()

        result = self.run_installer("--check")

        self.assertEqual(result.returncode, 1, result.stderr)
        output = re.sub(r"\x1b\[[0-9;]*m", "", result.stdout)
        self.assertIn(f"Needs update: {bashrc}", output)
        self.assertIn(f"Needs update: {zshrc}", output)
        self.assertEqual(self.snapshot_home(), before)


if __name__ == "__main__":
    unittest.main()
