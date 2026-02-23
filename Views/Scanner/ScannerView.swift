import SwiftUI
import PhotosUI

struct ScannerView: View {
    @StateObject private var viewModel = ScannerViewModel()
    @State private var showingSaveAlert = false
    @State private var productNameToSave = ""
    @State private var selectedItem: PhotosPickerItem? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background Camera
                CameraPreview(session: viewModel.captureSession)
                    .ignoresSafeArea()
                
                // Central Scan Area Overlay
                VStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.8), lineWidth: 2)
                        .frame(height: 180)
                        .padding(.horizontal, 30)
                        .shadow(color: .black.opacity(0.3), radius: 4)
                    Spacer()
                }
                
                // Bottom Results Sheet
                VStack {
                    Spacer()
                    
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text(viewModel.isScanning ? "Scanning Ingredients..." : "Scan Paused")
                                .font(.headline)
                                .foregroundColor(.darkBlue)
                            
                            Spacer()
                            
                            PhotosPicker(selection: $selectedItem, matching: .images) {
                                Image(systemName: "photo.on.rectangle")
                                    .font(.title)
                                    .foregroundColor(.darkBlue)
                            }
                            .padding(.trailing, 8)
                            
                            Button(action: {
                                if viewModel.isScanning {
                                    viewModel.isScanning = false
                                } else {
                                    selectedItem = nil
                                    viewModel.resumeScanning()
                                }
                            }) {
                                Image(systemName: viewModel.isScanning ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.darkBlue)
                            }
                        }
                        
                        Divider()
                        
                        // Matches / Status
                        if viewModel.currentMatches.isEmpty {
                            Text(viewModel.latestText.isEmpty ? "Point the camera closely at an ingredient list." : "No matches detected in view.")
                                .foregroundColor(viewModel.latestText.isEmpty ? .secondary : .green)
                                .font(.subheadline)
                        } else {
                            Text("Ingredient Matches Found:")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.orange)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack {
                                    // Use Set to deduplicate categories (e.g. "Corn, Corn, Corn" -> "Corn")
                                    let uniqueCategories = Array(Set(viewModel.currentMatches.map { $0.allergenMatched })).sorted()
                                    ForEach(uniqueCategories, id: \.self) { category in
                                        Text(category)
                                            .font(.caption)
                                            .fontWeight(.bold)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(Color.orange.opacity(0.15))
                                            .foregroundColor(.orange)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                        
                        // Show raw text snippet for debugging/feedback
                        if !viewModel.latestText.isEmpty {
                            Text(viewModel.latestText)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                                .truncationMode(.tail)
                        }
                        
                        if !viewModel.latestText.isEmpty {
                            Button {
                                viewModel.isScanning = false
                                showingSaveAlert = true
                            } label: {
                                Text("Save Scan to History")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.darkBlue)
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                            }
                            .padding(.top, 8)
                        }
                    }
                    .padding(24)
                    .padding(.bottom, 90)
                    .background(Color.offWhite)
                    .clipShape(RoundedCorner(radius: 24, corners: [.topLeft, .topRight]))
                    .shadow(color: .black.opacity(0.1), radius: 10, y: -5)
                }
                .ignoresSafeArea(edges: .bottom)
            }
            .navigationBarHidden(true)
            .alert("Save Product to Memory", isPresented: $showingSaveAlert) {
                TextField("Product Name (Optional)", text: $productNameToSave)
                Button("Save", action: {
                    viewModel.saveScanAsProduct(name: productNameToSave)
                    productNameToSave = ""
                    viewModel.resumeScanning()
                })
                Button("Cancel", role: .cancel) {
                    viewModel.resumeScanning()
                }
            } message: {
                Text("This allows you to check it later without scanning again.")
            }
            .onDisappear {
                viewModel.stopSession()
            }
            .onChange(of: selectedItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        viewModel.processPickedImage(imageData: data)
                    }
                }
            }
        }
    }
}

// MARK: - Shape Helpers
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}
