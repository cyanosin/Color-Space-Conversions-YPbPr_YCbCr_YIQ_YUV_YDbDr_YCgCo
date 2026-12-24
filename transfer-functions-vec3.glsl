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

vec3 sRGB_EOTF(vec3 V)
{
    return mix(
        pow((V + 0.055) / 1.055, vec3(2.4)),
        V / 12.92,
        lessThanEqual(V, vec3(0.04045))
    );
}

vec3 sRGB_iEOTF(vec3 L)
{
    return mix(
        1.055 * pow(L, vec3(1.0 / 2.4)) - 0.055,
        12.92 * L,
        lessThanEqual(L, vec3(0.0031308))
    );
}

vec3 BT709_OETF(vec3 L)
{
    return mix(
        1.099 * pow(L, vec3(0.45)) - 0.099,
        4.5 * L,
        lessThan(L, vec3(0.018))
    );
}

vec3 BT709_iOETF(vec3 V)
{
    return mix(
        pow((V + 0.099) / 1.099, vec3(1.0 / 0.45)),
        V / 4.5,
        lessThan(V, vec3(0.081))
    );
}

vec3 BT1886_EOTF(vec3 V)
{
    return pow(V, vec3(2.4));
}

vec3 BT1886_iEOTF(vec3 L)
{
    return pow(L, vec3(1.0 / 2.4));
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

vec3 CRT_EOTF(vec3 V)
{
    return mix(
        pow(V, vec3(CRT_ALPHA1)),
        pow(CRT_VC, CRT_ALPHA1 - CRT_ALPHA2) * pow(V, vec3(CRT_ALPHA2)),
        lessThan(V, vec3(CRT_VC))
    );
}

vec3 CRT_iEOTF(vec3 L)
{
    return mix(
        pow(L, vec3(1.0 / CRT_ALPHA1)),
        pow(L / pow(CRT_VC, CRT_ALPHA1 - CRT_ALPHA2), vec3(1.0 / CRT_ALPHA2)),
        lessThan(L, vec3(pow(CRT_VC, CRT_ALPHA1)))
    );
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

vec3 PQ_OOTF(vec3 L)
{
    const vec3 E = max(L, vec3(0.0));

    const vec3 E709 = mix(
        1.099 * pow(59.5208 * E, vec3(0.45)) - 0.099,
        267.84 * E,
        lessThanEqual(E, vec3(0.0003024))
    );

    return 100.0 * pow(E709, vec3(2.4));
}

vec3 PQ_iOOTF(vec3 L)
{
    const vec3 E709 = pow(max(L, vec3(0.0)) / 100.0, vec3(1.0 / 2.4));

    return mix(
        pow((E709 + 0.099) / 1.099, vec3(1.0 / 0.45)) / 59.5208,
        E709 / 267.84,
        lessThanEqual(E709, vec3(0.080994816))
    );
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

vec3 HLG_OETF(vec3 L)
{
    return mix(
        HLG_A * log(max(12.0 * L - HLG_B, vec3(4.0 * HLG_A))) + HLG_C,
        sqrt(3.0 * L),
        lessThanEqual(L, vec3(1.0 / 12.0))
    );
}

vec3 HLG_iOETF(vec3 V)
{
    return mix(
        (exp((V - HLG_C) / HLG_A) + HLG_B) / 12.0,
        V * V / 3.0,
        lessThanEqual(V, vec3(0.5))
    );
}

float log10(float x)
{
    return log2(x) / log2(10.0);
}

#define HLG_ALPHA 1000.0
#define HLG_GAMMA ((HLG_ALPHA >= 400.0 && HLG_ALPHA <= 2000.0) \
    ? 1.2 + 0.42 * log10(HLG_ALPHA / 1000.0) \
    : 1.2 * pow(1.111, log2(HLG_ALPHA / 1000.0)))

vec3 HLG_OOTF(vec3 L, float Y)
{
    if (Y <= 0.0) return vec3(0.0);

    return HLG_ALPHA * pow(Y, HLG_GAMMA - 1.0) * L;
}

vec3 HLG_iOOTF(vec3 L, float Y)
{
    if (Y <= 0.0) return vec3(0.0);

    return pow(Y / HLG_ALPHA, (1.0 - HLG_GAMMA) / HLG_GAMMA) * L / HLG_ALPHA;
}

vec3 HLG_EOTF(vec3 V, float Y)
{
    return HLG_OOTF(HLG_iOETF(V), Y);
}

vec3 HLG_iEOTF(vec3 L, float Y)
{
    return HLG_OETF(HLG_iOOTF(L, Y));
}

vec3 DCDM_EOTF(vec3 V)
{
    return (52.37 / 48.0) * pow(V, vec3(2.6));
}

vec3 DCDM_iEOTF(vec3 L)
{
    return pow((48.0 / 52.37) * L, vec3(1.0 / 2.6));
}

vec3 ST240_EOTF(vec3 V)
{
    return mix(
        pow((V + 0.1115) / 1.1115, vec3(1.0 / 0.45)),
        V / 4.0,
        lessThan(V, vec3(0.0913))
    );
}

vec3 ST240_OETF(vec3 L)
{
    return mix(
        1.1115 * pow(L, vec3(0.45)) - 0.1115,
        4.0 * L,
        lessThan(L, vec3(0.0228))
    );
}
