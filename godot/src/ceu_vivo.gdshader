shader_type canvas_item;
// (v0.44) O fundo pintado ganha vida sem ser repintado: fogo e lanternas tremulam e, na segunda metade da luta
// contra um demônio, o céu muda de cor, a lua cresce e o horizonte acende. Uma leitura de textura só (leve no celular).
uniform float k : hint_range(0.0, 1.0) = 0.0;       // 0 = pintura normal, 1 = arena transformada
uniform vec3 alto = vec3(1.0);                      // tom do céu (multiplica)
uniform vec3 baixo = vec3(1.0);                     // tom perto do chão (multiplica)
uniform vec3 brasa = vec3(0.0);                     // luz somada no horizonte
uniform vec4 lua = vec4(0.5, 0.1, 0.0, 0.0);        // centro x, y, raio (em alturas da pintura), quanto cresce
uniform float raio = 0.0;                           // clarão de relâmpago
uniform float pulso = 0.16;
varying vec4 tom;
void vertex() { tom = COLOR; }
void fragment() {
	vec2 uv = UV;
	float l = 9.0;
	if (lua.z > 0.0) {
		vec2 d = (uv - lua.xy) * vec2(1.7917, 1.0);
		l = length(d) / lua.z;
		uv = lua.xy + (uv - lua.xy) / (1.0 + lua.w * k * (1.0 - smoothstep(1.35, 2.7, l)));
	}
	vec3 c = texture(TEXTURE, uv).rgb;
	float m = (pulso > 0.0 || k > 0.001) ? max(c.r, max(c.g, c.b)) : 0.0;
	// só o que é claro E colorido tremula (chama, lanterna); a lua e a névoa ficam quietas
	if (pulso > 0.0 && m > 0.62) {
		float vivo = smoothstep(0.62, 0.9, m) * smoothstep(0.25, 0.55, m - min(c.r, min(c.g, c.b))) * smoothstep(1.2, 1.5, l);
		c *= 1.0 + vivo * pulso * (sin(TIME * 7.0 + uv.x * 46.0) * 0.6 + sin(TIME * 17.0 + uv.x * 91.0) * 0.4);
	}
	if (k > 0.001) {
		c *= mix(vec3(1.0), mix(alto, baixo, smoothstep(0.1, 0.8, uv.y)), k);
		float h = smoothstep(0.3, 0.72, uv.y) * (1.0 - smoothstep(0.78, 0.95, uv.y));
		c += brasa * k * h * (0.8 + 0.2 * sin(TIME * 2.3 + uv.x * 9.0)) * (0.35 + m);
		c *= 1.0 + 0.35 * k * (1.0 - smoothstep(0.9, 1.9, l)) * step(0.001, lua.w);
	}
	c += raio * (1.0 - uv.y * 0.7) * (0.12 + c) * vec3(0.8, 0.88, 1.0);
	COLOR = vec4(c, 1.0) * tom;
}
