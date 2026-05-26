shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

uniform vec2 center = vec2(0.5, 0.5);
uniform float radius = 0.0;
uniform float thickness = 0.2;
uniform float strength = 0.03;
uniform float intensity = 1.0;

void fragment() {
    vec2 uv = SCREEN_UV;

    vec2 dir = uv - center;
    float dist = length(dir);

    float wave = smoothstep(radius, radius - thickness, dist)
               - smoothstep(radius, radius + thickness, dist);

    vec2 offset = normalize(dir + 1e-6) * wave * strength * intensity;

    COLOR = texture(SCREEN_TEXTURE, uv + offset);
}