/*
    -- Primary References --
    https://www.itu.int/rec/T-REC-H.273-202407-I/en
    https://pub.smpte.org/doc/st170/20041130-pub/
    https://www.itu.int/rec/R-REC-BT.1700-0-200502-I/en

    -- Secondary References --
    https://www.govinfo.gov/content/pkg/CFR-2013-title47-vol4/pdf/CFR-2013-title47-vol4-sec73-682.pdf
    https://www.itu.int/rec/R-REC-BT.470-6-199811-S/en
    https://www.itu.int/dms_pubrec/itu-r/rec/bt/R-REC-BT.601-7-201103-I!!PDF-E.pdf
    https://pub.smpte.org/doc/st240/19991111-pub/
    https://www.itu.int/dms_pubrec/itu-r/rec/bt/R-REC-BT.709-6-201506-I!!PDF-E.pdf
    https://www.itu.int/dms_pubrec/itu-r/rec/bt/R-REC-BT.2020-2-201510-I!!PDF-E.pdf
*/

/*
    --- Matrix Coefficients ---

    FCC 1953:   Kr = 0.30,   Kb = 0.11
    BT.470/601: Kr = 0.299,  Kb = 0.114
    SMPTE 240M: Kr = 0.212,  Kb = 0.087
    BT.709:     Kr = 0.2126, Kb = 0.0722
    BT.2020:    Kr = 0.2627, Kb = 0.0593
*/

#define Kr 0.2126
#define Kb 0.0722
#define Kg (1.0 - Kr - Kb)

vec3 RGB_to_YPbPr(vec3 RGB)
{
    const float Y  = dot(RGB, vec3(Kr, Kg, Kb));
    const float Pb = (RGB.b - Y) / (2.0 * (1.0 - Kb));
    const float Pr = (RGB.r - Y) / (2.0 * (1.0 - Kr));

    return vec3(Y, Pb, Pr);
}

vec3 YPbPr_to_RGB(vec3 YPP)
{
    const float Y  = YPP.x;
    const float Pb = YPP.y;
    const float Pr = YPP.z;

    const float R = Y + 2.0 * (1.0 - Kr) * Pr;
    const float B = Y + 2.0 * (1.0 - Kb) * Pb;
    const float G = (Y - Kr * R - Kb * B) / Kg;

    return vec3(R, G, B);
}

float INT(float x)
{
    return floor(x + 0.5);
}

uvec3 RGB_to_YCbCr(vec3 RGB)
{
    const float Y  = dot(RGB, vec3(Kr, Kg, Kb));
    const float Pb = (RGB.b - Y) / (2.0 * (1.0 - Kb));
    const float Pr = (RGB.r - Y) / (2.0 * (1.0 - Kr));

    const uint Yd = uint(clamp(INT(219.0 * Y  +  16.0), 0.0, 255.0));
    const uint Cb = uint(clamp(INT(224.0 * Pb + 128.0), 0.0, 255.0));
    const uint Cr = uint(clamp(INT(224.0 * Pr + 128.0), 0.0, 255.0));

    return uvec3(Yd, Cb, Cr);
}

vec3 YCbCr_to_RGB(uvec3 YCC)
{
    const float Y  = (float(YCC.x) -  16.0) / 219.0;
    const float Pb = (float(YCC.y) - 128.0) / 224.0;
    const float Pr = (float(YCC.z) - 128.0) / 224.0;

    const float R = Y + 2.0 * (1.0 - Kr) * Pr;
    const float B = Y + 2.0 * (1.0 - Kb) * Pb;
    const float G = (Y - Kr * R - Kb * B) / Kg;

    return vec3(R, G, B);
}

uvec3 RGB_to_YCbCr_FR(vec3 RGB)
{
    const float Y  = dot(RGB, vec3(Kr, Kg, Kb));
    const float Pb = (RGB.b - Y) / (2.0 * (1.0 - Kb));
    const float Pr = (RGB.r - Y) / (2.0 * (1.0 - Kr));

    const uint Yd = uint(clamp(INT(255.0 * Y),          0.0, 255.0));
    const uint Cb = uint(clamp(INT(255.0 * Pb + 128.0), 0.0, 255.0));
    const uint Cr = uint(clamp(INT(255.0 * Pr + 128.0), 0.0, 255.0));

    return uvec3(Yd, Cb, Cr);
}

vec3 YCbCr_FR_to_RGB(uvec3 YCC)
{
    const float Y  =  float(YCC.x)          / 255.0;
    const float Pb = (float(YCC.y) - 128.0) / 255.0;
    const float Pr = (float(YCC.z) - 128.0) / 255.0;

    const float R = Y + 2.0 * (1.0 - Kr) * Pr;
    const float B = Y + 2.0 * (1.0 - Kb) * Pb;
    const float G = (Y - Kr * R - Kb * B) / Kg;

    return vec3(R, G, B);
}

vec3 RGB_to_YCbCr_UNORM(vec3 RGB)
{
    const float Y  = dot(RGB, vec3(Kr, Kg, Kb));
    const float Cb = (RGB.b - Y) / (2.0 * (1.0 - Kb)) + 0.5;
    const float Cr = (RGB.r - Y) / (2.0 * (1.0 - Kr)) + 0.5;

    return vec3(Y, Cb, Cr);
}

vec3 YCbCr_UNORM_to_RGB(vec3 YCC)
{
    const float Y  = YCC.x;
    const float Pb = YCC.y - 0.5;
    const float Pr = YCC.z - 0.5;

    const float R = Y + 2.0 * (1.0 - Kr) * Pr;
    const float B = Y + 2.0 * (1.0 - Kb) * Pb;
    const float G = (Y - Kr * R - Kb * B) / Kg;

    return vec3(R, G, B);
}

float BT709_OETF(float L)
{
    return L < 0.018
        ? 4.5 * L
        : 1.099 * pow(L, 0.45) - 0.099;
}

float BT709_iOETF(float V)
{
    return V < 0.081
        ? V / 4.5
        : pow((V + 0.099) / 1.099, 1.0 / 0.45);
}

vec3 BT709_OETF(vec3 L)
{
    return vec3(BT709_OETF(L.x), BT709_OETF(L.y), BT709_OETF(L.z));
}

vec3 BT709_iOETF(vec3 V)
{
    return vec3(BT709_iOETF(V.x), BT709_iOETF(V.y), BT709_iOETF(V.z));
}

#define NB (BT709_OETF(1.0 - Kb))
#define PB (1.0 - BT709_OETF(Kb))
#define NR (BT709_OETF(1.0 - Kr))
#define PR (1.0 - BT709_OETF(Kr))

vec3 RGB_to_YPbPr_CL(vec3 RGB)
{
    const float Y = BT709_OETF(dot(RGB, vec3(Kr, Kg, Kb)));

    RGB = BT709_OETF(RGB);

    const float Pb = (RGB.b - Y) / (2.0 * (RGB.b - Y <= 0.0 ? NB : PB));
    const float Pr = (RGB.r - Y) / (2.0 * (RGB.r - Y <= 0.0 ? NR : PR));

    return vec3(Y, Pb, Pr);
}

vec3 YPbPr_CL_to_RGB(vec3 YPP)
{
    float       Y  = YPP.x;
    const float Pb = YPP.y;
    const float Pr = YPP.z;

    float R = Y + 2.0 * (Pr <= 0.0 ? NR : PR) * Pr;
    float B = Y + 2.0 * (Pb <= 0.0 ? NB : PB) * Pb;

    Y = BT709_iOETF(Y);
    R = BT709_iOETF(R);
    B = BT709_iOETF(B);

    const float G = (Y - Kr * R - Kb * B) / Kg;

    return vec3(R, G, B);
}

uvec3 RGB_to_YCbCr_CL(vec3 RGB)
{
    const float Y = BT709_OETF(dot(RGB, vec3(Kr, Kg, Kb)));

    RGB = BT709_OETF(RGB);

    const float Pb = (RGB.b - Y) / (2.0 * (RGB.b - Y <= 0.0 ? NB : PB));
    const float Pr = (RGB.r - Y) / (2.0 * (RGB.r - Y <= 0.0 ? NR : PR));

    const uint Yd = uint(clamp(INT(219.0 * Y  +  16.0), 0.0, 255.0));
    const uint Cb = uint(clamp(INT(224.0 * Pb + 128.0), 0.0, 255.0));
    const uint Cr = uint(clamp(INT(224.0 * Pr + 128.0), 0.0, 255.0));

    return uvec3(Yd, Cb, Cr);
}

vec3 YCbCr_CL_to_RGB(uvec3 YCC)
{
    float       Y  = (float(YCC.x) -  16.0) / 219.0;
    const float Pb = (float(YCC.y) - 128.0) / 224.0;
    const float Pr = (float(YCC.z) - 128.0) / 224.0;

    float R = Y + 2.0 * (Pr <= 0.0 ? NR : PR) * Pr;
    float B = Y + 2.0 * (Pb <= 0.0 ? NB : PB) * Pb;

    Y = BT709_iOETF(Y);
    R = BT709_iOETF(R);
    B = BT709_iOETF(B);

    const float G = (Y - Kr * R - Kb * B) / Kg;

    return vec3(R, G, B);
}

uvec3 RGB_to_YCbCr_CL_FR(vec3 RGB)
{
    const float Y = BT709_OETF(dot(RGB, vec3(Kr, Kg, Kb)));

    RGB = BT709_OETF(RGB);

    const float Pb = (RGB.b - Y) / (2.0 * (RGB.b - Y <= 0.0 ? NB : PB));
    const float Pr = (RGB.r - Y) / (2.0 * (RGB.r - Y <= 0.0 ? NR : PR));

    const uint Yd = uint(clamp(INT(255.0 * Y),          0.0, 255.0));
    const uint Cb = uint(clamp(INT(255.0 * Pb + 128.0), 0.0, 255.0));
    const uint Cr = uint(clamp(INT(255.0 * Pr + 128.0), 0.0, 255.0));

    return uvec3(Yd, Cb, Cr);
}

vec3 YCbCr_CL_FR_to_RGB(uvec3 YCC)
{
    float       Y  =  float(YCC.x)          / 255.0;
    const float Pb = (float(YCC.y) - 128.0) / 255.0;
    const float Pr = (float(YCC.z) - 128.0) / 255.0;

    float R = Y + 2.0 * (Pr <= 0.0 ? NR : PR) * Pr;
    float B = Y + 2.0 * (Pb <= 0.0 ? NB : PB) * Pb;

    Y = BT709_iOETF(Y);
    R = BT709_iOETF(R);
    B = BT709_iOETF(B);

    const float G = (Y - Kr * R - Kb * B) / Kg;

    return vec3(R, G, B);
}

vec3 RGB_to_YCbCr_CL_UNORM(vec3 RGB)
{
    const float Y = BT709_OETF(dot(RGB, vec3(Kr, Kg, Kb)));

    RGB = BT709_OETF(RGB);

    const float Cb = (RGB.b - Y) / (2.0 * (RGB.b - Y <= 0.0 ? NB : PB)) + 0.5;
    const float Cr = (RGB.r - Y) / (2.0 * (RGB.r - Y <= 0.0 ? NR : PR)) + 0.5;

    return vec3(Y, Cb, Cr);
}

vec3 YCbCr_CL_UNORM_to_RGB(vec3 YCC)
{
    float       Y  = YCC.x;
    const float Pb = YCC.y - 0.5;
    const float Pr = YCC.z - 0.5;

    float R = Y + 2.0 * (Pr <= 0.0 ? NR : PR) * Pr;
    float B = Y + 2.0 * (Pb <= 0.0 ? NB : PB) * Pb;

    Y = BT709_iOETF(Y);
    R = BT709_iOETF(R);
    B = BT709_iOETF(B);

    const float G = (Y - Kr * R - Kb * B) / Kg;

    return vec3(R, G, B);
}

vec3 RGB_to_YIQ(vec3 RGB)
{
    const float Y = dot(RGB, vec3(Kr, Kg, Kb));
    const float U = 0.492111 * (RGB.b - Y);
    const float V = 0.877283 * (RGB.r - Y);

    const float I = -U * sin(radians(33.0))
                  +  V * cos(radians(33.0));

    const float Q =  U * cos(radians(33.0))
                  +  V * sin(radians(33.0));

    return vec3(Y, I, Q);
}

vec3 YIQ_to_RGB(vec3 YIQ)
{
    const float Y = YIQ.x;
    const float I = YIQ.y;
    const float Q = YIQ.z;

    const float U = -I * sin(radians(33.0))
                  +  Q * cos(radians(33.0));

    const float V =  I * cos(radians(33.0))
                  +  Q * sin(radians(33.0));

    const float R = Y + V / 0.877283;
    const float B = Y + U / 0.492111;
    const float G = (Y - Kr * R - Kb * B) / Kg;

    return vec3(R, G, B);
}

vec3 RGB_to_YUV(vec3 RGB)
{
    const float Y = dot(RGB, vec3(Kr, Kg, Kb));
    const float U = 0.492111 * (RGB.b - Y);
    const float V = 0.877283 * (RGB.r - Y);

    return vec3(Y, U, V);
}

vec3 YUV_to_RGB(vec3 YUV)
{
    const float Y = YUV.x;
    const float U = YUV.y;
    const float V = YUV.z;

    const float R = Y + V / 0.877283;
    const float B = Y + U / 0.492111;
    const float G = (Y - Kr * R - Kb * B) / Kg;

    return vec3(R, G, B);
}

vec3 RGB_to_YDbDr(vec3 RGB)
{
    const float Y  = dot(RGB, vec3(Kr, Kg, Kb));
    const float Db =  1.505 * (RGB.b - Y);
    const float Dr = -1.902 * (RGB.r - Y);

    return vec3(Y, Db, Dr);
}

vec3 YDbDr_to_RGB(vec3 YDD)
{
    const float Y  = YDD.x;
    const float Db = YDD.y;
    const float Dr = YDD.z;

    const float R = Y + Dr / -1.902;
    const float B = Y + Db /  1.505;
    const float G = (Y - Kr * R - Kb * B) / Kg;

    return vec3(R, G, B);
}

vec3 RGB_to_YCgCo(vec3 RGB)
{
    const float Y  = 0.5 * RGB.g + 0.25 * (RGB.r + RGB.b);
    const float Cg = 0.5 * RGB.g - 0.25 * (RGB.r + RGB.b);
    const float Co = 0.5 * (RGB.r - RGB.b);

    return vec3(Y, Cg, Co);
}

vec3 YCgCo_to_RGB(vec3 YCC)
{
    const float Y  = YCC.x;
    const float Cg = YCC.y;
    const float Co = YCC.z;

    const float R = Y - Cg + Co;
    const float G = Y + Cg;
    const float B = Y - Cg - Co;

    return vec3(R, G, B);
}
