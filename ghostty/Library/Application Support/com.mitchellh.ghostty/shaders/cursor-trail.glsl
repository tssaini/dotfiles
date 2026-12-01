// Cursor trail.
//
// Post-process pass: Ghostty hands us the finished terminal frame in
// iChannel0, and we composite a fading streak between where the cursor
// was (iPreviousCursor) and where it is now (iCurrentCursor).
//
// Cursor rect convention: .xy is the -X/+Y corner (top-left in a Y-up
// space) and .zw is width/height, so the center sits at
// (x + w/2, y - h/2) in fragCoord space.

const float DURATION  = 0.14;  // seconds for the streak to fade out
const float INTENSITY = 0.85;  // 0 = invisible, 1 = solid cursor color
const float THICKNESS = 0.55;  // streak width as a fraction of cursor height
const float MAX_JUMP  = 0.95;  // skip moves longer than this fraction of the diagonal

// Distance from p to the segment ab, guarded against a zero-length
// segment (cursor hasn't moved), which would divide by zero.
float sdSegment(in vec2 p, in vec2 a, in vec2 b) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    float bb = dot(ba, ba);
    float h = bb > 0.0 ? clamp(dot(pa, ba) / bb, 0.0, 1.0) : 0.0;
    return length(pa - ba * h);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec4 frame = texture(iChannel0, fragCoord / iResolution.xy);
    fragColor = frame;

    float age = (iTime - iTimeCursorChange) / DURATION;
    if (age < 0.0 || age > 1.0) {
        return;  // nothing to draw outside the fade window
    }

    vec2 curCenter = vec2(iCurrentCursor.x  + iCurrentCursor.z  * 0.5,
                          iCurrentCursor.y  - iCurrentCursor.w  * 0.5);
    vec2 prvCenter = vec2(iPreviousCursor.x + iPreviousCursor.z * 0.5,
                          iPreviousCursor.y - iPreviousCursor.w * 0.5);

    // Skip only absurd jumps (resize, surface switch). The threshold is
    // the screen diagonal, so an ordinary long move - jumping between
    // tmux panes on opposite sides of the window - still draws.
    if (distance(curCenter, prvCenter) > length(iResolution.xy) * MAX_JUMP) {
        return;
    }

    float radius = max(iCurrentCursor.w * THICKNESS * 0.5, 1.0);
    float d      = sdSegment(fragCoord, prvCenter, curCenter);
    float streak = 1.0 - smoothstep(radius * 0.4, radius, d);

    // Ease out, so the trail dies away quickly rather than linearly.
    float fade = 1.0 - age;
    fade *= fade;

    fragColor = vec4(mix(frame.rgb,
                         iCurrentCursorColor.rgb,
                         streak * fade * INTENSITY),
                     frame.a);
}
