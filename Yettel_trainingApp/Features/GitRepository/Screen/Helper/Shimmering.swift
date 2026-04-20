//
//  Shimmering.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import SwiftUI

public struct Shimmer: ViewModifier {
    @State var animate: Bool = false
    private let isShimmering: Bool

    public init(_ isShimmering: Bool) {
        self.isShimmering = isShimmering
    }
    var gradient = LinearGradient(
        gradient: Gradient(colors: [
            .clear, .clear, .white.opacity(0.3),
            .white, .white.opacity(0.3),
            .clear, .clear]),
        startPoint: .leading,
        endPoint: .trailing)

    public func body(content: Content) -> some View {
        if isShimmering {
            ZStack {
                content

                gradient
                    .rotationEffect(.degrees(20))
                    .offset(x: -350)
                    .offset(x: animate ? 700 : -350)
                    .mask {
                        content
                            .redacted(reason: .placeholder)
                    }
            }
            .onAppear {
                withAnimation(.linear(duration: 2.5).repeatForever(autoreverses: false)) {
                    animate = true
                }
            }
        } else {
            ZStack {
                content
            }
        }
    }
}

public extension View {
    @inlinable func shimmering(_ isShimmering: Bool) -> some View {
        modifier(Shimmer(isShimmering))
    }
}

// MARK: - Previews

#Preview {
    VStack(spacing: 32) {
        Text("ShimmeringModifier")
            .shimmering(true)
//        Text("ShimmeringModifier")
//            .shimmering(false)
    }
    .padding(32)
}

