import Foundation
import MARS
import simd

@MainActor
final class OnChangePositionAlert: ObservableObject, PositionObserver {
    @Published var alertString: String = ""
    @Published var showAlert: Bool = false

    func onRoomChanged(_ newRoom: Room) {
        print("chamged")
        alertString = "Entered \(newRoom.name)"
        showAlert = true
    }

    func onFloorChanged(_ newFloor: Floor) {
        alertString = "Changed floor: \(newFloor.name)"
        showAlert = true
    }

    func onPositionUpdate(_ newPosition: simd_float4x4, _ trackingState: String) {
        //
    }
}
