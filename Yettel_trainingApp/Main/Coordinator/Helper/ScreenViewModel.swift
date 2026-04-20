//
//  ScreenViewModel.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import Foundation
import Combine

class ScreenViewModel<Event> {

    private let continuation: AsyncStream<Event>.Continuation
    let events: AsyncStream<Event>

    init() {
        var cont: AsyncStream<Event>.Continuation!
        self.events = AsyncStream { continuation in
            cont = continuation
        }
        self.continuation = cont
    }

    func send(_ event: Event) {
        continuation.yield(event)
    }
}

