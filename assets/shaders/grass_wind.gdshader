shader_type canvas_item;
// Покачивание зелёных пикселей (трава, листья) на ~0.6 px.
// Вода, земля, камни — статичны.

uniform float pixel_sway : hint_range(0.0, 2.0) = 0.6;
uniform float wind_speed : hint_range(0.0, 6.0) = 2.2;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	// Трава: зелёный заметно доминирует
	bool is_grass = c.a > 0.5 && c.g > c.r * 1.05 && c.g > c.b * 0.85;
	if (is_grass) {
		float wave = sin(TIME * wind_speed + FRAGCOORD.x * 0.08 + FRAGCOORD.y * 0.04);
		vec2 offset = vec2(wave * pixel_sway * TEXTURE_PIXEL_SIZE.x, 0.0);
		COLOR = texture(TEXTURE, UV + offset);
	} else {
		COLOR = c;
	}
}
