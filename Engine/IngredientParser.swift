import Foundation

/// A utility to parse raw OCR text and find ingredient matches based on the user's sensitivity profile.
struct IngredientParser {
    
    /// Parses the raw ingredient text and returns a list of matched allergens based on the user's profile.
    /// - Parameters:
    ///   - rawText: Raw string from the OCR engine.
    ///   - profile: The user's specific sensitivities.
    /// - Returns: A list of matches found.
    static func parse(rawText: String, against profile: SensitivityProfile) -> [IngredientMatch] {
        guard !rawText.isEmpty, !profile.sensitivities.isEmpty else {
            return []
        }
        
        // Normalize text: lowercase and remove excessive whitespace for easier tokenization.
        // We replace newlines and punctuation with spaces to split effectively.
        let normalizedText = rawText.lowercased()
        let charSet = CharacterSet.punctuationCharacters.union(.newlines)
        let cleanedText = normalizedText.components(separatedBy: charSet).joined(separator: " ")
        
        // Tokenize into phrases (e.g., splitting by common delimiters like comma, "and", "contains")
        // But since OCR might miss commas, we can just split by spaces and check n-grams, 
        // OR simply check if the normalized text CONTAINS the derivative strings.
        
        var matches: Set<IngredientMatch> = []
        let lowercasedProfile = profile.sensitivities.map { $0.lowercased() }
        
        // 1. Process Curated Sensitivities
        for sensitivity in lowercasedProfile {
            // Check mapping for the user's specified sensitivity (e.g., "milk")
            // We match against the original capitalized keys first.
            guard let key = AllergenDictionary.mappings.keys.first(where: { $0.lowercased() == sensitivity }),
                  let derivatives = AllergenDictionary.mappings[key] else {
                continue
            }
            
            for derivative in derivatives {
                // To avoid partial word matches (e.g. tracking "oy" in "boy" for soy), 
                // we should match word boundaries, using regex.
                // Simple approach: regex \b(derivative)\b
                
                let pattern = "\\b\(NSRegularExpression.escapedPattern(for: derivative))\\b"
                if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                    let range = NSRange(location: 0, length: cleanedText.utf16.count)
                    if regex.firstMatch(in: cleanedText, options: [], range: range) != nil {
                        // We found a match! Create the alert
                        let match = IngredientMatch(
                            originalText: derivative,
                            allergenMatched: key,
                            confidence: 1.0
                        )
                        matches.insert(match)
                        // Don't break, because we might want to flag multiple derivatives of the same allergen
                    }
                }
            }
        }
        
        // 2. Process Custom User Sensitivities (Exact Keyword Matching)
        for customSens in profile.customSensitivities {
            for keyword in customSens.keywords {
                let trimmedKeyword = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmedKeyword.isEmpty else { continue }
                
                let pattern = "\\b\(NSRegularExpression.escapedPattern(for: trimmedKeyword))\\b"
                if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                    let range = NSRange(location: 0, length: cleanedText.utf16.count)
                    if regex.firstMatch(in: cleanedText, options: [], range: range) != nil {
                        let match = IngredientMatch(
                            originalText: trimmedKeyword,
                            allergenMatched: customSens.name,
                            confidence: 1.0
                        )
                        matches.insert(match)
                    }
                }
            }
        }
        
        // Sorting or converting set to array
        return Array(matches).sorted { $0.allergenMatched < $1.allergenMatched }
    }
}
