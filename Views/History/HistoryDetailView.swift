import SwiftUI

struct HistoryDetailView: View {
    let product: ScannedProduct
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                // Status Header
                HStack {
                    if product.hasAlerts {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text("Sensitivities Found")
                            .font(.headline)
                            .foregroundColor(.orange)
                    } else {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("No Sensitivities Found")
                            .font(.headline)
                            .foregroundColor(.green)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
                
                // Matched Allergens
                if product.hasAlerts {
                    Text("Matched Ingredients:")
                        .font(.headline)
                        .foregroundColor(.darkBlue)
                    
                    let groupedMatches = Dictionary(grouping: product.matches, by: { $0.allergenMatched })
                    
                    ForEach(groupedMatches.keys.sorted(), id: \.self) { category in
                        HStack(alignment: .top) {
                            Text(category)
                                .fontWeight(.bold)
                            
                            if let matchesForCategory = groupedMatches[category] {
                                let uniqueTriggers = Array(Set(matchesForCategory.map { $0.originalText })).sorted()
                                Text("(from: \(uniqueTriggers.joined(separator: ", ")))")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                
                Divider()
                
                Text("Raw Ingredient List")
                    .font(.headline)
                    .foregroundColor(.darkBlue)
                
                Text(product.rawIngredientList)
                    .font(.body)
                    .lineSpacing(4)
            }
            .padding()
        }
        .navigationTitle(product.name.isEmpty ? "Details" : product.name)
        .navigationBarTitleDisplayMode(.inline)
        .offWhiteBackground()
    }
}
