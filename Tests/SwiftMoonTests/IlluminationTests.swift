//
//  IlluminationTests.swift
//  SwiftMoonTests
//

import Foundation
import Testing

@testable import SwiftMoon

struct IlluminationTests {

    /// Ch. 48 low precision vs DE440s. Measured maximum is 0.33 pp.
    @Test func fractionMatchesDE440s() {
        #expect(Fixture.shared.illumination.count >= 100)
        var maxError = 0.0
        for sample in Fixture.shared.illumination {
            let result = Illumination.compute(jde: sample.jdTT)
            let error = abs(result.fraction - sample.fraction) * 100
            maxError = max(maxError, error)
            #expect(error < 0.5, "jdTT \(sample.jdTT): \(error) pp")
        }
        print("Meeus ch. 48 illumination vs DE440s: max " + String(format: "%.3f pp", maxError))
    }

    /// Elongation against Skyfield's moon_phase. Ch. 47 / ch. 25 measured
    /// max 0.0108° raw and 0.0060° after pinning to the ch. 49 new moons.
    @Test func elongationMatchesDE440s() {
        var maxRaw = 0.0
        var maxPublic = 0.0
        for sample in Fixture.shared.illumination {
            let raw = angularDistance(Elongation.apparent(jde: sample.jdTT), sample.elongation)
            maxRaw = max(maxRaw, raw)
            #expect(raw < 0.02, "jdTT \(sample.jdTT): \(raw)°")

            let date = Date(timeIntervalSince1970: sample.unixUT1)
            let elongation = SwiftMoon.illumination(at: date).elongation
            let difference = angularDistance(elongation, sample.elongation)
            maxPublic = max(maxPublic, difference)
            #expect(difference < 0.02, "jdTT \(sample.jdTT): \(difference)°")
        }
        print("Elongation vs DE440s: raw max " + String(format: "%.4f°", maxRaw)
            + ", public max " + String(format: "%.4f°", maxPublic))
    }

    /// The raw ch. 47 / ch. 25 elongation at the DE440s new moon instants,
    /// where it should be 0. Measured max 38.6″ (about 76 s of Moon motion).
    @Test func rawElongationNearZeroAtDE440sNewMoons() {
        for moon in Fixture.shared.newMoons {
            let arcsec = angularDistance(Elongation.apparent(jde: moon.jdTT), 0) * 3600
            #expect(arcsec < 45, "k \(moon.k): \(arcsec)″")
        }
    }

    /// For every lunation in the fixture, elongation is exactly 0° at
    /// `newMoon(number:)` and in (359°, 360°) one minute before it.
    @Test func elongationCrossesZeroAtNewMoon() {
        for moon in Fixture.shared.newMoons {
            let instant = SwiftMoon.newMoon(number: moon.k)
            let at = SwiftMoon.illumination(at: instant).elongation
            #expect(at == 0, "k \(moon.k): \(at)° at new moon")
            let before = SwiftMoon.illumination(at: instant.addingTimeInterval(-60)).elongation
            #expect(before > 359 && before < 360, "k \(moon.k): \(before)° 1 min before")
        }
    }

    /// `isWaxing` agrees with `lunation(containing:)` within ±1 min of every
    /// new moon in the fixture: waning before the instant, waxing from it on.
    @Test func isWaxingAgreesWithLunationAroundNewMoon() {
        for moon in Fixture.shared.newMoons {
            let instant = SwiftMoon.newMoon(number: moon.k)
            for offset in stride(from: -60.0, through: 60.0, by: 5.0) {
                let date = instant.addingTimeInterval(offset)
                let inNewLunation = SwiftMoon.lunation(containing: date).lunationNumber == moon.k
                #expect(inNewLunation == (offset >= 0))
                #expect(
                    SwiftMoon.illumination(at: date).isWaxing == inNewLunation,
                    "k \(moon.k), offset \(offset) s"
                )
            }
        }
    }

    /// The downstream app's reproduction: minutes after a new moon that
    /// elongation still reads > 180°, and before it already < 180°. Was 37
    /// and 32 with ch. 48 elongation.
    @Test func downstreamReproduction() {
        var worstAfter = 0.0
        var worstBefore = 0.0
        for k in 250...330 {
            let t = SwiftMoon.newMoon(number: k)
            var m = 0.0
            while SwiftMoon.illumination(at: t.addingTimeInterval(m * 60)).elongation > 180 && m < 300 { m += 1 }
            worstAfter = max(worstAfter, m)
            var b = 0.0
            while SwiftMoon.illumination(at: t.addingTimeInterval(-b * 60)).elongation < 180 && b < 300 { b += 1 }
            worstBefore = max(worstBefore, b)
        }
        // b = 0 is the new moon itself, which reads 0°, so the before-loop
        // always takes one step.
        #expect(worstAfter == 0)
        #expect(worstBefore == 1)
    }

    /// The public API, from a UT `Date` through ΔT, against DE440s. Same
    /// < 0.5 pp tolerance as the TT test above.
    @Test func publicFractionMatchesDE440s() {
        for sample in Fixture.shared.illumination {
            let date = Date(timeIntervalSince1970: sample.unixUT1)
            let result = SwiftMoon.illumination(at: date)
            let error = abs(result.fraction - sample.fraction) * 100
            #expect(error < 0.5, "jdTT \(sample.jdTT): \(error) pp")
        }
    }

    /// The public `phaseAngle` against DE440s: 0 at full, 180 at new, i.e.
    /// |180° − elongation| from the fixture's Skyfield elongation. The 1.5°
    /// tolerance covers the ch. 48 mean elongation that `phaseAngle` uses.
    @Test func phaseAngleMatchesDE440s() {
        for sample in Fixture.shared.illumination {
            let result = SwiftMoon.illumination(at: Date(timeIntervalSince1970: sample.unixUT1))
            #expect(result.phaseAngle >= 0 && result.phaseAngle <= 180)
            let expected = abs(180 - sample.elongation)
            #expect(abs(result.phaseAngle - expected) < 1.5, "jdTT \(sample.jdTT): \(result.phaseAngle)° vs \(expected)°")
        }
    }

    @Test func newAndFullMoon() {
        let lunation = SwiftMoon.lunation(containing: utc(2025, 8, 30))
        let atNew = SwiftMoon.illumination(at: lunation.lunationStartDate)
        #expect(atNew.fraction < 0.01)
        #expect(atNew.elongation < 2 || atNew.elongation > 358)

        // Full moon of 2025 Sep 7 18:09 UTC.
        let atFull = SwiftMoon.illumination(at: utc(2025, 9, 7, 18, 9))
        #expect(atFull.fraction > 0.99)
        #expect(abs(atFull.elongation - 180) < 2)
        #expect(atFull.phaseAngle < 5)
    }

    /// Through one lunation, elongation rises from 0 towards 360 and the
    /// Moon is waxing for the first half only.
    @Test func elongationIncreasesThroughLunation() {
        let lunation = SwiftMoon.lunation(containing: utc(2025, 8, 30))
        var previous = -1.0
        var date = lunation.lunationStartDate.addingTimeInterval(3_600)
        var sawWaning = false
        while date < lunation.lunationEndDate.addingTimeInterval(-3_600) {
            let illumination = SwiftMoon.illumination(at: date)
            #expect(illumination.elongation > previous)
            if !illumination.isWaxing { sawWaning = true }
            #expect(illumination.isWaxing != sawWaning)
            previous = illumination.elongation
            date = date.addingTimeInterval(6 * 3_600)
        }
        #expect(sawWaning)
    }
}

/// Smallest separation between two angles in degrees, 0…180.
private func angularDistance(_ a: Double, _ b: Double) -> Double {
    let d = abs(a - b).truncatingRemainder(dividingBy: 360)
    return min(d, 360 - d)
}
