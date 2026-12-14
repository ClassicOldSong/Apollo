// Fullscreen triangle for the stereo remap pre-pass (no texture coordinates needed:
// the pixel shader works with integer pixel positions).

float4 main_vs(uint vertex_id : SV_VertexID) : SV_Position
{
    float2 pos = vertex_id == 0 ? float2(-1, -1) : (vertex_id == 1 ? float2(-1, 3) : float2(3, -1));
    return float4(pos, 0, 1);
}
