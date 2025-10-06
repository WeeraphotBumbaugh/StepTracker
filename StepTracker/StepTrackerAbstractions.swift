//
//  StepTrackerAbstractions.swift
//  StepTracker
//
//  Created by Weeraphot Bumbaugh on 10/1/25.
//
import Foundation
import CoreMotion

protocol StepTrackerLike: AnyObject {
    func isStepCountingAvailable() -> Bool
    func authorizationStatus() -> CMAuthorizationStatus
    func start(from: Date, onUpdate: @escaping (CMPedometerData?, Error?) -> Void)
    func stop()
    func query(from: Date, to: Date, completion: @escaping (CMPedometerData?, Error?) -> Void)
}

final class RealStepTrackerService: StepTrackerLike {
    private let steptracker = CMPedometer()
    
    func isStepCountingAvailable() -> Bool { CMPedometer.isStepCountingAvailable() }
    
    func authorizationStatus() -> CMAuthorizationStatus { CMPedometer.authorizationStatus() }
    
    func start(from: Date, onUpdate: @escaping (CMPedometerData?, Error?) -> Void) {
        steptracker.startUpdates(from: from, withHandler: onUpdate)
    }
    
    func stop() { steptracker.stopUpdates() }
    
    func query(from: Date, to: Date, completion: @escaping (CMPedometerData?, Error?) -> Void) {
        steptracker.queryPedometerData(from: from, to: to, withHandler: completion)
    }
}

final class MockStepTrackerService: StepTrackerLike {
    private var timer: Timer?
    private var steps: Int = 0

    private var stepsAtStart: Int = 0
    private var startDate: Date = Date()

    func isStepCountingAvailable() -> Bool { true }
    func authorizationStatus() -> CMAuthorizationStatus { .authorized }

    func start(from: Date, onUpdate: @escaping (CMPedometerData?, Error?) -> Void) {
        startDate = from
        stepsAtStart = steps

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }

            self.steps += Int.random(in: 3...12)

            let sessionSteps = max(0, self.steps - self.stepsAtStart)
            let sessionFloors = sessionSteps / 20

            let mock = CMPedometerDataMock(
                steps: sessionSteps,
                distanceMeters: Double(sessionSteps) * 0.7,
                floors: sessionFloors,
                start: self.startDate,
                end: Date()
            )
            onUpdate(mock, nil)
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    func stop() { timer?.invalidate(); timer = nil }

    func query(from: Date, to: Date, completion: @escaping (CMPedometerData?, Error?) -> Void) {
        let sessionSteps = max(0, steps - stepsAtStart)
        let sessionFloors = sessionSteps / 20
        completion(
            CMPedometerDataMock(
                steps: sessionSteps,
                distanceMeters: Double(sessionSteps) * 0.7,
                floors: sessionFloors,
                start: from, end: to
            ),
            nil
        )
    }
}

final class CMPedometerDataMock: CMPedometerData {
    private let _numberOfSteps: NSNumber
    private let _distance: NSNumber?
    private let _floorsAscended: NSNumber?
    private let _startDate: Date
    private let _endDate: Date
    
    init(steps: Int, distanceMeters: Double?, floors: Int?, start: Date, end: Date) {
        _numberOfSteps = NSNumber(value: steps)
        _distance = distanceMeters != nil ? NSNumber(value: distanceMeters!) : nil
        _floorsAscended = floors != nil ? NSNumber(value: floors!) : nil
        _startDate = start
        _endDate = end
        super.init()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override var numberOfSteps: NSNumber { _numberOfSteps }
    override var distance: NSNumber? { _distance }
    override var floorsAscended: NSNumber? { _floorsAscended }
    override var startDate: Date { _startDate }
    override var endDate: Date { _endDate }
}
