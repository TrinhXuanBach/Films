//
//  HorizonProgressView.swift
//  Films
//
//  Created by Admin on 5/12/26.
//

import SwiftUI

struct ProgressUIModel {
    let backgroundColor: Color
    let tintColor: Color
}

struct ProgressAnimatableModel: Equatable {
    static func == (lhs: Self, rhs: Self) -> Bool {
        return lhs.animatable == rhs.animatable &&
        lhs.toProgress == rhs.toProgress
    }
    
    var animatable: AnimatableModel
    var toProgress: Double
    
    mutating func update(toProgress: Double) {
        self.toProgress = toProgress
    }
}

struct HorizonProgressView: View {
    @State private var progress: Double = .zero
    @State private var animationTask: Task<Void, Never>?
    
    private let progressUIModel: ProgressUIModel
    private var progressAnimatableModel: ProgressAnimatableModel
    private var completion: (() -> Void)?
    
    init(progressUIModel: ProgressUIModel,
         progressAnimatableModel: ProgressAnimatableModel,
         completion: (() -> Void)?) {
        self.progress = progressAnimatableModel.toProgress
        self.progressUIModel = progressUIModel
        self.progressAnimatableModel = progressAnimatableModel
        self.completion = completion
    }
    
    var body: some View {
        Capsule(style: .circular)
            .fill(progressUIModel.backgroundColor)
            .overlay {
                GeometryReader { proxy in
                    let frame = proxy.frame(in: .local)
                    Capsule(style: .circular)
                        .fill(progressUIModel.tintColor)
                        .frame(width: frame.width * progress,
                               height: frame.height)
                }
               
            }
            .onChange(of: progressAnimatableModel) { progressAnimatable in
                animationTask?.cancel()
                animationTask = nil

                guard progressAnimatable.animatable.isAnimating else {
                    progress = min(max(progressAnimatable.toProgress, 0), 1)
                    return
                }

                animationTask = Task {
                    do {
                        try await go(to: progressAnimatable.toProgress,
                                     animatable: progressAnimatable.animatable)
                    } catch {
                        return
                    }
                    guard !Task.isCancelled else { return }
                    completion?()
                }
            }
            .onDisappear {
                animationTask?.cancel()
                animationTask = nil
            }
    }

    private func go(to progress: Double, animatable: AnimatableModel) async throws {
        assert(progress <= 1.0, "Progress can't greater than 1.0")

        try await Task.sleep(nanoseconds: animatable.delay.toNanoseconds.toUInt64)

        withAnimation(.linear(duration: animatable.duration)) {
            self.progress = min(max(progress, 0), 1)
        }

        try await Task.sleep(nanoseconds: animatable.duration.toNanoseconds.toUInt64)
    }
}

struct HorizonProgressViewView_Previews: PreviewProvider {
    struct HorizonProgressViewContainer: View {
        @State private var progressAnimatableModel: ProgressAnimatableModel = .init(animatable:
                .init(isAnimating: false, delay: .zero, duration: 1.0), toProgress: .zero)
        
        var body: some View {
            HorizonProgressView.init(
                progressUIModel: .init(
                    backgroundColor: .border,
                    tintColor: .palleteAccent),
                progressAnimatableModel: progressAnimatableModel,
                completion: nil
            )
            .frame(height: 10)
            .padding()
            .onAppear {
                var _progressAnimatableModel = progressAnimatableModel
                _progressAnimatableModel.animatable.updateIsAnimating(true)
                _progressAnimatableModel.update(toProgress: 1.0)
                progressAnimatableModel = _progressAnimatableModel
            }
        }
    }

    static var previews: some View {
        HorizonProgressViewContainer()
    }
}
