import SwiftUI
import MARS
import RoomPlan
import SceneKit
import ARKit
import CustomAlert

struct HomeView: View {
    @State private var marsSession: MARSSession? = nil
    @State private var arView = ARSCNView()
    @State private var showInfoAlert = false
    @State private var showFolderPicker = false
    @State private var showErrorAlert = false
    @State private var showLoadingAlert = false
    @State private var showPrecalculatedPathsNotFoundAlert = false
    @State private var loadingProgress: Double = 0.0
    @State private var calculationTask: Task<Void, Never>? = nil
    @State private var building: Building?
    private let markerLogger = MarkerLoggingDelegate()
    
    var body: some View {
        NavigationView {
            if let marsSession {
                MapView(marsSession: marsSession, pointsOfInterest: building?.pointsOfInterest ?? [])
                    .ignoresSafeArea()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ZStack {
                    VStack {
                        Image(systemName: "iphone.gen2.badge.location")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .foregroundStyle(Color.blue.opacity(0.6), Color.blue)
                            .frame(width: 100, height: 100)
                        
                        Text("MARS Demo is an app that demonstrates MARS library's functionality in debug mode. \nPress the button below to start.\nAll the data used in this app in order to be located with MARS are created with MARS Creator.")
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
                }
                .padding()
                .navigationTitle("MARS Demo")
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
                .alert("Precalculated paths not found for this building", isPresented: $showPrecalculatedPathsNotFoundAlert) {
                    Button("Yes") {
                        withAnimation { showLoadingAlert = true }
                        calculationTask = Task {
                            let stream = building!.initializeNavigationFunctions()
                            for await status in stream {
                                if Task.isCancelled { break }
                                
                                if case .progressing(let p) = status {
                                    await MainActor.run {
                                        withAnimation(.linear) { loadingProgress = p }
                                    }
                                }
                            }
                            await MainActor.run {
                                withAnimation { showLoadingAlert = false }
                                withAnimation { initializeMars() }
                            }
                        }
                    }
                    Button("No", role: .cancel) {
                        withAnimation { initializeMars() }
                    }
                } message: {
                    Text("Would you like to calculate them now?\nWithout precalculated paths, navigation features will not be available.")
                }
                .customAlert(isPresented: $showLoadingAlert) {
                    VStack {
                        Text("Calculating paths... (\(Int(loadingProgress * 100))%)")

                        ProgressView(value: loadingProgress, total: 1.0)
                            .progressViewStyle(.linear)
                            .tint(.blue)
                            .padding(10)
                    }
                } actions: {
                    Button(role: .cancel) {
                        calculationTask?.cancel()
                    } label: {
                        Text("Cancel")
                    }
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    func onBuildingSelected(_ url: URL) {
        arView.automaticallyUpdatesLighting = true
        
        do {
            let building = try Building.fromUrl(url)
            self.building = building
            
            if !building.isNavigationAvailable() {
                withAnimation { showPrecalculatedPathsNotFoundAlert = true }
            } else {
                initializeMars()
            }
        } catch {
            showErrorAlert = true
        }
    }
    
    func initializeMars() {
        var referenceMarkersByLocation: [String: Set<ARReferenceImage>] = [:]
        if let uiImage = UIImage(named: "Test_AR"),
           let cgImage = uiImage.cgImage {
            let referenceImage = ARReferenceImage(cgImage, orientation: .up, physicalWidth: 0.2)
            referenceMarkersByLocation["Lab"] = [referenceImage]
        }
        let marsSession = MARSSession(
            building: building!,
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
        marsSession.addDelegate(markerLogger)
        self.marsSession = marsSession
    }
}
