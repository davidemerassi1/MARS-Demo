//
//  CardView.swift
//  MARS
//
//  Created by Danil Lugli on 30/10/24.
//

import SwiftUI
import ARKit
import MARS
import simd

public struct CardView: View {
    var floorMap: String = ""
    var roomMap: String = ""
    var currentPosition: simd_float4x4 = simd_float4x4(0)
    var trackingState: MARSTrackingState = .waitingForMarker
    var positionOffTracking: simd_float4x4 = simd_float4x4(0)
    var instruction: NavigationInstruction?
    
    public var body: some View {
        HStack() {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading) {
                    HStack(spacing: 0) {
                        Text("Floor: ")
                        Text("\(floorMap)").italic()
                    }
                    
                    Divider()
                    
                    HStack(spacing: 0) {
                        Text("Room: ")
                        Text("\(roomMap)").italic()
                    }
                    
                    Divider()
                    
                    HStack(spacing: 0) {
                        Text("Tracking State: ")
                        Text(trackingState.description)
                            .italic()
                            .foregroundColor(
                                trackingState == .stableLocalization ? .green :
                                    trackingState == .waitingForMarker ? .red : .yellow)
                    }
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Current Position:")
                        Text(currentPosition.formattedString())
                            .font(.system(.body, design: .monospaced))
                            .italic()
                    }
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Current Instruction:")
                        Text(instruction?.action.description ?? "")
                            .font(.system(.body, design: .monospaced))
                            .italic()
                    }
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Current path score:")
                        Text((instruction?.debugTotalScore ?? 0.0).description)
                            .font(.system(.body, design: .monospaced))
                            .italic()
                    }
                }
            }
            .foregroundColor(.white)
            .bold()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding()
        .background(Color.blue.opacity(0.4))
        .cornerRadius(20)
    }
}

struct CardView_Previews: PreviewProvider {
    static var previews: some View {
        CardView()
    }
}
