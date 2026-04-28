//
//  MyMapInputObserver.swift
//  MARS Demo
//
//  Created by Davide Merassi on 25/02/26.
//

import MARS
import Foundation

final class MyMapInputObserver: ObservableObject, MapInputObserver {
    @Published var currentInstruction: NavigationInstruction?
    private let marsSession: MARSSession
    
    init(marsSession: MARSSession) {
        self.marsSession = marsSession
    }
    
    func onLongPress(position: SIMD2<Float>) {
        try? marsSession.navigateTo(targetPosition: position) { instruction in
            self.currentInstruction = instruction
        }
    }
}
