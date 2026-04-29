import SwiftUI
import MARS
import ARKit
import AlertToast

public struct MapView: View {
    @ObservedObject private var marsSession: MARSSession
    @StateObject private var positionObserver: MyPositionObserver = MyPositionObserver()
    @State private var hasStarted: Bool = false
    @State private var debug: Bool = true
    @State private var pointsOfInterest: [Point]
    @State private var currentInstruction: NavigationInstruction?
    
    public init(marsSession: MARSSession, pointsOfInterest: [Point]) {
        self.marsSession = marsSession
        self.pointsOfInterest = pointsOfInterest
    }
    
    public var body: some View {
        ZStack {
            marsSession.arSCNView
            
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
                            instruction: currentInstruction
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
                            
                            marsSession.scnFloorView
                                .frame(width: 185, height: 200)
                                .cornerRadius(20)
                                .padding(.bottom, 20)
                        }
                        
                        VStack {
                            Text("Room: \(positionObserver.room.name)")
                                .foregroundColor(.white)
                                .bold()
                                .font(.title2)
                            
                            marsSession.scnRoomView
                                .frame(width: 185, height: 200)
                                .cornerRadius(20)
                                .padding(.bottom, 20)
                        }
                        
                        VStack {
                            Text("Navigate to:")
                                .foregroundColor(.white)
                                .bold()
                                .font(.title2)
                            
                            VStack {
                                List(pointsOfInterest) { point in
                                    Button(action: {
                                        try? marsSession.navigateTo(targetPosition: point.position, floor: point.floor) { instr in
                                            self.currentInstruction = instr
                                        }
                                    }) {
                                        Text(point.name)
                                            .font(.subheadline)
                                            .foregroundColor(.primary)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .contentShape(Rectangle())
                                    }
                                }
                                .listStyle(.plain)
                            }
                            .frame(width: 185, height: 200)
                            .scrollContentBackground(.hidden)
                            .background(Color.white)
                            .cornerRadius(20)
                            .padding(.bottom, 20)
                        }
                    }
                    .padding(.bottom, 40)
                } else {
                    Spacer()
                    if positionObserver.trackingState != .waitingForMarker {
                        HStack {
                            marsSession.scnFloorView
                                .frame(width: 380, height: 400)
                                .cornerRadius(20)
                                .padding(.bottom, 10)
                            
                            VStack {
                                Text("Navigate to:")
                                    .foregroundColor(.white)
                                    .bold()
                                    .font(.title2)
                                
                                VStack {
                                    List(pointsOfInterest) { point in
                                        Button(action: {
                                            try? marsSession.navigateTo(targetPosition: point.position, floor: point.floor) { instr in
                                                self.currentInstruction = instr
                                            }
                                        }) {
                                            Text(point.name)
                                                .font(.subheadline)
                                                .foregroundColor(.primary)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .contentShape(Rectangle())
                                        }
                                    }
                                    .listStyle(.plain)
                                }
                                .frame(width: 185, height: 200)
                                .scrollContentBackground(.hidden)
                                .background(Color.white)
                                .cornerRadius(20)
                                .padding(.bottom, 20)
                            }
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
                marsSession.start()
                hasStarted = true
                marsSession.addPositionObserver(positionObserver)
                let obs = MyMapInputObserver(marsSession: marsSession) { instruction in
                    DispatchQueue.main.async {
                        self.currentInstruction = instruction
                    }
                }
                marsSession.addMapInputObserver(obs)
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
