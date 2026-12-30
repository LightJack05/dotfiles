// The spectrum behind the player: 30 bars with round tops, like cava on Linux.
float4 shade(float2 uv, constant OmniShader& shader) {
    const float count = 30.0;
    float2 point = uv * shader.size;
    float step = shader.size.x / count;
    int index = clamp(int(point.x / step), 0, int(count) - 1);
    float level = max(shader.audio[2 * index], shader.audio[2 * index + 1]);
    float height = max(3.0, clamp(level, 0.0, 1.0) * shader.size.y);

    // Distance to a rounded box that stands on the lower edge and reaches below it
    float2 half_size = float2(step * 0.5 - 2.0, height * 0.5 + 4.0);
    float2 center = float2((float(index) + 0.5) * step, shader.size.y - height * 0.5 + 4.0);
    float radius = min(4.0, half_size.x);
    float2 beyond = abs(point - center) - half_size + radius;
    float distance = length(max(beyond, 0.0)) + min(max(beyond.x, beyond.y), 0.0) - radius;
    float alpha = clamp(0.5 - distance * shader.scale, 0.0, 1.0);

    float4 color = shader.colors[omni_pink];
    return float4(color.rgb, color.a * alpha);
}
