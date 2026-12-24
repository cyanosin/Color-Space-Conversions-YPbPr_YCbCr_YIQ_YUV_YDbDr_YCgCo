/*
    -- Primary References --
    https://www.itu.int/rec/T-REC-H.273-202407-I/en
    https://pub.smpte.org/doc/rp177/19931101-pub/
    https://dn710804.ca.archive.org/0/items/gov.law.cie.15.2004/cie.15.2004.pdf
    https://pub.smpte.org/doc/st2085/20150326-pub/

    -- Secondary References --
    https://www.govinfo.gov/content/pkg/CFR-2013-title47-vol4/pdf/CFR-2013-title47-vol4-sec73-682.pdf
    https://www.itu.int/rec/R-REC-BT.1700-0-200502-I/en
    https://pub.smpte.org/doc/rp145/20041108-pub/
    https://www.itu.int/dms_pubrec/itu-r/rec/bt/R-REC-BT.709-6-201506-I!!PDF-E.pdf
    https://pub.smpte.org/doc/eg432-1/20101110-pub/
    https://www.itu.int/dms_pubrec/itu-r/rec/bt/R-REC-BT.2020-2-201510-I!!PDF-E.pdf
*/

/*
    --- Chromaticity Coordinates ---

      | -- NTSC 1953 ------- | -- PAL / SECAM ------- | -- SMPTE C ----------- | -- BT.709 / sRGB ----- | -- P3 ---------------- | -- BT.2020 ----------- |
    R | x = 0.67,  y = 0.33  | x = 0.64,   y = 0.33   | x = 0.630,  y = 0.340  | x = 0.640,  y = 0.330  | x = 0.680,  y = 0.320  | x = 0.708,  y = 0.292  |
    G | x = 0.21,  y = 0.71  | x = 0.29,   y = 0.60   | x = 0.310,  y = 0.595  | x = 0.300,  y = 0.600  | x = 0.265,  y = 0.690  | x = 0.170,  y = 0.797  |
    B | x = 0.14,  y = 0.08  | x = 0.15,   y = 0.06   | x = 0.155,  y = 0.070  | x = 0.150,  y = 0.060  | x = 0.150,  y = 0.060  | x = 0.131,  y = 0.046  |
    W | x = 0.310, y = 0.316 | x = 0.3127, y = 0.3290 | x = 0.3127, y = 0.3290 | x = 0.3127, y = 0.3290 | x = 0.3127, y = 0.3290 | x = 0.3127, y = 0.3290 |
*/

#define xyR vec2(0.640,  0.330)
#define xyG vec2(0.300,  0.600)
#define xyB vec2(0.150,  0.060)
#define xyW vec2(0.3127, 0.3290)

#define zR (1.0 - xyR.x - xyR.y)
#define zG (1.0 - xyG.x - xyG.y)
#define zB (1.0 - xyB.x - xyB.y)
#define zW (1.0 - xyW.x - xyW.y)

#define XYZ_W vec3(xyW.x / xyW.y, 1.0, zW / xyW.y)

#define K_DEN (xyW.y * ( \
    xyR.x * (xyG.y * zB - xyB.y * zG) + \
    xyG.x * (xyB.y * zR - xyR.y * zB) + \
    xyB.x * (xyR.y * zG - xyG.y * zR)))

#define KR (xyR.y * ( \
    xyW.x * (xyG.y * zB - xyB.y * zG) + \
    xyW.y * (xyB.x * zG - xyG.x * zB) + \
    zW * (xyG.x * xyB.y - xyB.x * xyG.y)) / K_DEN)

#define KB (xyB.y * ( \
    xyW.x * (xyR.y * zG - xyG.y * zR) + \
    xyW.y * (xyG.x * zR - xyR.x * zG) + \
    zW * (xyR.x * xyG.y - xyG.x * xyR.y)) / K_DEN)

#define KG (1.0 - KR - KB)

vec3 RGB_to_XYZ(vec3 RGB)
{
    const vec3 R = vec3(xyR, zR);
    const vec3 G = vec3(xyG, zG);
    const vec3 B = vec3(xyB, zB);

    const mat3 P = mat3(R, G, B);

    const vec3 C = inverse(P) * XYZ_W;

    const mat3 NPM = P * mat3(
        C.r, 0.0, 0.0,
        0.0, C.g, 0.0,
        0.0, 0.0, C.b
    );

    return NPM * RGB;
}

vec3 XYZ_to_RGB(vec3 XYZ)
{
    const vec3 R = vec3(xyR, zR);
    const vec3 G = vec3(xyG, zG);
    const vec3 B = vec3(xyB, zB);

    const mat3 P = mat3(R, G, B);

    const vec3 C = inverse(P) * XYZ_W;

    const mat3 NPM = P * mat3(
        C.r, 0.0, 0.0,
        0.0, C.g, 0.0,
        0.0, 0.0, C.b
    );

    return inverse(NPM) * XYZ;
}

float CIE_f(float t)
{
    return t <= 216.0 / 24389.0
        ? (841.0 / 108.0) * t + 16.0 / 116.0
        : pow(t, 1.0 / 3.0);
}

float CIE_inv_f(float t)
{
    return t <= 24.0 / 116.0
        ? (108.0 / 841.0) * (t - 16.0 / 116.0)
        : t * t * t;
}

vec3 CIE_f(vec3 t)
{
    return vec3(CIE_f(t.x), CIE_f(t.y), CIE_f(t.z));
}

vec3 CIE_inv_f(vec3 t)
{
    return vec3(CIE_inv_f(t.x), CIE_inv_f(t.y), CIE_inv_f(t.z));
}

vec3 XYZ_to_Lab(vec3 XYZ)
{
    const vec3 f = CIE_f(XYZ / XYZ_W);

    const float L = 116.0 *  f.y - 16.0;
    const float a = 500.0 * (f.x - f.y);
    const float b = 200.0 * (f.y - f.z);

    return vec3(L, a, b);
}

vec3 Lab_to_XYZ(vec3 Lab)
{
    const float fy = (Lab.x + 16.0) / 116.0;

    const vec3 f = vec3(fy + Lab.y / 500.0, fy, fy - Lab.z / 200.0);

    return XYZ_W * CIE_inv_f(f);
}

vec3 RGB_to_Lab(vec3 RGB)
{
    return XYZ_to_Lab(RGB_to_XYZ(RGB));
}

vec3 Lab_to_RGB(vec3 Lab)
{
    return XYZ_to_RGB(Lab_to_XYZ(Lab));
}

vec2 XYZ_to_uvPrime(vec3 XYZ)
{
    const float d = XYZ.x + 15.0 * XYZ.y + 3.0 * XYZ.z;

    if (d == 0.0) return vec2(0.0);

    return vec2(4.0 * XYZ.x, 9.0 * XYZ.y) / d;
}

vec3 XYZ_to_Luv(vec3 XYZ)
{
    const float L = 116.0 * CIE_f(XYZ.y / XYZ_W.y) - 16.0;

    const vec2 uv = XYZ_to_uvPrime(XYZ);
    const vec2 uvWhite = XYZ_to_uvPrime(XYZ_W);

    return vec3(L, 13.0 * L * (uv - uvWhite));
}

vec3 Luv_to_XYZ(vec3 Luv)
{
    if (Luv.x == 0.0) return vec3(0.0);

    const float fy = (Luv.x + 16.0) / 116.0;

    const vec2 uv = Luv.yz / (13.0 * Luv.x) + XYZ_to_uvPrime(XYZ_W);

    if (uv.y == 0.0) return vec3(0.0);

    const float Y = XYZ_W.y * CIE_inv_f(fy);
    const float Z = Y * (12.0 - 3.0 * uv.x - 20.0 * uv.y) / (4.0 * uv.y);
    const float X = 9.0 * Y * uv.x / (4.0 * uv.y);

    return vec3(X, Y, Z);
}

vec3 RGB_to_Luv(vec3 RGB)
{
    return XYZ_to_Luv(RGB_to_XYZ(RGB));
}

vec3 Luv_to_RGB(vec3 Luv)
{
    return XYZ_to_RGB(Luv_to_XYZ(Luv));
}

#define PQ_M1 (2610.0 / 4096.0 * 0.25)
#define PQ_M2 (2523.0 / 4096.0 * 128.0)
#define PQ_C1 (PQ_C3 - PQ_C2 + 1.0)
#define PQ_C2 (2413.0 / 4096.0 * 32.0)
#define PQ_C3 (2392.0 / 4096.0 * 32.0)

vec3 PQ_EOTF(vec3 V)
{
    const vec3 E = pow(V, vec3(1.0 / PQ_M2));

    return 10000.0 * pow(max(E - PQ_C1, vec3(0.0)) / (PQ_C2 - PQ_C3 * E), vec3(1.0 / PQ_M1));
}

vec3 PQ_iEOTF(vec3 L)
{
    const vec3 E = pow(L / 10000.0, vec3(PQ_M1));

    return pow((PQ_C1 + PQ_C2 * E) / (1.0 + PQ_C3 * E), vec3(PQ_M2));
}

#define PQ_REFERENCE_LUMINANCE 500.0

vec3 XYZ_to_YDzDx_PQ(vec3 XYZ)
{
    XYZ = PQ_iEOTF(PQ_REFERENCE_LUMINANCE * XYZ);

    const vec3 W = PQ_iEOTF(PQ_REFERENCE_LUMINANCE * XYZ_W);

    const float C1 = min(1.0, W.y / W.z);
    const float C2 = min(1.0, W.y / W.x);

    const float Y  = XYZ.y;
    const float Dz = (C1 * XYZ.z - Y) / 2.0;
    const float Dx = (XYZ.x - C2 * Y) / 2.0;

    return vec3(Y, Dz, Dx);
}

vec3 YDzDx_PQ_to_XYZ(vec3 YDD)
{
    const vec3 W = PQ_iEOTF(PQ_REFERENCE_LUMINANCE * XYZ_W);

    const float C1 = min(1.0, W.y / W.z);
    const float C2 = min(1.0, W.y / W.x);

    const float Y = YDD.x;
    const float Z = (2.0 * YDD.y + Y) / C1;
    const float X = 2.0 * YDD.z + C2 * Y;

    return PQ_EOTF(vec3(X, Y, Z)) / PQ_REFERENCE_LUMINANCE;
}

vec3 RGB_to_YDzDx_PQ(vec3 RGB)
{
    return XYZ_to_YDzDx_PQ(RGB_to_XYZ(RGB));
}

vec3 YDzDx_PQ_to_RGB(vec3 YDD)
{
    return XYZ_to_RGB(YDzDx_PQ_to_XYZ(YDD));
}
