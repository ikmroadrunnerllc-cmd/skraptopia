shader_type canvas_item;

// Enraged boss look: the body is tinted toward the rage colour and a soft
// glowing outline pulses around it.
uniform vec4 rage_color : source_color = vec4(1.0, 0.2, 0.2, 1.0);
uniform float tint = 0.55;
// Outline thickness in texture pixels (bigger for large photo frames).
uniform float width = 3.0;
uniform float pulse_speed = 3.0;

// The node's own tint (flash on wind-up, fades), without the texture colour.
varying vec4 tint_in;

void vertex() {
	tint_in = COLOR;
}

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	float pulse = 0.75 + 0.25 * sin(TIME * pulse_speed);
	// Tint: keep the shading, push the colour toward the rage colour.
	vec3 shaded = col.rgb * rage_color.rgb * 1.4 + rage_color.rgb * 0.12;
	vec3 body = mix(col.rgb, shaded, tint * (0.85 + 0.15 * pulse));
	// Outline: how much of the body is nearby, sampled in a ring.
	float near = 0.0;
	for (int i = 0; i < 12; i++) {
		float a = float(i) * 6.2831853 / 12.0;
		for (float r = 1.0; r <= 3.0; r += 1.0) {
			vec2 o = vec2(cos(a), sin(a)) * width * r / 3.0 * TEXTURE_PIXEL_SIZE;
			near = max(near, texture(TEXTURE, UV + o).a * (1.15 - r / 3.0 * 0.6));
		}
	}
	float halo = clamp(near, 0.0, 1.0) * (1.0 - col.a) * pulse;
	vec3 outc = mix(rage_color.rgb * 1.3, body, col.a);
	COLOR = vec4(outc, max(col.a, halo)) * tint_in;
}
