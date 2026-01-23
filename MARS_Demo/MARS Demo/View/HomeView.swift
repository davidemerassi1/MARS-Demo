import SwiftUI
import MARS
import RoomPlan
import SceneKit
import ARKit

struct HomeView: View {
    
    @State private var locationProvider: PositionProvider? = nil
    @State private var arView = ARSCNView()
    @State private var showInfoAlert = false
    @State private var showFolderPicker = false
    @State private var showErrorAlert = false
    
    // Istanza del multiplexer per gestire più delegate
    private let delegateMultiplexer = ARSCNDelegateMultiplexer()
    
    var body: some View {
        NavigationView {
            VStack {
                if let provider = locationProvider {
                    provider.showMap()
                        .ignoresSafeArea()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    VStack {
                        Image(systemName: "iphone.gen2.badge.location")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .foregroundStyle(Color.blue.opacity(0.6), Color.blue)
                            .frame(width: 100, height: 100)
                        
                        Text("ARL Navigation is an app that demonstrates MARS library's functionality in debug mode. \nPress the button below to Start end being mapped and localized in the EveryWare Lab environment.\nAll the data used in this app in order to be located with MARS are created with ARL Creator.")
                            .font(.body)
                            .padding(.top)
                        
                        Spacer()
                        
                        Button(action: {
                            showInfoAlert = true
                        }) {
                            Text("Select a building")
                                .font(.system(size: 24))
                                .bold()
                                .font(.headline)
                                .foregroundColor(.blue)
                                .frame(width: 280, height: 80)
                                .background(Color.blue.opacity(0.2))
                                .cornerRadius(20)
                        }
                    }
                    .padding()
                    .navigationTitle("ARL Navigation")
                    .alert("Select the building folder from MARS Creator -> ARLCreator", isPresented: $showInfoAlert) {
                        Button("Continue") {
                            showFolderPicker = true
                        }
                    }
                    .alert("Invalid Building Folder", isPresented: $showErrorAlert) {
                        Button("OK") {}
                    } message: {
                        Text("Please select a folder exported by MARS Creator.")
                    }
                    .sheet(isPresented: $showFolderPicker) {
                        FolderPicker { url in
                            onBuildingSelected(url)
                        }
                    }
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    func onBuildingSelected(_ url: URL) {
        guard url.startAccessingSecurityScopedResource() else {
            print("Accesso alla cartella negato")
            return
        }
        defer {
            url.stopAccessingSecurityScopedResource()
        }
        
        Task {
            let data = url
            
            arView.automaticallyUpdatesLighting = true
            
            let markerLogger = MarkerLoggingDelegate()
            
            delegateMultiplexer.addDelegate(markerLogger)
            arView.delegate = delegateMultiplexer
            
            var referenceMarkersByLocation: [String: Set<ARReferenceImage>] = [:]
            if let uiImage = UIImage(named: "Test_AR"),
               let cgImage = uiImage.cgImage {
                let referenceImage = ARReferenceImage(cgImage,
                                                      orientation: .up,
                                                      physicalWidth: 0.2)
                referenceMarkersByLocation["Lab"] = [referenceImage]
            }
            
            await MainActor.run {
                do {
                    locationProvider = try PositionProvider(
                        data: data,
                        arSCNView: arView,
                        referenceMarkersByLocation: referenceMarkersByLocation,
                        worldMapConfigurationHandler: { config in
                            config.planeDetection = [.horizontal]
                            config.worldAlignment = .gravity
                            if let labImages = referenceMarkersByLocation["Lab"] {
                                config.detectionImages = labImages
                            }
                        }
                    )
                } catch {
                    showErrorAlert = true
                }
            }
            
            if let currentMultiplexer = arView.delegate as? ARSCNDelegateMultiplexer {
                currentMultiplexer.addDelegate(markerLogger)
            }
        }
    }
}



struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}
