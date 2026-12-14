// Stereo remap pre-pass: turns a 3D Vision interleaved frame into half side-by-side
// before chroma subsampling and encoding, so the two eyes never get mixed.
//
// Checkerboard: left eye on (x + y) even pixels. Each eye has W/2 x H pixels, offset by one
// pixel every other row.
// mode 1 - checkerboard, pure rearrangement (sharpest, vertical edges zigzag by a pixel).
// mode 3 - checkerboard, offset rows rebuilt on the common grid from 4 neighbours (L/R/U/D).
// mode 4 - checkerboard, offset rows rebuilt from the left/right neighbours only.
// mode 2 - line interlaced: left eye on even rows. Each eye has W x H/2 pixels; for SBS the
//          eye is halved horizontally (2-pixel average) and its rows are interpolated vertically.
// swap_eyes exchanges left and right.

Texture2D<float4> image : register(t0);

cbuffer stereo_remap_cbuffer : register(b4) {
    int mode;
    int swap_eyes;
};

float4 row_pair_average(uint x, uint row)
{
    return 0.5 * (image.Load(int3(x, row, 0)) + image.Load(int3(x + 1, row, 0)));
}

float4 main_ps(float4 pos : SV_Position) : SV_Target
{
    uint width, height;
    image.GetDimensions(width, height);

    uint2 out_pos = uint2(pos.xy);
    uint half_width = width / 2;
    bool right = out_pos.x >= half_width;
    uint i = right ? out_pos.x - half_width : out_pos.x;
    uint eye = (right ? 1u : 0u) ^ (uint) swap_eyes;  // 0 = left eye
    uint x = min(2 * i, width - 2);

    if (mode == 1) {  // checkerboard, raw: no reconstruction (rows offset by one pixel)
        return image.Load(int3(min(2 * i + ((out_pos.y & 1) ^ eye), width - 1), out_pos.y, 0));
    }

    if (mode == 3 || mode == 4) {
        // All output rows sample the eye at even columns 2i, so vertical edges stay straight.
        // Rows where this eye sits on odd columns don't have a sample there: rebuild it from the
        // nearest samples of the same eye (mode 3: left/right/above/below, mode 4: left/right).
        int xc = (int) min(2 * i, width - 2);
        int y = (int) out_pos.y;
        uint phase = (out_pos.y & 1) ^ eye;
        if (phase == 0) {
            return image.Load(int3(xc, y, 0));
        }
        int xl = xc > 0 ? xc - 1 : xc + 1;
        if (mode == 4) {
            return 0.5 * (image.Load(int3(xl, y, 0)) + image.Load(int3(xc + 1, y, 0)));
        }
        int yu = y > 0 ? y - 1 : y + 1;
        int yd = y + 1 < (int) height ? y + 1 : y - 1;
        return 0.25 * (image.Load(int3(xl, y, 0)) + image.Load(int3(xc + 1, y, 0)) +
                       image.Load(int3(xc, yu, 0)) + image.Load(int3(xc, yd, 0)));
    }

    // mode 2: line interlaced, rows 2k + eye belong to this eye (H/2 rows per eye)
    uint eye_rows = height / 2;
    float eye_y = max((out_pos.y + 0.5) * 0.5 - 0.5, 0.0);
    uint k0 = min((uint) eye_y, eye_rows - 1);
    uint k1 = min(k0 + 1, eye_rows - 1);
    float t = saturate(eye_y - k0);
    float4 c0 = row_pair_average(x, min(2 * k0 + eye, height - 1));
    float4 c1 = row_pair_average(x, min(2 * k1 + eye, height - 1));
    return lerp(c0, c1, t);
}
