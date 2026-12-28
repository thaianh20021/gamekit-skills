// Masonry for boxes (world.gd wall()): rows of blocks in sprite pixels, by the place in the world, so two boxes side by side go on without a joint.
shader_type spatial;
uniform vec3 colour : source_color = vec3(0.36, 0.37, 0.45);
uniform vec2 block = vec2(0.72, 0.36);
varying vec3 at;
varying vec3 side;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; side = NORMAL; }
void fragment() {
	bool top = abs(side.y) > 0.5;
	vec2 p = top ? at.xz : vec2(abs(side.x) > 0.5 ? at.z : at.x, at.y);
	p = floor(p / 0.0327) * 0.0327;
	float row = floor(p.y / block.y);
	vec2 q = vec2(p.x / block.x + 0.5 * mod(row, 2.0) + 0.23 * h(vec2(row, 3.0)), p.y / block.y), id = floor(q), f = fract(q);
	float joint = max(step(f.x, 0.05), step(f.y, 0.10)), light = step(0.86, f.y) * 0.22, grain = h(floor(p / 0.0327));
	vec3 c = colour * (0.72 + 0.36 * h(id) + light + 0.12 * step(0.86, grain)) * (top ? 1.25 : 1.0);
	c = mix(c, vec3(0.20, 0.30, 0.17), 0.65 * step(0.80, h(id + 7.0)) * step(0.35, grain));      // moss on some
	ALBEDO = mix(c, colour * 0.34, joint); ROUGHNESS = 1.0; SPECULAR = 0.1;
}
