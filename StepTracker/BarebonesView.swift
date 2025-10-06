//
//  BarebonesView.swift
//  StepTracker
//
//  Created by Weeraphot Bumbaugh on 10/1/25.
//
import SwiftUI

struct BarebonesView: View {
    @StateObject private var vm = StepTrackerViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Header: title left, mock toggle right
            HStack {
                Text("Step Tracker")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
                Toggle("Mock", isOn: Binding(
                    get: { vm.usingMock },
                    set: { vm.setMockMode($0) }
                ))
                .toggleStyle(.switch)
                .labelsHidden()
            }
            .padding(.horizontal)
            .padding(.top)

            Spacer(minLength: 0)

            // Centered main content
            VStack(spacing: 20) {
                Text("Steps")
                    .font(.headline)

                Text("\(vm.steps)")
                    .font(.system(size: 96, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.3)
                    .lineLimit(1)

                HStack {
                    Label(vm.distanceKMText, systemImage: "figure.walk.motion")
                    Divider().frame(height: 20)
                    Label("\(vm.floorsAscended ?? 0) floors", systemImage: "building.2")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)

                HStack {
                    Button("Start") { vm.start() }.buttonStyle(.borderedProminent)

                    Button(vm.stopResumeTitle) { vm.stopOrResume() }
                        .buttonStyle(.bordered)

                    Button("Reset") { vm.resetSession() }
                        .buttonStyle(.bordered)
                        .padding(.leading, 30)
                }

                VStack(spacing: 4) {
                    Text(vm.statusText)
                        .font(.footnote)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(.secondary)

                    if let err = vm.errorMessage {
                        Text(err)
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .foregroundStyle(.red)
                    }
                }
            }
            .padding(.horizontal)

            Spacer(minLength: 0)
        }
        .padding(.bottom)
    }
}
