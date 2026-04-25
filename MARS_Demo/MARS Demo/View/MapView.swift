import SwiftUI
import MARS
import ARKit
import AlertToast

public struct MapView: View {
    @ObservedObject private var positionProvider: PositionProvider
    @StateObject private var positionObserver: MyPositionObserver = MyPositionObserver()
    @StateObject private var mapInputObserver: MyMapInputObserver
    @State private var hasStarted: Bool = false
    @State private var debug: Bool = true
    
    public init(positionProvider: PositionProvider) {
        self.positionProvider = positionProvider
        _mapInputObserver = StateObject(wrappedValue: MyMapInputObserver(positionProvider: positionProvider))
    }
    
    public var body: some View {
        ZStack {
            positionProvider.arSCNView
            
            VStack{
                if positionObserver.trackingState == .waitingForMarker {
                    HStack {
                        Image(systemName: "camera.viewfinder")
                            .bold()
                            .font(.system(size: 20))
                            .foregroundColor(.blue)
                        
                        Text("Scan the Marker")
                            .font(.system(size: 18, weight: .bold, design: .default))
                            .foregroundColor(Color.blue.opacity(0.6))
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(radius: 5)
                    .frame(maxWidth: .infinity)
                }
                if positionObserver.trackingState == .markerFound {
                    HStack {
                        Image(systemName: "figure.walk")
                            .bold()
                            .font(.system(size: 20))
                            .foregroundColor(.red)
                        
                        Text("Re-Localization")
                            .font(.system(size: 18, weight: .bold, design: .default))
                            .foregroundColor(Color.red.opacity(0.6))
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(radius: 5)
                    .frame(maxWidth: .infinity)
                }
                Spacer()
            }
            .padding(.top, 110)
            
            VStack {
                if debug {
                    ScrollView {
                        CardView(
                            floorMap: positionObserver.floor.name,
                            roomMap: positionObserver.room.name,
                            currentPosition: positionObserver.position,
                            trackingState: positionObserver.trackingState,
                            instruction: mapInputObserver.currentInstruction
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .frame(maxHeight: .infinity)
                    
                    Spacer()
                    
                    HStack {
                        VStack {
                            Text("Floor: \(positionObserver.floor.name)")
                                .foregroundColor(.white)
                                .bold()
                                .font(.title2)
                            
                            positionProvider.scnFloorView
                                .frame(width: 185, height: 200)
                                .cornerRadius(20)
                                .padding(.bottom, 20)
                        }
                        
                        VStack {
                            Text("Room: \(positionObserver.room.name)")
                                .foregroundColor(.white)
                                .bold()
                                .font(.title2)
                            
                            positionProvider.scnRoomView
                                .frame(width: 185, height: 200)
                                .cornerRadius(20)
                                .padding(.bottom, 20)
                        }
                    }
                    .padding(.bottom, 40)
                } else {
                    Spacer()
                    if positionObserver.trackingState != .waitingForMarker {
                        VStack {
                            positionProvider.scnFloorView
                                .frame(width: 380, height: 400)
                                .cornerRadius(20)
                                .padding(.bottom, 10)
                        }
                        .padding(.bottom, 40)
                    }
                }
                
                HStack {
                    Text("Debug Mode")
                        .font(.system(size: 18))
                        .bold()
                        .foregroundColor(.white)
                        .padding([.leading, .trailing], 16)
                    Toggle("", isOn: $debug)
                        .toggleStyle(SwitchToggleStyle())
                        .padding([.leading, .trailing], 16)
                }
                .frame(width: 300, height: 60)
                .background(Color.blue.opacity(0.4))
                .cornerRadius(20)
            }
            .padding(60)
        }
        .onAppear {
            if !hasStarted {
                positionProvider.start()
                hasStarted = true
                positionProvider.addPositionObserver(positionObserver)
                positionProvider.addMapInputObserver(mapInputObserver)
            }
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .toast(isPresenting: $positionObserver.hasChangedRoom, duration: 5.0) {
            AlertToast(
                displayMode: .hud,
                type: .systemImage("arrow.up.arrow.down", .blue),
                title: "Room Changed",
                subTitle: "You have been located in \(positionObserver.room.name)"
            )
        }
    }
}
