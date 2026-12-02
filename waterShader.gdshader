shader_type canvas_item;
// Water effect: tints the water and makes it shimmer using scrolling noise.
// Water tint (shows a color picker in the Inspector).
uniform	vec4 color : source_color;
// Noise texture that drives the waves; repeat_enable lets it tile while it scrolls.
uniform sampler2D fast_noise : repeat_enable;
// What's on screen behind the water, filled in automatically by Godot.
uniform sampler2D screen_content : hint_screen_texture;
// How fast the noise scrolls, per second (x = sideways, y = downward).
uniform vec2 speed = vec2(0.03, 0.07);
// How much the noise shifts the picture behind the water.
uniform float wave_strength = 2.0;

// Runs once for every pixel of the water sprite.
void fragment() {
	// Scroll the noise over time.
	vec2 uv = UV + speed * TIME;
	// Read the noise at this pixel (two values from 0 to 1).
	vec2 noise = texture(fast_noise, uv).rg;

	// Start from the tint plus the noise, which makes light and dark patches.
	COLOR = vec4(color.r, color.g, color.b, 1) + vec4(noise.x, noise.y,1,1);
	// Multiply by the picture behind the water, shifted by the noise, so it looks wavy.
	COLOR *= texture(screen_content, SCREEN_UV + noise + (wave_strength / 100.0));
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
