shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always;

uniform sampler2D texture_source: source_color, filter_nearest, repeat_enable;
uniform ivec2 grid_size = ivec2(1, 1);
instance uniform ivec2 instance_offset;
uniform vec2 hold_uv_scale = vec2(1, 1);
uniform vec2 tail_uv_scale = vec2(1, 1);

uniform ivec2 tail_grid_space;
uniform ivec2 hold_grid_space;
uniform float uv_tail_height;
uniform float uv_hold_height;

vec2 get_grid_uv(vec2 uv, ivec2 grid_space) {
	return ((uv + vec2(grid_space) + vec2(instance_offset)) / vec2(grid_size));
}

void fragment() {
	vec2 final_uv;
	if (-UV.y < uv_tail_height) {
		vec2 tail_uv = UV / vec2(1.0, uv_tail_height);
		tail_uv = ((tail_uv - vec2(0.5, 0)) * tail_uv_scale) + vec2(0.5, 0);
		final_uv = get_grid_uv(mod(tail_uv, vec2(1, 1)), tail_grid_space);
	} else {
		vec2 hold_uv = (UV + vec2(0.0, uv_tail_height)) / vec2(1.0, uv_hold_height);
		hold_uv = mod(hold_uv, vec2(1, 1));
		hold_uv = ((hold_uv - vec2(0.5, 0.5)) * hold_uv_scale) + vec2(0.5, 0.5);
		final_uv = get_grid_uv(hold_uv, hold_grid_space);
	}
	
	vec4 result = texture(texture_source, final_uv);
	ALBEDO = result.rgb * COLOR.rgb;
	ALPHA = result.a * COLOR.a;
}
