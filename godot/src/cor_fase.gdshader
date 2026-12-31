shader_type canvas_item;
// (v0.42) correção de cor por fase: multiplica o que já está na tela. Não copia a tela (leve no celular).
render_mode blend_mul, unshaded;
uniform vec4 alto : source_color = vec4(1.0);
uniform vec4 baixo : source_color = vec4(1.0);
void fragment() {
	COLOR = vec4(mix(alto.rgb, baixo.rgb, UV.y), 1.0);
}
