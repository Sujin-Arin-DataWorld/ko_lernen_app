#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec2 uSize;
uniform vec4 uInverseOrientation;
uniform vec3 uFocus;
uniform sampler2D ratioMap;
uniform sampler2D lightMap;
uniform sampler2D inkMap;
out vec4 fragColor;

// Coordinates and lighting match the approved Blender instrument bake.
const vec4 ellipse = vec4(453.4, 358.6, 275.0, 278.3) / 887.0;
const float pi = 3.14159265359;

vec3 linearize(vec3 s) {
  return mix(s / 12.92, pow((s + .055) / 1.055, vec3(2.4)), step(vec3(.04045), s));
}
vec3 encode(vec3 s) {
  s = max(s, vec3(0.0));
  return mix(12.92 * s, 1.055 * pow(s, vec3(1.0 / 2.4)) - .055, step(vec3(.0031308), s));
}

void main() {
  vec2 sheet = FlutterFragCoord().xy / uSize;
  vec2 p = (sheet - ellipse.xy) / ellipse.zw;
  p.y = -p.y;
  float rr = dot(p, p);
  vec4 pixel = vec4(0.0);
  if (rr < 1.0) {
    vec3 n = vec3(p, sqrt(1.0 - rr));
    vec3 t = 2.0 * cross(uInverseOrientation.xyz, n);
    vec3 d = normalize(n + uInverseOrientation.w * t + cross(uInverseOrientation.xyz, t));
    vec2 uv = vec2(fract(atan(d.x, d.z) / (2.0 * pi) + .5),
                   .5 - asin(clamp(d.y, -1.0, 1.0)) / pi);
    vec3 material = exp2(texture(ratioMap, uv).rgb * 8.0 - 3.0);
    vec3 lacquer = linearize(texture(lightMap, sheet).rgb) * material;
    vec3 ink = texture(inkMap, uv).rgb;
    float nearCluster = smoothstep(.945, .982, dot(d, uFocus));
    float depth = .08 + .20 * n.z + .72 * nearCluster;
    float star = max(ink.g, ink.b);
    float a = max(ink.r * (.42 + .53 * nearCluster), star) * depth;
    vec3 gold = mix(vec3(.76,.43,.13), vec3(1.0,.89,.59), star);
    float alpha = 1.0 - smoothstep(.988, 1.0, rr);
    pixel = vec4(encode(mix(lacquer, gold, a)) * alpha, alpha);
  }
  fragColor = pixel;
}
