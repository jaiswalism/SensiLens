import SwiftUI

struct AllergenInfoWrapper: Identifiable {
    let id: String
}

struct ProfileView: View {
    @ObservedObject private var storage = StorageManager.shared
    @State private var profile: SensitivityProfile
    @State private var searchText = ""
    @State private var showingCustomModal = false
    @State private var selectedInfoAllergen: AllergenInfoWrapper?
    
    var isInitialSetup: Bool = false
    var onFinishSetup: (() -> Void)? = nil
    
    var filteredAllergens: [String] {
        let all = AllergenDictionary.availableAllergens
        if searchText.isEmpty {
            return all
        } else {
            return all.filter { category in
                if category.localizedCaseInsensitiveContains(searchText) {
                    return true
                }
                
                if let derivatives = AllergenDictionary.mappings[category] {
                    return derivatives.contains { $0.localizedCaseInsensitiveContains(searchText) }
                }
                
                return false
            }
        }
    }
    
    init(isInitialSetup: Bool = false, onFinishSetup: (() -> Void)? = nil) {
        self.isInitialSetup = isInitialSetup
        self.onFinishSetup = onFinishSetup
        _profile = State(initialValue: StorageManager.shared.profile)
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        showingCustomModal = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Custom Sensitivity")
                        }
                        .foregroundColor(.darkBlue)
                        .fontWeight(.bold)
                    }
                }
                
                if !profile.customSensitivities.isEmpty {
                    Section(header: Text("Custom Sensitivities")) {
                        ForEach(profile.customSensitivities) { custom in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(custom.name)
                                        .foregroundStyle(Color.darkBlue)
                                        .fontWeight(.medium)
                                    Text(custom.keywords.joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.darkBlue)
                            }
                        }
                        .onDelete { indexSet in
                            profile.customSensitivities.remove(atOffsets: indexSet)
                            storage.saveProfile(profile)
                        }
                    }
                }
                
                Section(header: Text(isInitialSetup ? "Select sensitivities to begin" : "Curated Sensitivities")) {
                    ForEach(filteredAllergens, id: \.self) { allergen in
                        let isSelected = profile.sensitivities.contains(allergen)
                        
                        HStack {
                            Text(allergen)
                                .foregroundStyle(Color.darkBlue)
                            Spacer()
                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.darkBlue)
                            } else {
                                Image(systemName: "circle")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if isSelected {
                                profile.sensitivities.removeAll { $0 == allergen }
                            } else {
                                profile.sensitivities.append(allergen)
                            }
                            storage.saveProfile(profile)
                        }
                        .onLongPressGesture {
                            selectedInfoAllergen = AllergenInfoWrapper(id: allergen)
                        }
                    }
                }
            }
            .navigationTitle(isInitialSetup ? "Initial Setup" : "Profile")
            .searchable(text: $searchText, prompt: "Search allergies & diets")
            .sheet(isPresented: $showingCustomModal) {
                CustomSensitivityForm(profile: $profile, storage: storage)
            }
            .sheet(item: $selectedInfoAllergen) { wrapper in
                AllergenInfoModal(allergen: wrapper.id)
            }
            .toolbar {
                if isInitialSetup {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Start Scanning") {
                            onFinishSetup?()
                        }
                        .font(.headline)
                        .disabled(profile.sensitivities.isEmpty && profile.customSensitivities.isEmpty)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .offWhiteBackground()
        }
    }
}

struct CustomSensitivityForm: View {
    @Binding var profile: SensitivityProfile
    let storage: StorageManager
    @Environment(\.dismiss) var dismiss
    
    @State private var name: String = ""
    @State private var keywordsString: String = ""
    
    // Dynamically check if the currently typed name matches a curated category
    var suggestedCuratedCategory: String? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return nil }
        
        if let exactCategory = AllergenDictionary.availableAllergens.first(where: { $0.caseInsensitiveCompare(trimmedName) == .orderedSame }) {
            return exactCategory
        }
        
        for (category, derivatives) in AllergenDictionary.mappings {
            if derivatives.contains(where: { $0.localizedCaseInsensitiveContains(trimmedName) }) {
                return category
            }
        }
        
        return nil
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Sensitivity Details").textCase(nil)) {
                    TextField("Name (e.g. Banana)", text: $name)
                    
                    TextField("Keywords (comma separated)", text: $keywordsString, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                if let suggested = suggestedCuratedCategory {
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(alignment: .top) {
                                Image(systemName: "info.circle")
                                    .foregroundColor(.blue)
                                Text("This is already available in Curated Sensitivities.")
                                    .font(.subheadline)
                                    .foregroundColor(.primary)
                            }
                            
                            HStack {
                                Text("\(suggested) (Curated)")
                                    .font(.headline)
                                    .foregroundColor(.darkBlue)
                                
                                Spacer()
                                
                                Button {
                                    if !profile.sensitivities.contains(suggested) {
                                        profile.sensitivities.append(suggested)
                                        storage.saveProfile(profile)
                                    }
                                    dismiss()
                                } label: {
                                    Text("Add")
                                        .fontWeight(.bold)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 6)
                                        .background(Color.blue)
                                        .foregroundColor(.white)
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                        }
                        .padding(.vertical, 4)
                    }
                } else {
                    Section {
                        Text("Custom sensitivities match only the keywords you provide. We do not automatically guess related ingredients.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("New Sensitivity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || keywordsString.trimmingCharacters(in: .whitespaces).isEmpty || suggestedCuratedCategory != nil)
                }
            }
        }
    }
    
    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let keywords = keywordsString.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            
        guard !keywords.isEmpty else {
            return
        }
        
        let newSensitivity = CustomSensitivity(name: trimmedName, keywords: keywords)
        profile.customSensitivities.append(newSensitivity)
        storage.saveProfile(profile)
        dismiss()
    }
}

struct AllergenInfoModal: View {
    let allergen: String
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                if let derivatives = AllergenDictionary.mappings[allergen] {
                    ForEach(derivatives.sorted(), id: \.self) { derivative in
                        Text(derivative)
                            .foregroundStyle(Color.darkBlue)
                    }
                }
            }
            .navigationTitle(allergen)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Text("These ingredient names are curated and may not be exhaustive.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.regularMaterial)
            }
            .scrollContentBackground(.hidden)
            .offWhiteBackground()
        }
    }
}
