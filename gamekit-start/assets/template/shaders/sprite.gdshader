// A flat pixel figure standing in a 3D world: lit by every lamp without going black on one side, with a bright edge on the side the light comes from.
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tex : source_color, filter_nearest;
uniform vec4 frame = vec4(0.0, 0.0, 1.0, 1.0);   // uv offset, uv size
uniform float flip = 1.0;
uniform float glow = 0.0;                         // bright warm pixels shine by themselves (fire, eyes)
uniform vec3 flash = vec3(0.0);
uniform float ghost = 0.0;
varying vec4 edge;
void vertex() { NORMAL = vec3(0.0, 0.0, 1.0); }
void fragment() {
	vec2 u = UV; if (flip < 0.0) { u.x = 1.0 - u.x; }
	vec2 t = frame.xy + u * frame.zw, p = 1.0 / vec2(textureSize(tex, 0));
	vec4 c = texture(tex, t);
	float s = flip < 0.0 ? -1.0 : 1.0;
	edge = 1.0 - vec4(texture(tex, t + vec2(p.x * 2.0 * s, 0.0)).a, texture(tex, t - vec2(p.x * 2.0 * s, 0.0)).a, texture(tex, t - vec2(0.0, p.y * 2.0)).a, texture(tex, t + vec2(0.0, p.y * 2.0)).a);
	float grain = fract(sin(dot(floor(t / p), vec2(12.99, 78.23))) * 43758.5);
	ALBEDO = c.rgb * (1.0 - ghost); ALPHA = c.a * step(ghost, grain * 0.98 + 0.01); ALPHA_SCISSOR_THRESHOLD = 0.5;
	float warm = smoothstep(0.55, 0.95, c.r) * smoothstep(0.12, 0.45, c.r - c.b);
	EMISSION = c.rgb * warm * glow * (1.0 - ghost) + flash;
	ROUGHNESS = 1.0; SPECULAR = 0.0;
}
void light() {
	float a = ATTENUATION / (1.0 + 0.55 * ATTENUATION);        // a face right at the fire keeps its colours
	DIFFUSE_LIGHT += max(0.78 + 0.22 * dot(NORMAL, LIGHT), 0.0) * a * LIGHT_COLOR / PI;
	vec2 l = normalize(LIGHT.xy + vec2(1e-4)) * (1.0 - 0.45 * abs(LIGHT.z));
	float e = max(l.x, 0.0) * edge.x + max(-l.x, 0.0) * edge.y + max(l.y, 0.0) * edge.z + max(-l.y, 0.0) * edge.w * 0.3;
	DIFFUSE_LIGHT += (ALBEDO * 0.5 + 0.5) * e * a * LIGHT_COLOR / PI * 1.2;
}
