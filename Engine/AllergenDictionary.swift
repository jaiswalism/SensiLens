import Foundation

/// A curated dictionary mapping primary allergens to their common derivatives
/// and hidden names found on ingredient labels.
enum AllergenDictionary {
    
    /// Returns the primary allergen name if the given ingredient text matches a known derivative.
    /// - Parameter ingredient: The raw, normalized ingredient text from the label.
    /// - Returns: The primary allergen name (e.g., "Milk") if a match is found, otherwise nil.
    static func primaryAllergen(for ingredient: String) -> String? {
        let normalizedIngredient = ingredient.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        for (allergen, derivatives) in mappings {
            if derivatives.contains(where: { normalizedIngredient.contains($0) }) {
                return allergen
            }
        }
        
        return nil
    }
    
    // MARK: - Curated Mappings
    
    /// The core dictionary mapping allergens to target substrings
    /// This is intentionally scoped and curated to catch the most problematic hidden ingredients.
    static let mappings: [String: [String]] = [
        "Milk / Dairy": [
            "milk", "casein", "whey", "lactose", "lactalbumin", "lactoglobulin", 
            "sodium caseinate", "ghee", "butter", "cheese", "cream", "yogurt", "paneer",
            "curds", "custard", "half-and-half", "nougat", "pudding", "rennet", "sour cream",
            "diacetyl", "lactoferrin", "tagatose"
        ],
        "Peanuts": [
            "peanut", "groundnut", "arachis", "mandelonas", "goober", "monkey nut",
            "earthnut", "beer nuts"
        ],
        "Soy": [
            "soy", "soya", "edamame", "miso", "natto", "shoyu", "tamari", 
            "tempeh", "tofu", "tvp", "textured vegetable protein", "glycine max",
            "kinako", "nimame", "okara", "yuba"
        ],
        "Gluten / Wheat": [
            "wheat", "barley", "rye", "malt", "spelt", "kamut", "farro", 
            "durum", "semolina", "bulgur", "triticale", "seitan", "graham", "einkorn",
            "emmer", "couscous", "matzoh", "fu", "vital wheat gluten", "brewer's yeast"
        ],
        "Eggs": [
            "egg", "albumen", "globulin", "livetin", "lysozyme", "mayonnaise", 
            "meringue", "ovalbumin", "ovomucoid", "surimi", "vitellin", "apovitellin",
            "silici albuminate", "binder"
        ],
        "Tree Nuts": [
            "almond", "brazil nut", "cashew", "chestnut", "hazelnut", "filbert", 
            "macadamia", "pecan", "pine nut", "pignoli", "pistachio", "walnut", "marzipan",
            "praline", "gianduja", "nangai nut", "chinquapin", "litchi / lichee", "hickory nut",
            "butternut", "beechnut", "ginkgo nut", "shea nut", "coconut"
        ],
        "Fish": [
            "fish", "anchovy", "bass", "catfish", "cod", "flounder", "grouper", 
            "haddock", "hake", "halibut", "herring", "mahi", "perch", "pike", "pollock", 
            "salmon", "snapper", "sole", "swordfish", "tilapia", "trout", "tuna",
            "surimi", "caviar", "roe", "bouillabaisse", "nam pla", "nuoc mam"
        ],
        "Shellfish": [
            "shellfish", "crab", "crawfish", "crayfish", "lobster", "shrimp", "prawn", 
            "barnacle", "krill", "scampi", "langoustine", "clam", "mussel", "oyster",
            "scallop", "cockle", "abalone", "conch", "octopus", "squid", "calamari", "snail",
            "escargot"
        ],
        "Sesame": [
            "sesame", "tahini", "benne", "benniseed", "gingelly", "gomasio", "halvah", "sesamol",
            "sesamum indicum"
        ],
        "Mustard": [
            "mustard", "brassica", "sinapis", "allyl isothiocyanate"
        ],
        "Celery": [
            "celery", "celeriac", "apium graveolens"
        ],
        "Sulfites": [
            "sulfite", "sulphite", "sulfur dioxide", "sodium bisulfite",
            "potassium metabisulfite", "e220", "e221", "e222", "e223", "e224", "e225", "e226", "e227", "e228"
        ],
        "Nightshades": [
            "tomato", "potato", "eggplant", "aubergine", "bell pepper", "chili", "paprika",
            "cayenne", "pimento", "tomatillo", "goji", "ashwagandha"
        ],
        "Alliums (Onion/Garlic)": [
            "onion", "garlic", "leek", "chive", "scallion", "shallot"
        ],
        "Corn": [
            "corn", "maize", "cornstarch", "corn syrup", "dextrose", "maltodextrin",
            "zein", "polenta", "hominy", "masa", "makkai", "bhutta"
        ],
        "Lupine": [
            "lupine", "lupin", "lupinus", "tarwi", "lupini beans"
        ],
        "Banana / Plantain": [
            "banana", "plantain", "kela", "kachcha kela", "nendran", "cavendish"
        ],
        "Chickpeas / Chana": [
            "chickpea", "garbanzo", "chana", "chole", "besan", "bengal gram", "kabuli chana",
            "gram flour"
        ],
        "Lentils / Dals": [
            "lentil", "dal", "daal", "dhal", "masoor", "moong", "mung", "urad", "toor", 
            "arhar", "matar", "pigeon pea", "black gram", "green gram", "red lentil"
        ],
        "Mango": [
            "mango", "aam", "amchur", "amchoor", "raw mango", "mango powder", "alphonso"
        ],
        "Mustard / Sarson": [
            "mustard", "sarson", "rai", "brassica", "sinapis", "allyl isothiocyanate", 
            "mustard oil", "kasoondhi"
        ],
        "Fenugreek / Methi": [
            "fenugreek", "methi", "kasuri methi"
        ],
        "Coriander / Cilantro": [
            "coriander", "cilantro", "dhania", "chinese parsley"
        ],
        "Cumin / Jeera": [
            "cumin", "jeera", "caraway", "shahi jeera"
        ],
        "Fennel / Saunf": [
            "fennel", "saunf", "anise", "aniseed"
        ],
        "Tamarind / Imli": [
            "tamarind", "imli", "tamarindo"
        ],
        "Asafoetida / Hing": [
            "asafoetida", "hing", "heeng", "ferula", "devil's dung"
        ],
        "Coconut / Nariyal": [
            "coconut", "nariyal", "kopra", "coconut milk", "coconut cream", "coconut water", "desiccated coconut"
        ],
        "Red Meat (Alpha-Gal)": [
            "beef", "pork", "lamb", "mutton", "venison", "veal", "gelatin", "lard", "tallow",
            "suet", "carmine", "rennet"
        ],
        "Poultry": [
            "chicken", "murgh", "turkey", "duck", "goose", "quail", "pheasant"
        ],
        "Citrus": [
            "citrus", "lemon", "lime", "nimbu", "orange", "kinnow", "tangerine", "grapefruit",
            "pomelo", "yuzu", "citron", "bergamot", "citric acid"
        ],
        "Stone Fruits": [
            "peach", "plum", "nectarine", "cherry", "apricot", "khubani", "prune"
        ],
        "Melons": [
            "melon", "watermelon", "tarbooz", "cantaloupe", "kharbuja", "honeydew", "muskmelon"
        ],
        "Kiwi": [
            "kiwi", "kiwifruit", "chinese gooseberry"
        ],
        "Avocado": [
            "avocado", "butter fruit", "makhan phal"
        ],
        "Pineapple": [
            "pineapple", "ananas"
        ],
        "Papaya": [
            "papaya", "papita", "pawpaw"
        ],
        "Jackfruit": [
            "jackfruit", "kathal", "jack"
        ],
        "Saccharin / Artificial Sweeteners": [
            "saccharin", "sucralose", "aspartame", "acesulfame", "neotame", "erythritol", 
            "xylitol", "sorbitol", "maltitol", "sweetener"
        ],
        "MSG / Flavor Enhancers": [
            "msg", "monosodium glutamate", "ajinomoto", "yeast extract", "hydrolyzed vegetable protein",
            "hvp", "hydrolyzed plant protein", "hpp", "autolyzed yeast", "calcium caseinate",
            "sodium caseinate", "textured protein"
        ],
        "Food Colors / Dyes": [
            "tartrazine", "yellow 5", "sunset yellow", "yellow 6", "allura red", "red 40",
            "ponceau", "erythrosine", "carmine", "cochineal", "brilliant blue", "blue 1",
            "indigo carmine", "blue 2", "green 3", "fast green"
        ],
        "Preservatives (BHA/BHT/Nitrates)": [
            "bha", "bht", "butylated hydroxyanisole", "butylated hydroxytoluene", "nitrate",
            "nitrite", "sodium nitrate", "sodium nitrite", "potassium nitrate", "potassium nitrite",
            "benzoate", "sodium benzoate", "sorbate", "potassium sorbate", "propionate",
            "calcium propionate", "tbhq"
        ]
    ]
    
    /// Optional: List of all valid categories the user can select 
    static var availableAllergens: [String] {
        return mappings.keys.sorted()
    }
}
