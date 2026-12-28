// Ground: grass and trodden earth in blocks as big as sprite pixels; or the painted tile of the land (tools/art/texture.py), brought to the same pixels. `bare` = centre x, z and radius of the trodden place.
shader_type spatial;
uniform vec3 grass : source_color = vec3(0.16, 0.25, 0.16);
uniform vec3 earth : source_color = vec3(0.30, 0.23, 0.18);
uniform vec3 bare = vec3(0.0, 0.0, 3.0);
uniform sampler2D tile : source_color, repeat_enable, filter_linear_mipmap;
uniform float use_tile = 0.0;
uniform float metres = 6.0;                // how much ground one tile covers
varying vec3 at;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = floor(at.xz / 0.0654) * 0.0654;
	float big = n(p * 0.7), mid = n(p * 2.3 + 7.0), fine = h(floor(at.xz / 0.0654));
	float d = length(p - bare.xy) - bare.z + (mid - 0.5) * 1.6;
	vec3 g = grass * (0.72 + 0.35 * big + 0.22 * step(0.72, mid) + 0.16 * step(0.86, fine)), e = earth * (0.80 + 0.28 * mid + 0.18 * step(0.9, fine));
	if (use_tile > 0.5) { g = textureLod(tile, p / metres, 1.5).rgb * (0.85 + 0.3 * big); e = g * vec3(1.05, 0.86, 0.72) * 0.9; }
	ALBEDO = mix(e, g, step(0.0, d + (fine - 0.5) * 0.35)); ROUGHNESS = 1.0; SPECULAR = 0.1;
}
