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
            "scripts/mobile_controls.gd",
            "scripts/graphics_quality.gd",
            "scripts/city_world.gd",
            "scripts/vehicle_controller.gd",
        ]
        for relative in required:
            with self.subTest(path=relative):
                self.assertTrue((ROOT / relative).is_file())

    def test_main_scene_is_configured(self):
        project = (ROOT / "project.godot").read_text(encoding="utf-8")
        scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
        self.assertIn('run/main_scene="res://scenes/main.tscn"', project)
        self.assertIn("window/handheld/orientation=0", project)
        self.assertIn('res://scripts/main.gd', scene)

    def test_gameplay_scripts_have_expected_entry_points(self):
        player = (ROOT / "scripts/player_controller.gd").read_text(encoding="utf-8")
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("func _physics_process", player)
        self.assertIn('Input.get_vector', player)
        self.assertIn("func _build_buildings", world)
        self.assertIn("rng.seed = 2629", world)

    def test_city_has_sidewalks_and_intersection_crosswalks(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("func _build_sidewalks()", world)
        self.assertIn("func _build_road_markings()", world)
        self.assertIn("SIDEWALK_WIDTH", world)
        self.assertIn("crosswalk_offset", world)
        self.assertIn("_build_sidewalks()", world.split("func _ready()", 1)[1])
        self.assertIn("_build_road_markings()", world.split("func _ready()", 1)[1])

    def test_city_has_lane_dividers_and_edge_markings(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("func _build_lane_markings()", world)
        self.assertIn("divider_material.albedo_color", world)
        self.assertIn("edge_material.albedo_color", world)
        self.assertIn("segment_center", world)
        self.assertIn("_build_lane_markings()", world.split("func _ready()", 1)[1])

    def test_city_has_street_lights(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("func _build_street_lights()", world)
        self.assertIn("OmniLight3D.new()", world)
        self.assertIn("light.omni_range = 9.0", world)
        self.assertIn("light.shadow_enabled = false", world)
        self.assertIn("_build_street_lights()", world.split("func _ready()", 1)[1])

    def test_city_has_benches_and_public_bins(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("func _build_street_furniture()", world)
        self.assertIn("bench_material.albedo_color", world)
        self.assertIn("bin_material.albedo_color", world)
        self.assertIn("var bench_z := segment_center + 4.0", world)
        self.assertIn("var bin_z := segment_center - 4.0", world)
        self.assertIn("_build_street_furniture()", world.split("func _ready()", 1)[1])

    def test_city_has_bus_stop_signs_and_timetables(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("func _build_bus_stops()", world)
        self.assertIn("BusStopLabel", world)
        self.assertIn('bus_label.text = "BUS"', world)
        self.assertIn("timetable_material.albedo_color", world)
        self.assertIn("_build_bus_stops()", world.split("func _ready()", 1)[1])

    def test_city_has_traffic_signal_models(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("func _build_traffic_signals()", world)
        self.assertIn("func _signal_lens_material(color: Color)", world)
        self.assertIn("SphereMesh.new()", world)
        self.assertIn("TrafficSignalLens", world)
        self.assertIn("_build_traffic_signals()", world.split("func _ready()", 1)[1])

    def test_traffic_signals_cycle_through_phases(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("const TRAFFIC_PHASE_DURATION := 7.0", world)
        self.assertIn("func _process(delta: float)", world)
        self.assertIn("_signal_phase = (_signal_phase + 1) % 3", world)
        self.assertIn("func _set_traffic_phase(phase: int)", world)
        self.assertIn("material.emission_enabled = active", world)
        self.assertIn("_set_traffic_phase(_signal_phase)", world)

    def test_city_has_stop_signs_at_intersections(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("func _build_traffic_signs()", world)
        self.assertIn("StopSignLabel", world)
        self.assertIn('sign_label.text = "STOP"', world)
        self.assertIn("Label3D.new()", world)
        self.assertIn("_build_traffic_signs()", world.split("func _ready()", 1)[1])

    def test_city_buildings_have_deterministic_facade_variants(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("var style := rng.randi_range(0, 2)", world)
        self.assertIn("func _building_color(style: int", world)
        self.assertIn("func _build_building_facade(", world)
        self.assertIn("window_material.albedo_color", world)
        self.assertIn("roof_trim", world)
        self.assertIn("_build_building_facade(building_center, width, height, depth, style)", world)

    def test_buildings_have_storefront_entrances_and_signage(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("var facade_front", world)
        self.assertIn("door_material.albedo_color", world)
        self.assertIn("StorefrontLabel", world)
        self.assertIn("[\"MARKET\", \"CAFE\", \"SHOP\"][style]", world)
        self.assertIn("awning_material.albedo_color", world)
        self.assertIn("ground_floor + 2.35", world)
        self.assertIn("display_glass.transparency", world)
        self.assertIn("product_material.albedo_color", world)
        self.assertIn("for display_side in [-1.0, 1.0]", world)
        self.assertIn("lit_window_material.emission_enabled = true", world)
        self.assertIn("window_surface := lit_window_material", world)
        self.assertIn("emission_energy_multiplier = 0.8", world)
        self.assertIn("rooftop_material.metallic = 0.42", world)
        self.assertIn("var unit_count := 1 + style", world)
        self.assertIn("rooftop_y := building_center.y + height / 2.0 + 0.42", world)

    def test_mobile_controls_are_wired_for_ios(self):
        main = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
        mobile = (ROOT / "scripts/mobile_controls.gd").read_text(encoding="utf-8")
        self.assertIn('OS.has_feature("ios")', main)
        self.assertIn("movement_changed", mobile)
        self.assertIn("look_changed", mobile)
        self.assertIn("jump_requested", mobile)
        self.assertIn("interaction_requested", mobile)
        self.assertIn("request_vehicle_toggle", main)
        self.assertIn("_reset_touch_state", mobile)
        self.assertIn("NOTIFICATION_APPLICATION_FOCUS_OUT", mobile)
        self.assertIn("_joystick_radius * 0.12", mobile)
        self.assertIn("scale_factor", mobile)

    def test_graphics_quality_is_user_selectable_and_ultra_is_default(self):
        main = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
        quality = (ROOT / "scripts/graphics_quality.gd").read_text(encoding="utf-8")
        self.assertIn("GraphicsQuality.Quality.ULTRA", main)
        self.assertIn("GraphicsQualityPicker", main)
        self.assertIn("СОВМЕСТИМОСТЬ", main)
        self.assertIn("АВТО (ПО FPS)", main)
        self.assertIn("LOW_FPS_THRESHOLD := 28.0", main)
        self.assertIn("HIGH_FPS_THRESHOLD := 52.0", main)
        self.assertIn("LOW_SAMPLES_TO_DOWNGRADE := 2", main)
        self.assertIn("HIGH_SAMPLES_TO_UPGRADE := 4", main)
        self.assertIn("func _process(delta: float)", main)
        self.assertIn("_auto_quality_enabled = index == 3", main)
        self.assertIn("_set_active_quality", main)
        self.assertIn("_low_performance_samples = 0", main)
        self.assertIn("_high_performance_samples = 0", main)
        self.assertIn("PERFORMANCE_SAMPLE_SECONDS := 3.0", main)
        self.assertIn("static func apply_quality", quality)
        self.assertIn("sun.shadow_enabled = quality != Quality.COMPATIBILITY", quality)

    def test_demo_store_interior_has_entry_and_exit_triggers(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        main = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
        player = (ROOT / "scripts/player_controller.gd").read_text(encoding="utf-8")
        self.assertIn("signal interior_transition_requested(destination: Vector3)", world)
        self.assertIn("func _build_demo_store_interior()", world)
        self.assertIn("func _create_interior_trigger(", world)
        self.assertIn('"StoreEntrance"', world)
        self.assertIn('"StoreExit"', world)
        self.assertIn("interior_transition_requested.emit(destination)", world)
        self.assertIn("city.interior_transition_requested.connect(player.teleport_to_position)", main)
        self.assertIn("func teleport_to_position(destination: Vector3)", player)

    def test_demo_store_interior_has_stocked_shelves_checkout_and_signage(self):
        world = (ROOT / "scripts/city_world.gd").read_text(encoding="utf-8")
        self.assertIn("var product_materials: Array[StandardMaterial3D] = []", world)
        self.assertIn("for product_index in range(3)", world)
        self.assertIn("StoreInteriorSign", world)
        self.assertIn('store_sign.text = "MINI MARKET"', world)
        self.assertIn("display_material.emission_enabled = true", world)
        self.assertIn("interior_origin + Vector3(1.25, 1.38, -2.56)", world)

    def test_player_uses_third_person_spring_arm_camera(self):
        player = (ROOT / "scripts/player_controller.gd").read_text(encoding="utf-8")
        self.assertIn("var camera_rig: SpringArm3D", player)
        self.assertIn('camera_rig.name = "ThirdPersonCameraRig"', player)
        self.assertIn("camera_rig.spring_length = 5.2", player)
        self.assertIn("camera_rig.collision_mask = 1", player)
        self.assertIn("camera_rig.add_child(camera)", player)

    def test_vehicle_can_be_entered_and_driven(self):
        main = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
        player = (ROOT / "scripts/player_controller.gd").read_text(encoding="utf-8")
        vehicle = (ROOT / "scripts/vehicle_controller.gd").read_text(encoding="utf-8")
        project = (ROOT / "project.godot").read_text(encoding="utf-8")
        self.assertIn("VehicleController.new()", main)
        self.assertIn("player.set_vehicle(vehicle)", main)
        self.assertIn('event.is_action_pressed("interact")', player)
        self.assertIn("func toggle_vehicle()", player)
        self.assertIn('physical_keycode":70', project)
        self.assertIn("func drive(input_vector: Vector2, delta: float)", vehicle)
        self.assertIn("move_and_slide()", vehicle)

    def test_vehicle_reacts_to_impact_and_shows_damage(self):
        vehicle = (ROOT / "scripts/vehicle_controller.gd").read_text(encoding="utf-8")
        self.assertIn("func _process_impact(incoming_velocity: Vector3)", vehicle)
        self.assertIn("get_slide_collision_count()", vehicle)
        self.assertIn("impact_speed_loss", vehicle)
        self.assertIn("func _update_damage_visuals()", vehicle)
        self.assertIn("_paint_material.roughness", vehicle)

    def test_vehicle_has_headlights_and_brake_lights(self):
        vehicle = (ROOT / "scripts/vehicle_controller.gd").read_text(encoding="utf-8")
        self.assertIn("func _build_lights()", vehicle)
        self.assertIn("SpotLight3D.new()", vehicle)
        self.assertIn("OmniLight3D.new()", vehicle)
        self.assertIn("func _update_brake_lights()", vehicle)
        self.assertIn("emission_energy_multiplier = 3.2 if _was_braking else 0.7", vehicle)


if __name__ == "__main__":
    unittest.main()
