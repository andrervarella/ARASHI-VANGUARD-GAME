shader_type canvas_item;
// (v0.45) Peças do plano do meio: quanto mais longe, mais cor de névoa. Fogo e olhos acesos tremulam.
uniform vec3 nevoa : source_color = vec3(0.2);
uniform float f : hint_range(0.0, 1.0) = 0.2;
varying vec4 tom;
void vertex() { tom = COLOR; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float m = max(c.r, max(c.g, c.b));
	float vivo = smoothstep(0.75, 0.95, m) * step(0.5, m - c.b);
	c.rgb = mix(c.rgb * tom.rgb, nevoa, f * (1.0 - vivo * 0.6)) * (1.0 + vivo * 0.35 * sin(TIME * 9.0 + UV.x * 14.0));
	COLOR = vec4(c.rgb, c.a * tom.a);
}
