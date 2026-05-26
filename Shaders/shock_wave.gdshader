shader_type canvas_item;

uniform float radius = 0.0;
uniform float thickness = 0.05;

void fragment() {
    vec2 uv = UV - vec2(0.5);
    float dist = length(uv);

    float ring = smoothstep(radius, radius + thickness, dist)
               - smoothstep(radius + thickness, radius + thickness * 2.0, dist);

    COLOR = vec4(vec3(1.0), ring);
}