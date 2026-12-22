shader_type canvas_item;
render_mode unshaded;

uniform float moonlight : hint_range(0.0, 1.0) = 0.0;

// Fade the terrain behind the HUD and guide the eye towards the playable area.
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float edges = smoothstep(0.46, 1.95, dot(p, p));
	float top = 1.0 - smoothstep(0.10, 0.30, UV.y);
	float bottom = smoothstep(0.83, 1.0, UV.y);
	vec3 tint = mix(vec3(0.014, 0.035, 0.069), vec3(0.24, 0.014, 0.049), moonlight);
	float density = 0.38 * edges + 0.68 * top + 0.39 * bottom + 0.11 * moonlight;
	COLOR = vec4(tint, clamp(density, 0.0, 0.86));
}
