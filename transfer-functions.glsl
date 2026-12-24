/*
    -- References --
    https://cdn.standards.iteh.ai/samples/35876/24e0310d04e54233abf5d067e49a8eb7/IEC-61966-2-2-2003.pdf
    https://www.itu.int/dms_pubrec/itu-r/rec/bt/R-REC-BT.709-6-201506-I!!PDF-E.pdf
    https://www.itu.int/dms_pubrec/itu-r/rec/bt/R-REC-BT.1886-0-201103-I!!PDF-E.pdf
    https://www.itu.int/pub/R-REP-BT.2390-12-2025
    https://pub.smpte.org/doc/st2084/20140816-pub/
    https://www.itu.int/dms_pubrec/itu-r/rec/bt/R-REC-BT.2100-3-202502-I!!PDF-E.pdf
    https://pub.smpte.org/doc/eg432-1/20101110-pub/
    https://pub.smpte.org/doc/st240/19991111-pub/
*/

/*
    --- Transfer Functions ---

    Electro-Optical (EOTF): Maps nonlinear to display-linear
    Opto-Electrical (OETF): Maps scene-linear to nonlinear
    Opto-Optical    (OOTF): Maps scene-linear to display-linear
*/

float sRGB_EOTF(float V)
{
    return V <= 0.04045
        ? V / 12.92
        : pow((V + 0.055) / 1.055, 2.4);
}

float sRGB_iEOTF(float L)
{
    return L <= 0.0031308
        ? 12.92 * L
        : 1.055 * pow(L, 1.0 / 2.4) - 0.055;
}

vec3 sRGB_EOTF(vec3 V)
{
    return vec3(sRGB_EOTF(V.x), sRGB_EOTF(V.y), sRGB_EOTF(V.z));
}

vec3 sRGB_iEOTF(vec3 L)
{
    return vec3(sRGB_iEOTF(L.x), sRGB_iEOTF(L.y), sRGB_iEOTF(L.z));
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

float BT1886_EOTF(float V)
{
    return pow(V, 2.4);
}

float BT1886_iEOTF(float L)
{
    return pow(L, 1.0 / 2.4);
}

vec3 BT1886_EOTF(vec3 V)
{
    return vec3(BT1886_EOTF(V.x), BT1886_EOTF(V.y), BT1886_EOTF(V.z));
}

vec3 BT1886_iEOTF(vec3 L)
{
    return vec3(BT1886_iEOTF(L.x), BT1886_iEOTF(L.y), BT1886_iEOTF(L.z));
}

float SDR_OOTF(float L)
{
    return BT1886_EOTF(BT709_OETF(L));
}

float SDR_iOOTF(float L)
{
    return BT709_iOETF(BT1886_iEOTF(L));
}

vec3 SDR_OOTF(vec3 L)
{
    return BT1886_EOTF(BT709_OETF(L));
}

vec3 SDR_iOOTF(vec3 L)
{
    return BT709_iOETF(BT1886_iEOTF(L));
}

#define CRT_ALPHA1 2.6
#define CRT_ALPHA2 3.0
#define CRT_VC 0.35

float CRT_EOTF(float V)
{
    return V < CRT_VC
        ? pow(CRT_VC, CRT_ALPHA1 - CRT_ALPHA2) * pow(V, CRT_ALPHA2)
        : pow(V, CRT_ALPHA1);
}

float CRT_iEOTF(float L)
{
    return L < pow(CRT_VC, CRT_ALPHA1)
        ? pow(L / pow(CRT_VC, CRT_ALPHA1 - CRT_ALPHA2), 1.0 / CRT_ALPHA2)
        : pow(L, 1.0 / CRT_ALPHA1);
}

vec3 CRT_EOTF(vec3 V)
{
    return vec3(CRT_EOTF(V.x), CRT_EOTF(V.y), CRT_EOTF(V.z));
}

vec3 CRT_iEOTF(vec3 L)
{
    return vec3(CRT_iEOTF(L.x), CRT_iEOTF(L.y), CRT_iEOTF(L.z));
}

#define PQ_M1 (2610.0 / 4096.0 * 0.25)
#define PQ_M2 (2523.0 / 4096.0 * 128.0)
#define PQ_C1 (PQ_C3 - PQ_C2 + 1.0)
#define PQ_C2 (2413.0 / 4096.0 * 32.0)
#define PQ_C3 (2392.0 / 4096.0 * 32.0)

float PQ_EOTF(float V)
{
    const float E = pow(V, 1.0 / PQ_M2);

    return 10000.0 * pow(max(E - PQ_C1, 0.0) / (PQ_C2 - PQ_C3 * E), 1.0 / PQ_M1);
}

float PQ_iEOTF(float L)
{
    const float E = pow(L / 10000.0, PQ_M1);

    return pow((PQ_C1 + PQ_C2 * E) / (1.0 + PQ_C3 * E), PQ_M2);
}

vec3 PQ_EOTF(vec3 V)
{
    return vec3(PQ_EOTF(V.x), PQ_EOTF(V.y), PQ_EOTF(V.z));
}

vec3 PQ_iEOTF(vec3 L)
{
    return vec3(PQ_iEOTF(L.x), PQ_iEOTF(L.y), PQ_iEOTF(L.z));
}

float PQ_OOTF(float L)
{
    const float E = max(L, 0.0);

    const float E709 = E <= 0.0003024
        ? 267.84 * E
        : 1.099 * pow(59.5208 * E, 0.45) - 0.099;

    return 100.0 * pow(E709, 2.4);
}

float PQ_iOOTF(float L)
{
    const float E709 = pow(max(L, 0.0) / 100.0, 1.0 / 2.4);

    return E709 <= 0.080994816
        ? E709 / 267.84
        : pow((E709 + 0.099) / 1.099, 1.0 / 0.45) / 59.5208;
}

vec3 PQ_OOTF(vec3 L)
{
    return vec3(PQ_OOTF(L.x), PQ_OOTF(L.y), PQ_OOTF(L.z));
}

vec3 PQ_iOOTF(vec3 L)
{
    return vec3(PQ_iOOTF(L.x), PQ_iOOTF(L.y), PQ_iOOTF(L.z));
}

float PQ_OETF(float L)
{
    return PQ_iEOTF(PQ_OOTF(L));
}

float PQ_iOETF(float V)
{
    return PQ_iOOTF(PQ_EOTF(V));
}

vec3 PQ_OETF(vec3 L)
{
    return PQ_iEOTF(PQ_OOTF(L));
}

vec3 PQ_iOETF(vec3 V)
{
    return PQ_iOOTF(PQ_EOTF(V));
}

#define HLG_A 0.17883277
#define HLG_B (1.0 - 4.0 * HLG_A)
#define HLG_C (0.5 - HLG_A * log(4.0 * HLG_A))

float HLG_OETF(float L)
{
    return L <= 1.0 / 12.0
        ? sqrt(3.0 * L)
        : HLG_A * log(12.0 * L - HLG_B) + HLG_C;
}

float HLG_iOETF(float V)
{
    return V <= 0.5
        ? V * V / 3.0
        : (exp((V - HLG_C) / HLG_A) + HLG_B) / 12.0;
}

vec3 HLG_OETF(vec3 L)
{
    return vec3(HLG_OETF(L.x), HLG_OETF(L.y), HLG_OETF(L.z));
}

vec3 HLG_iOETF(vec3 V)
{
    return vec3(HLG_iOETF(V.x), HLG_iOETF(V.y), HLG_iOETF(V.z));
}

float log10(float x)
{
    return log2(x) / log2(10.0);
}

#define HLG_ALPHA 1000.0
#define HLG_GAMMA ((HLG_ALPHA >= 400.0 && HLG_ALPHA <= 2000.0) \
    ? 1.2 + 0.42 * log10(HLG_ALPHA / 1000.0) \
    : 1.2 * pow(1.111, log2(HLG_ALPHA / 1000.0)))

float HLG_OOTF(float L, float Y)
{
    if (Y <= 0.0) return 0.0;

    return HLG_ALPHA * pow(Y, HLG_GAMMA - 1.0) * L;
}

float HLG_iOOTF(float L, float Y)
{
    if (Y <= 0.0) return 0.0;

    return pow(Y / HLG_ALPHA, (1.0 - HLG_GAMMA) / HLG_GAMMA) * L / HLG_ALPHA;
}

vec3 HLG_OOTF(vec3 L, float Y)
{
    return vec3(HLG_OOTF(L.x, Y), HLG_OOTF(L.y, Y), HLG_OOTF(L.z, Y));
}

vec3 HLG_iOOTF(vec3 L, float Y)
{
    return vec3(HLG_iOOTF(L.x, Y), HLG_iOOTF(L.y, Y), HLG_iOOTF(L.z, Y));
}

float HLG_EOTF(float V, float Y)
{
    return HLG_OOTF(HLG_iOETF(V), Y);
}

float HLG_iEOTF(float L, float Y)
{
    return HLG_OETF(HLG_iOOTF(L, Y));
}

vec3 HLG_EOTF(vec3 V, float Y)
{
    return HLG_OOTF(HLG_iOETF(V), Y);
}

vec3 HLG_iEOTF(vec3 L, float Y)
{
    return HLG_OETF(HLG_iOOTF(L, Y));
}

float DCDM_EOTF(float V)
{
    return (52.37 / 48.0) * pow(V, 2.6);
}

float DCDM_iEOTF(float L)
{
    return pow((48.0 / 52.37) * L, 1.0 / 2.6);
}

vec3 DCDM_EOTF(vec3 V)
{
    return vec3(DCDM_EOTF(V.x), DCDM_EOTF(V.y), DCDM_EOTF(V.z));
}

vec3 DCDM_iEOTF(vec3 L)
{
    return vec3(DCDM_iEOTF(L.x), DCDM_iEOTF(L.y), DCDM_iEOTF(L.z));
}

float ST240_EOTF(float V)
{
    return V < 0.0913
        ? V / 4.0
        : pow((V + 0.1115) / 1.1115, 1.0 / 0.45);
}

float ST240_OETF(float L)
{
    return L < 0.0228
        ? 4.0 * L
        : 1.1115 * pow(L, 0.45) - 0.1115;
}

vec3 ST240_EOTF(vec3 V)
{
    return vec3(ST240_EOTF(V.x), ST240_EOTF(V.y), ST240_EOTF(V.z));
}

vec3 ST240_OETF(vec3 L)
{
    return vec3(ST240_OETF(L.x), ST240_OETF(L.y), ST240_OETF(L.z));
}
