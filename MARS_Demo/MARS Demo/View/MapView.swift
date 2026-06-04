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
    @State private var targetFlash: Bool = false
    @State private var instructionFlash: Bool = false
    
    @ViewBuilder private var instructionIcon: (some View)? {
        if let currentInstruction {
            switch currentInstruction.action {
            case .walk:
                Image(systemName: "arrow.up.circle.fill")
            case .rotate(.left):
                Image(systemName: "arrow.left.circle.fill")
            case .rotate(direction: .right):
                Image(systemName: "arrow.right.circle.fill")
            case .arrived:
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            case .stairs(direction: _):
                Image(systemName: "figure.stairs.circle.fill")
            case .elevator:
                Image(systemName: "door.sliding.right.hand.closed")
            case .recalculating:
                Image(systemName: "arrow.clockwise.circle.fill")
            }
        }
    }
    
    public init(marsSession: MARSSession, pointsOfInterest: [Point]) {
        self.marsSession = marsSession
        self.pointsOfInterest = pointsOfInterest
    }
    
    public var body: some View {
        ZStack {
            marsSession.arSCNView
            
            VStack {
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
                if positionObserver.trackingState == .firstLocalization {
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
                }
                
                Spacer()
                
                HStack {
                    if let instructionIcon {
                        VStack (spacing: 12) {
                            instructionIcon
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(debug ? .black : .white)
                                .frame(width: 60, height: 60)
                            
                            Text(currentInstruction?.action.description ?? "")
                                .fontWeight(.bold)
                                .foregroundColor(debug ? .black : .white)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                        .frame(width: 200, height: 120)
                        .padding()
                        .background(
                            ZStack {
                                RoundedRectangle(cornerRadius: 25)
                                    .fill(debug ? AnyShapeStyle(.white) : AnyShapeStyle(.ultraThinMaterial))
                                if debug {
                                    RoundedRectangle(cornerRadius: 25)
                                        .fill(instructionFlash ? .blue : .black.opacity(0))
                                }
                            }
                        )
                        .shadow(radius: 10)
                        .animation(.easeInOut(duration: 1.0), value: instructionFlash)
                        
                        if debug {
                            VStack(spacing: 12) {
                                Image(systemName: "scope")
                                    .font(.system(size: 40, weight: .bold))
                                    .foregroundColor(.black)
                                    .frame(width: 60, height: 60)
                                Text("On Target Updated")
                                    .fontWeight(.bold)
                                    .foregroundColor(.black)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                            }
                            .frame(width: 200, height: 120)
                            .padding()
                            .background(
                                ZStack {
                                    RoundedRectangle(cornerRadius: 25)
                                        .fill(.white)
                                    RoundedRectangle(cornerRadius: 25)
                                        .fill(targetFlash ? .blue : .black.opacity(0))
                                }
                            )
                            .shadow(radius: 10)
                            .animation(.easeInOut(duration: 1.0), value: targetFlash)
                        }
                    }
                }
                
                Spacer()
                
                if positionObserver.trackingState != .waitingForMarker {
                    HStack {
                        VStack {
                            Text("Floor: \(positionObserver.floor.name)")
                                .foregroundColor(.white)
                                .bold()
                                .font(.title2)
                                .lineLimit(1)
                                .frame(width: 350, alignment: .leading)
                            
                            marsSession.scnFloorView
                                .frame(width: 350, height: 350)
                                .cornerRadius(20)
                        }
                        
                        VStack {
                            if debug {
                                Text("Room: \(positionObserver.room.name)")
                                    .foregroundColor(.white)
                                    .bold()
                                    .font(.title2)
                                    .lineLimit(1)
                                    .frame(width: 185, alignment: .leading)
                                
                                marsSession.scnRoomView
                                    .frame(width: 185, height: 200)
                                    .cornerRadius(20)
                            }
                            
                            if positionObserver.trackingState != .firstLocalization {
                                
                                Text("Navigate to:")
                                    .foregroundColor(.white)
                                    .bold()
                                    .font(.title2)
                                    .lineLimit(1)
                                    .frame(width: 185, alignment: .leading)
                                
                                VStack {
                                    List(pointsOfInterest) { point in
                                        Button(action: {
                                            try? marsSession.navigateTo(floor: point.floor, targetPosition: point.position) { instr in
                                                self.currentInstruction = instr
                                                if instr.action == .arrived {
                                                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                                                        if self.currentInstruction?.action == .arrived {
                                                            withAnimation {
                                                                self.currentInstruction = nil
                                                            }
                                                        }
                                                    }
                                                }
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
                                .frame(width: 185, height: 100)
                                .scrollContentBackground(.hidden)
                                .background(Color.white)
                                .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.bottom, 40)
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
                        if instruction.action == .arrived {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                                if self.currentInstruction?.action == .arrived {
                                    withAnimation {
                                        self.currentInstruction = nil
                                    }
                                }
                            }
                        }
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
        .onChange(of: currentInstruction) { prevInstruction, newInstruction in
            if newInstruction?.currentTarget != prevInstruction?.currentTarget {
                withAnimation(.none) {
                    targetFlash = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    targetFlash = false
                }
            }
            if newInstruction?.action != prevInstruction?.action {
                withAnimation(.none) {
                    instructionFlash = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    instructionFlash = false
                }
            }
        }
    }
}
