import SwiftUI

struct HistoryView: View {
    @ObservedObject private var storage = StorageManager.shared
    @AppStorage("hasDeletedHistoryItem") private var hasDeletedItem = false
    
    var body: some View {
        NavigationStack {
            Group {
                if storage.scanHistory.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "clock.badge")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No scans yet.")
                            .font(.headline)
                            .foregroundColor(.darkBlue)
                        Text("Start by scanning a product.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    let sortedHistory = storage.scanHistory.sorted(by: { $0.timestamp > $1.timestamp })
                    List {
                        ForEach(sortedHistory) { product in
                            NavigationLink {
                                HistoryDetailView(product: product)
                            } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(product.name.isEmpty ? "Scanned Product" : product.name)
                                        .font(.headline)
                                        .foregroundStyle(Color.darkBlue)
                                    
                                    Text(product.timestamp, style: .date)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    
                                    if product.hasAlerts {
                                        let uniqueAlerts = Array(Set(product.matches.map { $0.allergenMatched })).sorted()
                                        let alerts = uniqueAlerts.joined(separator: ", ")
                                        Text("Matches: \(alerts)")
                                            .font(.caption)
                                            .fontWeight(.bold)
                                            .foregroundColor(.orange)
                                    } else {
                                        Text("No selected matches found")
                                            .font(.caption)
                                            .foregroundColor(.green)
                                    }
                                    
                                    if !hasDeletedItem && product.id == sortedHistory.first?.id {
                                        Text("Swipe left to remove.")
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                            .italic()
                                            .padding(.top, 4)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete { indexSet in
                            hasDeletedItem = true
                            let productsToDelete = indexSet.map { sortedHistory[$0] }
                            for product in productsToDelete {
                                storage.deleteScan(withId: product.id)
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
            .scrollContentBackground(.hidden)
            .offWhiteBackground()
        }
    }
}
