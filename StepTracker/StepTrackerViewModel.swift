//
//  StepTrackerViewModel.swift
//  StepTracker
//
//  Created by Weeraphot Bumbaugh on 10/1/25.
//
import Foundation
import CoreMotion
import Combine

@MainActor
final class StepTrackerViewModel: ObservableObject {
    @Published var steps: Int = 0
    @Published var distanceMeters: Double?
    @Published var floorsAscended: Int?
    @Published var statusText: String = "Not started"
    @Published var errorMessage: String?
    @Published var isRunning: Bool = false
    @Published var usingMock: Bool = false
    
    private var continueSteps: Int = 0
    private var continueDistanceMeters: Double = 0
    private var continueFloors: Int = 0
    private var baseDate: Date?

    private var sessionStepsBaseline: Int?
    private var sessionDistanceBaseline: Double?
    private var sessionFloorsBaseline: Int?

    private var service: StepTrackerLike = RealStepTrackerService()
    
    var supportsFloors: Bool { CMPedometer.isFloorCountingAvailable() }

    var floorsText: String {
        supportsFloors ? "\(floorsAscended ?? 0) floors" : "floors n/a"
    }
    
    init(service: StepTrackerLike? = nil) {
        if let service { self.service = service }
    }
    
    func setMockMode(_ enabled: Bool) {
        stop()
        usingMock = enabled
        service = enabled ? MockStepTrackerService() : RealStepTrackerService()
        statusText = enabled ? "Mock ready" : "Not started"
    }
        
    func start() {
        guard service.isStepCountingAvailable() else {
            statusText = "Step counting not available on this device."
            return
        }
        
        switch service.authorizationStatus() {
        case .denied:   statusText = "Permission denied in Settings > Privacy > Motion & Fitness"; return
        case .restricted:   statusText = "Permission restricted"; return
        default: break
        }
        
        continueSteps = steps
        continueDistanceMeters = distanceMeters ?? continueDistanceMeters
        continueFloors = floorsAscended ?? continueFloors

        errorMessage = nil
        statusText = usingMock ? "Tracking (Mock)..." : "Tracking..."
        isRunning = true
        
        sessionStepsBaseline = nil
        sessionDistanceBaseline = nil
        sessionFloorsBaseline = nil
        
        let startedAt = Date()
        baseDate = startedAt
        
        service.start(from: Date()) { [weak self] data, error in
            guard let self else { return }
            guard self.isRunning, self.baseDate == startedAt else { return }
            
            if let error = error {
                Task { @MainActor in
                    self.errorMessage = error.localizedDescription
                    self.statusText = "Error"
                    self.isRunning = false
                }
                return
            }
            guard let d = data else { return }
            
            Task { @MainActor in
                if self.sessionStepsBaseline == nil { self.sessionStepsBaseline = d.numberOfSteps.intValue }
                if self.sessionDistanceBaseline == nil { self.sessionDistanceBaseline = d.distance?.doubleValue ?? 0 }
                if self.sessionFloorsBaseline == nil { self.sessionFloorsBaseline = d.floorsAscended?.intValue ?? 0 }

                // session deltas (guard against weird negatives)
                let stepDelta = max(0, d.numberOfSteps.intValue - (self.sessionStepsBaseline ?? 0))
                let distDelta = max(0, (d.distance?.doubleValue ?? 0) - (self.sessionDistanceBaseline ?? 0))
                let floorDelta = max(0, (d.floorsAscended?.intValue ?? 0) - (self.sessionFloorsBaseline ?? 0))

                // ADD the carry so Stop→Start resumes, Reset→Start starts fresh (carry was zeroed in reset)
                self.steps = self.continueSteps + stepDelta
                self.distanceMeters = (self.continueDistanceMeters == 0 && distDelta == 0)
                    ? nil
                    : (self.continueDistanceMeters + distDelta)
                self.floorsAscended = self.continueFloors + floorDelta            }
        }
    }
    func stop() {
        service.stop()
        
        continueSteps = steps
        continueDistanceMeters = distanceMeters ?? continueDistanceMeters
        continueFloors = floorsAscended ?? continueFloors
        
        isRunning = false
        statusText = "Stopped"
    }
    
    func resetSession() {
        service.stop()
        isRunning = false
        errorMessage = nil
        statusText = "Not started"
        baseDate = nil

        steps = 0
        distanceMeters = nil
        floorsAscended = nil

        continueSteps = 0
        continueDistanceMeters = 0
        continueFloors = 0

        sessionStepsBaseline = nil
        sessionDistanceBaseline = nil
        sessionFloorsBaseline = nil
    }

    var distanceKMText: String {
        guard let m = distanceMeters else { return "-" }
        return String(format: "%.2f km", m / 1000.0)
    }
    
    func stopOrResume() {
        if isRunning {
            stop()
        } else {
            start()
        }
    }

    var stopResumeTitle: String { isRunning ? "Stop" : "Resume" }

}
