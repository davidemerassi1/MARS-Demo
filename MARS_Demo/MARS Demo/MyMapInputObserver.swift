//
//  MyMapInputObserver.swift
//  MARS Demo
//
//  Created by Davide Merassi on 25/02/26.
//

import MARS
import Foundation

final class MyMapInputObserver: ObservableObject, MapInputObserver {
    private let marsSession: MARSSession
    private let onInstructionReceived: ((NavigationInstruction) -> Void)
    
    init(marsSession: MARSSession, onInstructionReceived: @escaping ((NavigationInstruction) -> Void)) {
        self.marsSession = marsSession
        self.onInstructionReceived = onInstructionReceived
    }
    
    func onLongPress(position: SIMD2<Float>) {
        Task { @MainActor in
            try? marsSession.navigateTo(targetPosition: position) { instruction in
                self.onInstructionReceived(instruction)
            }
        }
    }
}
