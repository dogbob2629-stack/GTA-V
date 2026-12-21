from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]


class ProjectFoundationTests(unittest.TestCase):
    def test_required_project_files_exist(self):
        required = [
            "project.godot",
            "scenes/main.tscn",
            "scripts/main.gd",
            "scripts/player_controller.gd",
            "scripts/city_world.gd",
        ]
        for relative in required:
            with self.subTest(path=relative):
                self.assertTrue((ROOT / relative).is_file())

    def test_main_scene_is_configured(self):
        project = (ROOT / "project.godot").read_text(encoding="utf-8")
        scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
        self.assertIn('run/main_scene="res://scenes/main.tscn"', project)
        self.assertIn('res://scripts/main.gd', scene)

    def test_gameplay_scripts_have_expected_entry_points(self):
        player = (ROOT / "scripts/player_controller.gd").read_text(encoding="utf-8")
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("func _physics_process", player)
        self.assertIn('Input.get_vector', player)
        self.assertIn("func _build_buildings", world)
        self.assertIn("rng.seed = 2629", world)


if __name__ == "__main__":
    unittest.main()
