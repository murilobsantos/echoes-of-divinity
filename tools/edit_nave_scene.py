#!/usr/bin/env python3
"""Apply the Nave v2 scene assembly to godot/scenes/gardens_dead.tscn.

Every replacement is asserted to match exactly once. No `#` comment lines
are introduced (Godot 4.7.2 .tscn parser rule).
"""
from pathlib import Path

SCENE = Path.home() / "workspace/echoes-cenario-nave/godot/scenes/gardens_dead.tscn"


def rep(text, old, new, count=1):
    assert text.count(old) == count, f"expected {count}x, got {text.count(old)}x: {old[:90]!r}"
    return text.replace(old, new)


def main():
    text = SCENE.read_text()

    # --- ext_resources: drop the retired ones, add the new Nave v2 set ---
    text = rep(text, '[ext_resource type="Texture2D" path="res://assets/backgrounds/gardens-fallen-colossus-framed-640.png" id="3_backdrop"]\n', "")
    text = rep(text, '[ext_resource type="Texture2D" path="res://assets/tiles/archive-platform-kit-v1.png" id="14_platform"]\n', "")
    text = rep(text, '[ext_resource type="Texture2D" path="res://assets/props/greek-ruin-archive-kit-v1.png" id="15_ruin_kit"]\n', "")
    text = rep(text, '[ext_resource type="Texture2D" path="res://assets/tiles/chamber-funerary-floor-v1.png" id="21_floor"]\n', "")
    text = rep(text, '[ext_resource type="Texture2D" path="res://assets/backgrounds/jardins-mortos-moon.png" id="30_px_far"]\n', "")
    text = rep(
        text,
        '[ext_resource type="Texture2D" path="res://assets/props/greek-ruin-archive-kit-v1.png" id="23_greek_kit"]\n',
        '[ext_resource type="Texture2D" path="res://assets/props/greek-ruin-archive-kit-v1.png" id="23_greek_kit"]\n'
        '[ext_resource type="Texture2D" path="res://assets/backgrounds/nave-fundo-far-v2.png" id="31_far"]\n'
        '[ext_resource type="Texture2D" path="res://assets/backgrounds/nave-fundo-mid-v2.png" id="32_mid"]\n'
        '[ext_resource type="Texture2D" path="res://assets/tiles/nave-floor-band-v2.png" id="33_floor"]\n'
        '[ext_resource type="Texture2D" path="res://assets/tiles/nave-platform-v2.png" id="34_platform"]\n'
        '[ext_resource type="Texture2D" path="res://assets/tiles/nave-stair-v2.png" id="35_stair"]\n'
        '[ext_resource type="Texture2D" path="res://assets/props/nave-rubble-v2.png" id="36_rubble"]\n'
        '[ext_resource type="Texture2D" path="res://assets/props/nave-columns-v2.png" id="37_columns"]\n'
        '[ext_resource type="Texture2D" path="res://assets/props/nave-arch-v2.png" id="38_arch"]\n',
    )
    text = rep(text, "[gd_scene load_steps=24 format=3]", "[gd_scene load_steps=31 format=3]")

    # --- sub_resources: the old floor palette shader dies with the old floor ---
    text = rep(
        text,
        """[sub_resource type="Shader" id="FloorPaletteShader"]
code = "shader_type canvas_item;

void fragment() {
\tvec4 source = texture(TEXTURE, UV);
\tvec3 color = source.rgb;
\tbool vegetation_residue = color.g > color.r * 1.32 && color.g > color.b * 1.12;
\tfloat value = dot(color, vec3(0.299, 0.587, 0.114));
\tif (vegetation_residue) {
\t\tcolor = vec3(value * 0.55 + 0.025, value * 0.48 + 0.02, value * 0.40 + 0.018);
\t} else {
\t\tcolor = vec3(value * 1.70 + 0.105, value * 1.74 + 0.108, value * 1.88 + 0.12);
\t}
\tCOLOR = vec4(color, source.a) * COLOR;
}"

[sub_resource type="ShaderMaterial" id="FloorPaletteMaterial"]
shader = SubResource("FloorPaletteShader")

""",
        "",
    )

    # --- parallax: far strip replaces the shared moon sky, mid strip is new ---
    text = rep(
        text,
        """[node name="Far" type="ParallaxLayer" parent="ParallaxBack"]
motion_scale = Vector2(0.25, 1)
motion_mirroring = Vector2(768, 0)

[node name="FarVista" type="Sprite2D" parent="ParallaxBack/Far"]
modulate = Color(0.6, 0.65, 0.75, 1)
position = Vector2(534, 388)
scale = Vector2(1, 1)
texture = ExtResource("30_px_far")
texture_filter = 0
""",
        """[node name="Far" type="ParallaxLayer" parent="ParallaxBack"]
motion_scale = Vector2(0.25, 1)
motion_mirroring = Vector2(0, 0)

[node name="FarStrip" type="Sprite2D" parent="ParallaxBack/Far"]
position = Vector2(768, 100)
texture = ExtResource("31_far")
texture_filter = 0

[node name="Mid" type="ParallaxLayer" parent="ParallaxBack"]
motion_scale = Vector2(0.55, 1)
motion_mirroring = Vector2(0, 0)

[node name="MidStrip" type="Sprite2D" parent="ParallaxBack/Mid"]
position = Vector2(768, 270)
texture = ExtResource("32_mid")
texture_filter = 0
""",
    )

    # --- old world-fixed backdrop goes away entirely ---
    text = rep(
        text,
        """[node name="GardenVista" type="Sprite2D" parent="World"]
position = Vector2(875, 96)
texture = ExtResource("3_backdrop")
offset = Vector2(0, -5)
scale = Vector2(1.3665, 1.367)
modulate = Color(1, 1, 1, 0.96)
texture_filter = 1
z_index = -7

""",
        "",
    )

    # --- old segmented floor -> 28 seamless tiles, top edge at world y=298 ---
    old_floor_start = text.index('[node name="FuneraryFloor" type="Node2D" parent="World"]')
    old_floor_end = text.index('[node name="Player" parent="World" instance=ExtResource("2_player")]')
    tiles = ['[node name="NaveFloor" type="Node2D" parent="World"]\nz_index = 1\n']
    for i in range(28):
        flip = "\nflip_h = true" if i % 2 else ""
        tiles.append(
            f'\n[node name="Tile{i:02d}" type="Sprite2D" parent="World/NaveFloor"]\n'
            f"position = Vector2({32 + 64 * i}, 324)\n"
            f'texture = ExtResource("33_floor")\n'
            f"texture_filter = 0{flip}\n"
        )
    text = text[:old_floor_start] + "\n".join(tiles) + "\n" + text[old_floor_end:]

    # --- platform cornices -> new platform tiles (3 each, local y=3) ---
    for gallery in ("LowerGallery", "UpperGallery"):
        text = rep(
            text,
            f"""[node name="WalkableCornice" type="Sprite2D" parent="World/BrokenProcessionalRoute/{gallery}"]
position = Vector2(0, 7)
texture = ExtResource("14_platform")
region_enabled = true
""",
            f"""[node name="PlatformTileA" type="Sprite2D" parent="World/BrokenProcessionalRoute/{gallery}"]
position = Vector2(-62, 3)
texture = ExtResource("34_platform")
texture_filter = 0

[node name="PlatformTileB" type="Sprite2D" parent="World/BrokenProcessionalRoute/{gallery}"]
position = Vector2(0, 3)
texture = ExtResource("34_platform")
texture_filter = 0

[node name="PlatformTileC" type="Sprite2D" parent="World/BrokenProcessionalRoute/{gallery}"]
position = Vector2(62, 3)
texture = ExtResource("34_platform")
texture_filter = 0

[node name="WalkableCornice" type="Sprite2D" parent="World/BrokenProcessionalRoute/{gallery}"]
position = Vector2(0, 7)
texture = ExtResource("14_platform")
region_enabled = true
""",
        )
    # remove the two old cornice nodes left behind by the insertion above
    import re

    text, n = re.subn(
        r'\[node name="WalkableCornice" type="Sprite2D" parent="World/BrokenProcessionalRoute/(?:LowerGallery|UpperGallery)"\]\nposition = Vector2\(0, 7\)\ntexture = ExtResource\("14_platform"\)\nregion_enabled = true\nregion_rect = Rect2\([0-9, ]+\)\nscale = Vector2\([0-9., ]+\)\nmodulate = Color\([0-9., ]+\)\ntexture_filter = 1\n\n',
        "",
        text,
    )
    assert n == 2, f"expected 2 old cornices removed, got {n}"

    # --- platform supports -> new columns ---
    text = rep(
        text,
        """[node name="ColumnStump" type="Sprite2D" parent="World/BrokenProcessionalRoute/LowerGallery"]
z_index = -1
position = Vector2(0, 24)
texture = ExtResource("15_ruin_kit")
region_enabled = true
region_rect = Rect2(425, 470, 365, 475)
scale = Vector2(0.15, 0.15)
modulate = Color(0.53, 0.55, 0.52, 0.94)
texture_filter = 1
""",
        """[node name="ColumnStump" type="Sprite2D" parent="World/BrokenProcessionalRoute/LowerGallery"]
z_index = -1
position = Vector2(0, 30)
texture = ExtResource("37_columns")
texture_filter = 0
""",
    )
    text = rep(
        text,
        """[node name="IonicSupport" type="Sprite2D" parent="World/BrokenProcessionalRoute/UpperGallery"]
z_index = -1
position = Vector2(0, 53)
texture = ExtResource("15_ruin_kit")
region_enabled = true
region_rect = Rect2(24, 65, 385, 880)
scale = Vector2(0.155, 0.155)
modulate = Color(0.5, 0.52, 0.5, 0.92)
texture_filter = 1
""",
        """[node name="IonicSupport" type="Sprite2D" parent="World/BrokenProcessionalRoute/UpperGallery"]
z_index = -1
position = Vector2(0, 63)
scale = Vector2(2, 2)
texture = ExtResource("37_columns")
texture_filter = 0
""",
    )

    # --- processional stair visual -> new stair piece, 2x ---
    text = rep(
        text,
        """[node name="ProcessionalStair" type="Sprite2D" parent="World/NaveColumns"]
z_index = -1
position = Vector2(890, 234)
texture = ExtResource("23_greek_kit")
region_enabled = true
region_rect = Rect2(1150, 301, 336, 639)
scale = Vector2(0.2, 0.2)
modulate = Color(0.72, 0.7, 0.68, 1)
texture_filter = 1
""",
        """[node name="ProcessionalStair" type="Sprite2D" parent="World/NaveColumns"]
z_index = -1
position = Vector2(890, 258)
scale = Vector2(2, 2)
texture = ExtResource("35_stair")
texture_filter = 0
""",
    )

    # --- exit arch over the Sanctuary gate + rubble at the floor edges ---
    text = rep(
        text,
        """[node name="PortalLight" type="PointLight2D" parent="World"]
position = Vector2(890, 200)""",
        """[node name="ExitArch" type="Sprite2D" parent="World"]
z_index = -1
position = Vector2(1572, 232)
scale = Vector2(2, 2)
texture = ExtResource("38_arch")
texture_filter = 0

[node name="RubbleWest" type="Sprite2D" parent="World"]
z_index = 1
position = Vector2(200, 284)
texture = ExtResource("36_rubble")
texture_filter = 0

[node name="RubbleEast" type="Sprite2D" parent="World"]
z_index = 1
position = Vector2(1480, 284)
texture = ExtResource("36_rubble")
texture_filter = 0

[node name="PortalLight" type="PointLight2D" parent="World"]
position = Vector2(890, 200)""",
    )

    # --- moon light under the painted moon; warm exit light at the gate ---
    text = rep(
        text,
        """[node name="MoonLight" type="PointLight2D" parent="World"]
position = Vector2(1250, 80)""",
        """[node name="MoonLight" type="PointLight2D" parent="World"]
position = Vector2(450, 80)""",
    )
    text = rep(
        text,
        """[node name="GroundFog" type="Sprite2D" parent="World"]""",
        """[node name="ExitLight" type="PointLight2D" parent="World"]
position = Vector2(1572, 200)
color = Color(1, 0.72, 0.35, 1)
energy = 0.7
texture_scale = 0.7

[node name="GroundFog" type="Sprite2D" parent="World"]""",
    )

    # --- safety: no dangling references to removed resources, no '#' comments ---
    for dead in ('"3_backdrop"', '"14_platform"', '"15_ruin_kit"', '"21_floor"', '"30_px_far"',
                 "FloorPaletteShader", "FloorPaletteMaterial", "GardenVista", "FuneraryFloor",
                 "WalkableCornice"):
        assert dead not in text, f"dangling reference: {dead}"
    assert "#" not in text, "comment line in .tscn"
    SCENE.write_text(text)
    print("scene written:", len(text.splitlines()), "lines")


if __name__ == "__main__":
    main()
