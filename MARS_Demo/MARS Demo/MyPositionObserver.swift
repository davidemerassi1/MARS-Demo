import Foundation
import MARS
import simd

@MainActor
final class MyPositionObserver: ObservableObject, PositionObserver {
    @Published var position: simd_float4x4 = simd_float4x4(0)
    @Published var room: Room = Room()
    @Published var floor: Floor = Floor()
    @Published var trackingState: MARSTrackingState = .waitingForMarker
    @Published var hasChangedRoom: Bool = false     //show toast

    func onRoomChanged(_ newRoom: Room) {
        self.room = newRoom
        self.hasChangedRoom = true
    }

    func onFloorChanged(_ newFloor: Floor) {
        self.floor = newFloor
    }

    func onPositionUpdate(_ newPosition: simd_float4x4, _ trackingState: MARSTrackingState) {
        self.position = newPosition
    }
    
    
    func onTrackingStateChange(_ newTrackingState: MARS.MARSTrackingState) {
        self.trackingState = newTrackingState
    }
}
