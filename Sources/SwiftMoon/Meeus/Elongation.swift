//
//  Elongation.swift
//  SwiftMoon
//
//  Elongation of the Moon from the Sun in ecliptic longitude: the Moon's
//  apparent longitude minus the Sun's, 0..<360°. This is the quantity whose
//  zero crossing defines a new moon in Meeus ch. 49.
//
//  Moon: Meeus, Astronomical Algorithms, 2nd ed., ch. 47, eq. 47.1–47.6,
//  Table 47.A (longitude column, Σl) and the A1/A2 additive terms.
//  Sun: ch. 25, low accuracy, eq. 25.2–25.4 and the equation of the centre,
//  with the aberration constant of the "apparent longitude" step.
//
//  Both longitudes are referred to the mean equinox of date. Nutation in
//  longitude (Δψ) applies equally to both, so it cancels in the difference
//  and is not computed.
//

import Foundation

enum Elongation {

    /// Apparent elongation λ☾ − λ☉ in degrees, 0..<360, at a JDE (TT).
    static func apparent(jde: Double) -> Double {
        let T = (jde - JulianDay.j2000) / 36525  // eq. 22.1
        return Illumination.normalized(moonLongitude(T: T) - sunLongitude(T: T))
    }

    // MARK: Moon, ch. 47

    /// One row of Table 47.A: multiples of D, M, M′, F and the coefficient
    /// of the sine for Σl, in units of 0.000001°.
    private struct Term {
        let d: Double
        let m: Int
        let mp: Double
        let f: Double
        let l: Double
    }

    /// Table 47.A, longitude column (terms with Σl = 0 omitted).
    private static let table47A: [Term] = [
        Term(d: 0, m: 0, mp: 1, f: 0, l: 6_288_774),
        Term(d: 2, m: 0, mp: -1, f: 0, l: 1_274_027),
        Term(d: 2, m: 0, mp: 0, f: 0, l: 658_314),
        Term(d: 0, m: 0, mp: 2, f: 0, l: 213_618),
        Term(d: 0, m: 1, mp: 0, f: 0, l: -185_116),
        Term(d: 0, m: 0, mp: 0, f: 2, l: -114_332),
        Term(d: 2, m: 0, mp: -2, f: 0, l: 58_793),
        Term(d: 2, m: -1, mp: -1, f: 0, l: 57_066),
        Term(d: 2, m: 0, mp: 1, f: 0, l: 53_322),
        Term(d: 2, m: -1, mp: 0, f: 0, l: 45_758),
        Term(d: 0, m: 1, mp: -1, f: 0, l: -40_923),
        Term(d: 1, m: 0, mp: 0, f: 0, l: -34_720),
        Term(d: 0, m: 1, mp: 1, f: 0, l: -30_383),
        Term(d: 2, m: 0, mp: 0, f: -2, l: 15_327),
        Term(d: 0, m: 0, mp: 1, f: 2, l: -12_528),
        Term(d: 0, m: 0, mp: 1, f: -2, l: 10_980),
        Term(d: 4, m: 0, mp: -1, f: 0, l: 10_675),
        Term(d: 0, m: 0, mp: 3, f: 0, l: 10_034),
        Term(d: 4, m: 0, mp: -2, f: 0, l: 8_548),
        Term(d: 2, m: 1, mp: -1, f: 0, l: -7_888),
        Term(d: 2, m: 1, mp: 0, f: 0, l: -6_766),
        Term(d: 1, m: 0, mp: -1, f: 0, l: -5_163),
        Term(d: 1, m: 1, mp: 0, f: 0, l: 4_987),
        Term(d: 2, m: -1, mp: 1, f: 0, l: 4_036),
        Term(d: 2, m: 0, mp: 2, f: 0, l: 3_994),
        Term(d: 4, m: 0, mp: 0, f: 0, l: 3_861),
        Term(d: 2, m: 0, mp: -3, f: 0, l: 3_665),
        Term(d: 0, m: 1, mp: -2, f: 0, l: -2_689),
        Term(d: 2, m: 0, mp: -1, f: 2, l: -2_602),
        Term(d: 2, m: -1, mp: -2, f: 0, l: 2_390),
        Term(d: 1, m: 0, mp: 1, f: 0, l: -2_348),
        Term(d: 2, m: -2, mp: 0, f: 0, l: 2_236),
        Term(d: 0, m: 1, mp: 2, f: 0, l: -2_120),
        Term(d: 0, m: 2, mp: 0, f: 0, l: -2_069),
        Term(d: 2, m: -2, mp: -1, f: 0, l: 2_048),
        Term(d: 2, m: 0, mp: 1, f: -2, l: -1_773),
        Term(d: 2, m: 0, mp: 0, f: 2, l: -1_595),
        Term(d: 4, m: -1, mp: -1, f: 0, l: 1_215),
        Term(d: 0, m: 0, mp: 2, f: 2, l: -1_110),
        Term(d: 3, m: 0, mp: -1, f: 0, l: -892),
        Term(d: 2, m: 1, mp: 1, f: 0, l: -810),
        Term(d: 4, m: -1, mp: -2, f: 0, l: 759),
        Term(d: 0, m: 2, mp: -1, f: 0, l: -713),
        Term(d: 2, m: 2, mp: -1, f: 0, l: -700),
        Term(d: 2, m: 1, mp: -2, f: 0, l: 691),
        Term(d: 2, m: -1, mp: 0, f: -2, l: 596),
        Term(d: 4, m: 0, mp: 1, f: 0, l: 549),
        Term(d: 0, m: 0, mp: 4, f: 0, l: 537),
        Term(d: 4, m: -1, mp: 0, f: 0, l: 520),
        Term(d: 1, m: 0, mp: -2, f: 0, l: -487),
        Term(d: 2, m: 1, mp: 0, f: -2, l: -399),
        Term(d: 0, m: 0, mp: 2, f: -2, l: -381),
        Term(d: 1, m: 1, mp: 1, f: 0, l: 351),
        Term(d: 3, m: 0, mp: -2, f: 0, l: -340),
        Term(d: 4, m: 0, mp: -3, f: 0, l: 330),
        Term(d: 2, m: -1, mp: 2, f: 0, l: 327),
        Term(d: 0, m: 2, mp: 1, f: 0, l: -323),
        Term(d: 1, m: 1, mp: -1, f: 0, l: 299),
        Term(d: 2, m: 0, mp: 3, f: 0, l: 294),
    ]

    /// Geometric longitude of the Moon, mean equinox of date, in degrees.
    static func moonLongitude(T: Double) -> Double {
        let T2 = T * T
        let T3 = T2 * T
        let T4 = T3 * T

        // Moon's mean longitude, eq. 47.1.
        let Lp = 218.3164477 + 481267.88123421 * T - 0.0015786 * T2 + T3 / 538_841
            - T4 / 65_194_000
        // Mean elongation, eq. 47.2.
        let D = 297.8501921 + 445267.1114034 * T - 0.0018819 * T2 + T3 / 545_868
            - T4 / 113_065_000
        // Sun's mean anomaly, eq. 47.3.
        let M = 357.5291092 + 35999.0502909 * T - 0.0001536 * T2 + T3 / 24_490_000
        // Moon's mean anomaly, eq. 47.4.
        let Mp = 134.9633964 + 477198.8675055 * T + 0.0087414 * T2 + T3 / 69_699
            - T4 / 14_712_000
        // Moon's argument of latitude, eq. 47.5.
        let F = 93.2720950 + 483202.0175233 * T - 0.0036539 * T2 - T3 / 3_526_000
            + T4 / 863_310_000
        // Eccentricity factor, eq. 47.6.
        let E = 1 - 0.002516 * T - 0.0000074 * T2

        // Additive terms (ch. 47, after eq. 47.6).
        let A1 = 119.75 + 131.849 * T
        let A2 = 53.09 + 479264.290 * T

        let d = radians(Illumination.normalized(D))
        let m = radians(Illumination.normalized(M))
        let mp = radians(Illumination.normalized(Mp))
        let f = radians(Illumination.normalized(F))

        var sigmaL = 0.0
        for term in table47A {
            let argument = term.d * d + Double(term.m) * m + term.mp * mp + term.f * f
            var coefficient = term.l
            switch abs(term.m) {
            case 1: coefficient *= E
            case 2: coefficient *= E * E
            default: break
            }
            sigmaL += coefficient * sin(argument)
        }
        sigmaL += 3958 * sin(radians(Illumination.normalized(A1)))
        sigmaL += 1962 * sin(radians(Illumination.normalized(Lp - F)))
        sigmaL += 318 * sin(radians(Illumination.normalized(A2)))

        return Lp + sigmaL / 1_000_000
    }

    // MARK: Sun, ch. 25

    /// Longitude of the Sun corrected for aberration (but not nutation),
    /// mean equinox of date, in degrees.
    static func sunLongitude(T: Double) -> Double {
        let T2 = T * T
        // Geometric mean longitude, eq. 25.2.
        let L0 = 280.46646 + 36000.76983 * T + 0.0003032 * T2
        // Mean anomaly, eq. 25.3.
        let M = radians(Illumination.normalized(357.52911 + 35999.05029 * T - 0.0001537 * T2))
        // Equation of the centre (ch. 25).
        let C =
            (1.914602 - 0.004817 * T - 0.000014 * T2) * sin(M)
            + (0.019993 - 0.000101 * T) * sin(2 * M)
            + 0.000289 * sin(3 * M)
        // True longitude ☉ = L0 + C; aberration −0.00569° (ch. 25,
        // "apparent longitude"). The −0.00478° sin Ω term there is nutation,
        // which cancels against the Moon's.
        return L0 + C - 0.00569
    }

    private static func radians(_ degrees: Double) -> Double { degrees * .pi / 180 }
}
