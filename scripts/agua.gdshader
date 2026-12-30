shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
varying float alto;
void vertex() {
	float t = TIME;
	alto = sin(VERTEX.x * 0.55 + t * 1.3) * 0.5 + sin(VERTEX.z * 0.7 - t * 1.1 + VERTEX.x * 0.2) * 0.5;
	alto *= clamp(1.4 - length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz) / 130.0, 0.15, 1.0); // de lejos, sin repetirse
	VERTEX.y += alto * 0.09 - 0.05;
}
void fragment() {
	vec3 c = COLOR.rgb;
	ALBEDO = mix(c * 0.9, mix(c, vec3(1.0), 0.12), smoothstep(-0.9, 0.9, alto));
}
