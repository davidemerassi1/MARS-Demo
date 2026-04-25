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
    private let positionProvider: PositionProvider
    
    init(positionProvider: PositionProvider) {
        self.positionProvider = positionProvider
    }
    
    func onLongPress(position: SIMD2<Float>) {
        try? positionProvider.navigateTo(floor: Floor(), targetPosition: position) { instruction in
            self.currentInstruction = instruction
        }
    }
}
