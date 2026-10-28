shader_type canvas_item;

uniform vec4 vignette_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.6;
uniform float radius : hint_range(0.0, 1.0) = 0.35;    
uniform float softness : hint_range(0.01, 1.0) = 0.45; 

void fragment() {
	float dist = distance(UV, vec2(0.5));
	float vignette = smoothstep(radius, radius + softness, dist);
	COLOR = vec4(vignette_color.rgb, vignette * intensity * vignette_color.a);
}