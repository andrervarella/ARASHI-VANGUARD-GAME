shader_type canvas_item;
// (v0.42) profundidade de campo nas cenas pintadas: quem importa fica nítido, o resto levemente fora de foco.
// "borrada" é a mesma pintura reduzida a 1/4. "forca" abre de 0 a 1 (a câmera "acha" o foco).
uniform sampler2D borrada : filter_linear, repeat_disable;
uniform vec4 f1 = vec4(0.5, 0.5, 9.0, 9.0);   // centro x, y, raio x, y (0 a 1 da pintura)
uniform vec4 f2 = vec4(0.0);
uniform vec4 f3 = vec4(0.0);
uniform vec2 px = vec2(0.0024, 0.0042);
uniform float forca = 0.0;
varying vec4 tom;
void vertex() { tom = COLOR; }
float fora(vec2 uv, vec4 f) {
	if (f.z <= 0.0) return 1.0;
	return smoothstep(1.0, 1.55, length((uv - f.xy) / f.zw));
}
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float k = min(fora(UV, f1), min(fora(UV, f2), fora(UV, f3))) * forca;
	if (k > 0.004) {
		vec2 d = px * k;
		vec3 b = texture(borrada, UV).rgb * 0.2;
		b += (texture(borrada, UV + vec2(d.x, 0.0)).rgb + texture(borrada, UV - vec2(d.x, 0.0)).rgb
			+ texture(borrada, UV + vec2(0.0, d.y)).rgb + texture(borrada, UV - vec2(0.0, d.y)).rgb) * 0.12;
		b += (texture(borrada, UV + d).rgb + texture(borrada, UV - d).rgb
			+ texture(borrada, UV + vec2(d.x, -d.y)).rgb + texture(borrada, UV + vec2(-d.x, d.y)).rgb) * 0.08;
		c.rgb = mix(c.rgb, b, smoothstep(0.0, 0.5, k));
	}
	COLOR = c * tom;
}
