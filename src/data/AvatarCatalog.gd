class_name AvatarCatalog
extends RefCounted

## Generated from assets/ui/profile/avatars/manifest.json.
## Do not hand-edit the entries; run tools/generate_avatar_data.py.

const STYLE_LABELS := {"crop": "Kurzer Schnitt", "sidepart": "Seitenscheitel", "bob": "Bob", "long": "Lang", "wavy": "Wellig", "ponytail": "Pferdeschwanz", "lowpony": "Tiefer Pferdeschwanz", "braids": "Zöpfe", "bun": "Dutt", "spacebuns": "Space Buns", "afro": "Afro", "pixie": "Pixie"}

const ACCESSORY_LABELS := {"none": "Ohne", "glasses_round": "Runde Brille", "glasses_square": "Eckige Brille", "beanie": "Beanie", "beret": "Béret", "bow": "Schleife", "headphones": "Kopfhörer", "cap": "Cap", "flower": "Blumen-Clip", "stars": "Stern-Clips"}

const SKIN_LABELS := {"porcelain": "Porzellan", "fair": "Hell", "light": "Licht", "tan": "Tan", "olive": "Oliv", "brown": "Braun", "deep": "Dunkel", "rich": "Tief"}

const HAIR_LABELS := {"black": "Schwarz", "darkbrown": "Dunkelbraun", "brown": "Braun", "auburn": "Kastanie", "blonde": "Blond", "platinum": "Platin", "ginger": "Ingwer", "teal": "Petrol", "lavender": "Lavendel", "pink": "Pink"}

const OUTFIT_LABELS := {"coral": "T-Shirt · Koralle", "teal": "Hoodie · Petrol", "mustard": "Pullover · Senf", "denim": "Latzhose · Denim", "leaf": "Poloshirt · Grün", "grape": "Cardigan · Traube", "rose": "Jacke · Rosé", "navy": "Tunika · Marine"}

const BACKGROUND_LABELS := {"cream": "Creme", "mint": "Minze", "sky": "Himmel", "peach": "Pfirsich"}

const EYE_LABELS := {"brown": "Braun", "hazel": "Hasel", "green": "Grün", "blue": "Blau", "gray": "Grau"}

const FACE_LABELS := {"smile": "Lächeln", "open": "Offen", "neutral": "Neutral", "freckles": "Sommersprossen"}

const GENDER_LABELS := {"m": "Junge", "f": "Mädchen"}

const SKIN_COLORS := {"porcelain": "#f8d9c0", "fair": "#f2c9a8", "light": "#e8b48c", "tan": "#d69a6e", "olive": "#b97b52", "brown": "#945c3b", "deep": "#6e3f2a", "rich": "#4a2a1e"}

const HAIR_COLORS := {"black": "#3a2f46", "darkbrown": "#4a3024", "brown": "#7a4a2e", "auburn": "#a34a2a", "blonde": "#e8c16a", "platinum": "#e9e2d0", "ginger": "#c85a2e", "teal": "#2f8f8a", "lavender": "#8a6bb5", "pink": "#d56a8c"}

const EYE_COLORS := {"brown": "#8a5a38", "hazel": "#a38a4a", "green": "#4f8f65", "blue": "#4f7fa8", "gray": "#7a8490"}

const BG_COLORS := {"cream": "#f6ead8", "mint": "#d8efe4", "sky": "#d8e8f6", "peach": "#f6ddd0"}

const AVATAR_DIR := "res://assets/ui/profile/avatars/png/"

const ENTRIES := [
  {"id": "avatar_001", "gender": "m", "style": "sidepart", "hair": "black", "skin": "rich", "accessory": "headphones", "outfit": "teal", "bg": "sky", "eye": "blue", "face": "neutral"},
  {"id": "avatar_002", "gender": "f", "style": "lowpony", "hair": "blonde", "skin": "fair", "accessory": "cap", "outfit": "teal", "bg": "sky", "eye": "hazel", "face": "open"},
  {"id": "avatar_003", "gender": "f", "style": "ponytail", "hair": "black", "skin": "olive", "accessory": "glasses_square", "outfit": "rose", "bg": "sky", "eye": "blue", "face": "smile"},
  {"id": "avatar_004", "gender": "f", "style": "wavy", "hair": "auburn", "skin": "deep", "accessory": "bow", "outfit": "denim", "bg": "sky", "eye": "gray", "face": "neutral"},
  {"id": "avatar_005", "gender": "f", "style": "lowpony", "hair": "auburn", "skin": "rich", "accessory": "none", "outfit": "denim", "bg": "peach", "eye": "green", "face": "neutral"},
  {"id": "avatar_006", "gender": "m", "style": "pixie", "hair": "black", "skin": "tan", "accessory": "flower", "outfit": "teal", "bg": "peach", "eye": "gray", "face": "open"},
  {"id": "avatar_007", "gender": "m", "style": "crop", "hair": "black", "skin": "brown", "accessory": "headphones", "outfit": "leaf", "bg": "cream", "eye": "brown", "face": "open"},
  {"id": "avatar_008", "gender": "m", "style": "bob", "hair": "blonde", "skin": "olive", "accessory": "cap", "outfit": "navy", "bg": "sky", "eye": "brown", "face": "freckles"},
  {"id": "avatar_009", "gender": "f", "style": "braids", "hair": "darkbrown", "skin": "rich", "accessory": "stars", "outfit": "denim", "bg": "mint", "eye": "green", "face": "neutral"},
  {"id": "avatar_010", "gender": "f", "style": "pixie", "hair": "auburn", "skin": "light", "accessory": "beret", "outfit": "denim", "bg": "peach", "eye": "blue", "face": "neutral"},
  {"id": "avatar_011", "gender": "m", "style": "crop", "hair": "lavender", "skin": "light", "accessory": "stars", "outfit": "mustard", "bg": "peach", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_012", "gender": "f", "style": "wavy", "hair": "blonde", "skin": "light", "accessory": "beanie", "outfit": "navy", "bg": "peach", "eye": "brown", "face": "neutral"},
  {"id": "avatar_013", "gender": "f", "style": "pixie", "hair": "darkbrown", "skin": "tan", "accessory": "beret", "outfit": "coral", "bg": "mint", "eye": "blue", "face": "open"},
  {"id": "avatar_014", "gender": "m", "style": "ponytail", "hair": "brown", "skin": "light", "accessory": "glasses_square", "outfit": "leaf", "bg": "sky", "eye": "blue", "face": "open"},
  {"id": "avatar_015", "gender": "m", "style": "afro", "hair": "auburn", "skin": "rich", "accessory": "stars", "outfit": "teal", "bg": "peach", "eye": "brown", "face": "open"},
  {"id": "avatar_016", "gender": "m", "style": "long", "hair": "platinum", "skin": "porcelain", "accessory": "headphones", "outfit": "rose", "bg": "peach", "eye": "brown", "face": "freckles"},
  {"id": "avatar_017", "gender": "m", "style": "bun", "hair": "black", "skin": "olive", "accessory": "bow", "outfit": "coral", "bg": "peach", "eye": "blue", "face": "open"},
  {"id": "avatar_018", "gender": "f", "style": "pixie", "hair": "auburn", "skin": "deep", "accessory": "glasses_square", "outfit": "denim", "bg": "cream", "eye": "gray", "face": "freckles"},
  {"id": "avatar_019", "gender": "f", "style": "afro", "hair": "lavender", "skin": "light", "accessory": "stars", "outfit": "grape", "bg": "cream", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_020", "gender": "f", "style": "bun", "hair": "auburn", "skin": "light", "accessory": "glasses_round", "outfit": "leaf", "bg": "sky", "eye": "blue", "face": "neutral"},
  {"id": "avatar_021", "gender": "m", "style": "spacebuns", "hair": "blonde", "skin": "rich", "accessory": "stars", "outfit": "grape", "bg": "mint", "eye": "green", "face": "open"},
  {"id": "avatar_022", "gender": "m", "style": "bob", "hair": "lavender", "skin": "light", "accessory": "headphones", "outfit": "navy", "bg": "sky", "eye": "blue", "face": "freckles"},
  {"id": "avatar_023", "gender": "m", "style": "ponytail", "hair": "brown", "skin": "rich", "accessory": "glasses_round", "outfit": "coral", "bg": "mint", "eye": "brown", "face": "smile"},
  {"id": "avatar_024", "gender": "m", "style": "bun", "hair": "platinum", "skin": "deep", "accessory": "flower", "outfit": "teal", "bg": "mint", "eye": "gray", "face": "freckles"},
  {"id": "avatar_025", "gender": "f", "style": "ponytail", "hair": "brown", "skin": "deep", "accessory": "bow", "outfit": "navy", "bg": "mint", "eye": "gray", "face": "neutral"},
  {"id": "avatar_026", "gender": "m", "style": "bob", "hair": "teal", "skin": "fair", "accessory": "cap", "outfit": "denim", "bg": "peach", "eye": "hazel", "face": "open"},
  {"id": "avatar_027", "gender": "m", "style": "afro", "hair": "lavender", "skin": "deep", "accessory": "none", "outfit": "denim", "bg": "sky", "eye": "blue", "face": "open"},
  {"id": "avatar_028", "gender": "m", "style": "braids", "hair": "darkbrown", "skin": "brown", "accessory": "headphones", "outfit": "grape", "bg": "peach", "eye": "gray", "face": "freckles"},
  {"id": "avatar_029", "gender": "m", "style": "wavy", "hair": "auburn", "skin": "olive", "accessory": "beret", "outfit": "mustard", "bg": "cream", "eye": "green", "face": "neutral"},
  {"id": "avatar_030", "gender": "f", "style": "pixie", "hair": "pink", "skin": "tan", "accessory": "cap", "outfit": "rose", "bg": "mint", "eye": "green", "face": "smile"},
  {"id": "avatar_031", "gender": "m", "style": "bun", "hair": "blonde", "skin": "porcelain", "accessory": "bow", "outfit": "grape", "bg": "mint", "eye": "gray", "face": "smile"},
  {"id": "avatar_032", "gender": "m", "style": "afro", "hair": "black", "skin": "deep", "accessory": "bow", "outfit": "mustard", "bg": "cream", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_033", "gender": "f", "style": "ponytail", "hair": "lavender", "skin": "deep", "accessory": "flower", "outfit": "teal", "bg": "mint", "eye": "gray", "face": "freckles"},
  {"id": "avatar_034", "gender": "f", "style": "pixie", "hair": "darkbrown", "skin": "tan", "accessory": "none", "outfit": "coral", "bg": "sky", "eye": "brown", "face": "open"},
  {"id": "avatar_035", "gender": "m", "style": "lowpony", "hair": "darkbrown", "skin": "deep", "accessory": "stars", "outfit": "teal", "bg": "cream", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_036", "gender": "m", "style": "afro", "hair": "darkbrown", "skin": "rich", "accessory": "none", "outfit": "denim", "bg": "sky", "eye": "brown", "face": "neutral"},
  {"id": "avatar_037", "gender": "m", "style": "wavy", "hair": "blonde", "skin": "tan", "accessory": "flower", "outfit": "teal", "bg": "sky", "eye": "gray", "face": "open"},
  {"id": "avatar_038", "gender": "f", "style": "long", "hair": "platinum", "skin": "deep", "accessory": "beret", "outfit": "mustard", "bg": "sky", "eye": "gray", "face": "neutral"},
  {"id": "avatar_039", "gender": "m", "style": "wavy", "hair": "lavender", "skin": "brown", "accessory": "beanie", "outfit": "leaf", "bg": "mint", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_040", "gender": "f", "style": "sidepart", "hair": "pink", "skin": "porcelain", "accessory": "headphones", "outfit": "grape", "bg": "mint", "eye": "green", "face": "smile"},
  {"id": "avatar_041", "gender": "m", "style": "afro", "hair": "blonde", "skin": "rich", "accessory": "stars", "outfit": "leaf", "bg": "peach", "eye": "brown", "face": "neutral"},
  {"id": "avatar_042", "gender": "f", "style": "afro", "hair": "brown", "skin": "tan", "accessory": "none", "outfit": "mustard", "bg": "mint", "eye": "brown", "face": "open"},
  {"id": "avatar_043", "gender": "m", "style": "lowpony", "hair": "brown", "skin": "tan", "accessory": "cap", "outfit": "coral", "bg": "cream", "eye": "blue", "face": "freckles"},
  {"id": "avatar_044", "gender": "f", "style": "ponytail", "hair": "auburn", "skin": "fair", "accessory": "stars", "outfit": "teal", "bg": "mint", "eye": "brown", "face": "freckles"},
  {"id": "avatar_045", "gender": "f", "style": "lowpony", "hair": "black", "skin": "fair", "accessory": "glasses_round", "outfit": "grape", "bg": "cream", "eye": "brown", "face": "smile"},
  {"id": "avatar_046", "gender": "m", "style": "lowpony", "hair": "auburn", "skin": "porcelain", "accessory": "cap", "outfit": "mustard", "bg": "cream", "eye": "gray", "face": "neutral"},
  {"id": "avatar_047", "gender": "f", "style": "sidepart", "hair": "ginger", "skin": "tan", "accessory": "beanie", "outfit": "rose", "bg": "sky", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_048", "gender": "f", "style": "afro", "hair": "lavender", "skin": "brown", "accessory": "glasses_square", "outfit": "teal", "bg": "sky", "eye": "gray", "face": "open"},
  {"id": "avatar_049", "gender": "m", "style": "bun", "hair": "pink", "skin": "olive", "accessory": "stars", "outfit": "denim", "bg": "peach", "eye": "gray", "face": "open"},
  {"id": "avatar_050", "gender": "m", "style": "wavy", "hair": "darkbrown", "skin": "olive", "accessory": "glasses_round", "outfit": "mustard", "bg": "cream", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_051", "gender": "m", "style": "bob", "hair": "ginger", "skin": "tan", "accessory": "beanie", "outfit": "leaf", "bg": "sky", "eye": "brown", "face": "open"},
  {"id": "avatar_052", "gender": "m", "style": "sidepart", "hair": "teal", "skin": "fair", "accessory": "cap", "outfit": "grape", "bg": "mint", "eye": "blue", "face": "open"},
  {"id": "avatar_053", "gender": "m", "style": "afro", "hair": "blonde", "skin": "brown", "accessory": "flower", "outfit": "teal", "bg": "cream", "eye": "brown", "face": "freckles"},
  {"id": "avatar_054", "gender": "f", "style": "bun", "hair": "teal", "skin": "olive", "accessory": "glasses_round", "outfit": "navy", "bg": "peach", "eye": "gray", "face": "smile"},
  {"id": "avatar_055", "gender": "f", "style": "braids", "hair": "teal", "skin": "brown", "accessory": "beanie", "outfit": "navy", "bg": "peach", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_056", "gender": "f", "style": "afro", "hair": "black", "skin": "light", "accessory": "glasses_square", "outfit": "denim", "bg": "mint", "eye": "blue", "face": "smile"},
  {"id": "avatar_057", "gender": "m", "style": "sidepart", "hair": "blonde", "skin": "fair", "accessory": "glasses_round", "outfit": "mustard", "bg": "cream", "eye": "blue", "face": "freckles"},
  {"id": "avatar_058", "gender": "m", "style": "sidepart", "hair": "brown", "skin": "rich", "accessory": "bow", "outfit": "teal", "bg": "cream", "eye": "gray", "face": "smile"},
  {"id": "avatar_059", "gender": "m", "style": "long", "hair": "auburn", "skin": "deep", "accessory": "beret", "outfit": "navy", "bg": "cream", "eye": "green", "face": "neutral"},
  {"id": "avatar_060", "gender": "m", "style": "afro", "hair": "platinum", "skin": "light", "accessory": "flower", "outfit": "mustard", "bg": "sky", "eye": "blue", "face": "freckles"},
  {"id": "avatar_061", "gender": "f", "style": "crop", "hair": "platinum", "skin": "porcelain", "accessory": "glasses_square", "outfit": "rose", "bg": "peach", "eye": "gray", "face": "neutral"},
  {"id": "avatar_062", "gender": "f", "style": "crop", "hair": "darkbrown", "skin": "deep", "accessory": "cap", "outfit": "navy", "bg": "sky", "eye": "gray", "face": "smile"},
  {"id": "avatar_063", "gender": "m", "style": "long", "hair": "black", "skin": "rich", "accessory": "glasses_square", "outfit": "coral", "bg": "cream", "eye": "blue", "face": "neutral"},
  {"id": "avatar_064", "gender": "f", "style": "pixie", "hair": "brown", "skin": "porcelain", "accessory": "flower", "outfit": "rose", "bg": "cream", "eye": "brown", "face": "freckles"},
  {"id": "avatar_065", "gender": "f", "style": "pixie", "hair": "platinum", "skin": "light", "accessory": "headphones", "outfit": "navy", "bg": "peach", "eye": "blue", "face": "smile"},
  {"id": "avatar_066", "gender": "f", "style": "ponytail", "hair": "brown", "skin": "porcelain", "accessory": "bow", "outfit": "teal", "bg": "mint", "eye": "green", "face": "smile"},
  {"id": "avatar_067", "gender": "f", "style": "wavy", "hair": "darkbrown", "skin": "brown", "accessory": "cap", "outfit": "leaf", "bg": "peach", "eye": "blue", "face": "neutral"},
  {"id": "avatar_068", "gender": "m", "style": "bob", "hair": "lavender", "skin": "brown", "accessory": "bow", "outfit": "mustard", "bg": "cream", "eye": "blue", "face": "smile"},
  {"id": "avatar_069", "gender": "f", "style": "braids", "hair": "platinum", "skin": "tan", "accessory": "glasses_square", "outfit": "mustard", "bg": "peach", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_070", "gender": "m", "style": "spacebuns", "hair": "platinum", "skin": "olive", "accessory": "glasses_round", "outfit": "mustard", "bg": "mint", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_071", "gender": "f", "style": "bob", "hair": "black", "skin": "tan", "accessory": "flower", "outfit": "rose", "bg": "mint", "eye": "brown", "face": "neutral"},
  {"id": "avatar_072", "gender": "m", "style": "braids", "hair": "darkbrown", "skin": "fair", "accessory": "headphones", "outfit": "teal", "bg": "mint", "eye": "green", "face": "smile"},
  {"id": "avatar_073", "gender": "m", "style": "spacebuns", "hair": "pink", "skin": "deep", "accessory": "glasses_round", "outfit": "navy", "bg": "sky", "eye": "brown", "face": "open"},
  {"id": "avatar_074", "gender": "f", "style": "lowpony", "hair": "blonde", "skin": "brown", "accessory": "headphones", "outfit": "leaf", "bg": "sky", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_075", "gender": "f", "style": "ponytail", "hair": "black", "skin": "deep", "accessory": "glasses_square", "outfit": "mustard", "bg": "sky", "eye": "gray", "face": "open"},
  {"id": "avatar_076", "gender": "m", "style": "bob", "hair": "lavender", "skin": "light", "accessory": "headphones", "outfit": "denim", "bg": "cream", "eye": "hazel", "face": "open"},
  {"id": "avatar_077", "gender": "m", "style": "sidepart", "hair": "brown", "skin": "tan", "accessory": "cap", "outfit": "navy", "bg": "peach", "eye": "brown", "face": "neutral"},
  {"id": "avatar_078", "gender": "m", "style": "pixie", "hair": "teal", "skin": "deep", "accessory": "beanie", "outfit": "coral", "bg": "sky", "eye": "brown", "face": "open"},
  {"id": "avatar_079", "gender": "f", "style": "spacebuns", "hair": "platinum", "skin": "olive", "accessory": "stars", "outfit": "leaf", "bg": "sky", "eye": "green", "face": "neutral"},
  {"id": "avatar_080", "gender": "m", "style": "wavy", "hair": "pink", "skin": "brown", "accessory": "cap", "outfit": "coral", "bg": "mint", "eye": "green", "face": "freckles"},
  {"id": "avatar_081", "gender": "f", "style": "crop", "hair": "pink", "skin": "olive", "accessory": "beret", "outfit": "navy", "bg": "peach", "eye": "gray", "face": "open"},
  {"id": "avatar_082", "gender": "m", "style": "pixie", "hair": "auburn", "skin": "light", "accessory": "beanie", "outfit": "rose", "bg": "mint", "eye": "brown", "face": "open"},
  {"id": "avatar_083", "gender": "f", "style": "crop", "hair": "darkbrown", "skin": "porcelain", "accessory": "beret", "outfit": "mustard", "bg": "peach", "eye": "gray", "face": "smile"},
  {"id": "avatar_084", "gender": "f", "style": "lowpony", "hair": "blonde", "skin": "brown", "accessory": "glasses_round", "outfit": "teal", "bg": "mint", "eye": "hazel", "face": "smile"},
  {"id": "avatar_085", "gender": "f", "style": "bun", "hair": "lavender", "skin": "light", "accessory": "flower", "outfit": "mustard", "bg": "mint", "eye": "blue", "face": "neutral"},
  {"id": "avatar_086", "gender": "f", "style": "lowpony", "hair": "brown", "skin": "light", "accessory": "cap", "outfit": "leaf", "bg": "cream", "eye": "gray", "face": "open"},
  {"id": "avatar_087", "gender": "m", "style": "bob", "hair": "platinum", "skin": "fair", "accessory": "beanie", "outfit": "denim", "bg": "cream", "eye": "gray", "face": "freckles"},
  {"id": "avatar_088", "gender": "f", "style": "sidepart", "hair": "ginger", "skin": "brown", "accessory": "cap", "outfit": "navy", "bg": "sky", "eye": "green", "face": "neutral"},
  {"id": "avatar_089", "gender": "f", "style": "bob", "hair": "ginger", "skin": "porcelain", "accessory": "stars", "outfit": "leaf", "bg": "sky", "eye": "green", "face": "neutral"},
  {"id": "avatar_090", "gender": "f", "style": "spacebuns", "hair": "ginger", "skin": "brown", "accessory": "none", "outfit": "teal", "bg": "sky", "eye": "gray", "face": "smile"},
  {"id": "avatar_091", "gender": "f", "style": "sidepart", "hair": "ginger", "skin": "brown", "accessory": "beanie", "outfit": "denim", "bg": "mint", "eye": "gray", "face": "open"},
  {"id": "avatar_092", "gender": "m", "style": "sidepart", "hair": "lavender", "skin": "porcelain", "accessory": "beanie", "outfit": "rose", "bg": "mint", "eye": "green", "face": "neutral"},
  {"id": "avatar_093", "gender": "m", "style": "ponytail", "hair": "lavender", "skin": "porcelain", "accessory": "flower", "outfit": "coral", "bg": "mint", "eye": "blue", "face": "freckles"},
  {"id": "avatar_094", "gender": "m", "style": "lowpony", "hair": "blonde", "skin": "olive", "accessory": "cap", "outfit": "mustard", "bg": "cream", "eye": "green", "face": "neutral"},
  {"id": "avatar_095", "gender": "m", "style": "spacebuns", "hair": "platinum", "skin": "deep", "accessory": "glasses_square", "outfit": "coral", "bg": "mint", "eye": "blue", "face": "freckles"},
  {"id": "avatar_096", "gender": "f", "style": "spacebuns", "hair": "ginger", "skin": "tan", "accessory": "glasses_square", "outfit": "denim", "bg": "mint", "eye": "brown", "face": "neutral"},
  {"id": "avatar_097", "gender": "m", "style": "bun", "hair": "ginger", "skin": "rich", "accessory": "flower", "outfit": "teal", "bg": "sky", "eye": "gray", "face": "freckles"},
  {"id": "avatar_098", "gender": "m", "style": "ponytail", "hair": "auburn", "skin": "tan", "accessory": "bow", "outfit": "teal", "bg": "cream", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_099", "gender": "f", "style": "bob", "hair": "ginger", "skin": "olive", "accessory": "headphones", "outfit": "denim", "bg": "sky", "eye": "brown", "face": "smile"},
  {"id": "avatar_100", "gender": "f", "style": "sidepart", "hair": "pink", "skin": "olive", "accessory": "stars", "outfit": "denim", "bg": "cream", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_101", "gender": "m", "style": "pixie", "hair": "auburn", "skin": "light", "accessory": "cap", "outfit": "coral", "bg": "mint", "eye": "brown", "face": "open"},
  {"id": "avatar_102", "gender": "f", "style": "crop", "hair": "ginger", "skin": "porcelain", "accessory": "headphones", "outfit": "navy", "bg": "cream", "eye": "brown", "face": "neutral"},
  {"id": "avatar_103", "gender": "f", "style": "spacebuns", "hair": "black", "skin": "porcelain", "accessory": "flower", "outfit": "navy", "bg": "mint", "eye": "gray", "face": "neutral"},
  {"id": "avatar_104", "gender": "f", "style": "bun", "hair": "pink", "skin": "porcelain", "accessory": "bow", "outfit": "mustard", "bg": "mint", "eye": "green", "face": "freckles"},
  {"id": "avatar_105", "gender": "m", "style": "bob", "hair": "lavender", "skin": "fair", "accessory": "headphones", "outfit": "leaf", "bg": "mint", "eye": "green", "face": "smile"},
  {"id": "avatar_106", "gender": "f", "style": "long", "hair": "black", "skin": "olive", "accessory": "none", "outfit": "leaf", "bg": "cream", "eye": "gray", "face": "smile"},
  {"id": "avatar_107", "gender": "m", "style": "pixie", "hair": "darkbrown", "skin": "rich", "accessory": "beanie", "outfit": "rose", "bg": "peach", "eye": "brown", "face": "smile"},
  {"id": "avatar_108", "gender": "m", "style": "braids", "hair": "auburn", "skin": "tan", "accessory": "cap", "outfit": "denim", "bg": "cream", "eye": "hazel", "face": "smile"},
  {"id": "avatar_109", "gender": "m", "style": "ponytail", "hair": "black", "skin": "tan", "accessory": "bow", "outfit": "leaf", "bg": "sky", "eye": "blue", "face": "freckles"},
  {"id": "avatar_110", "gender": "f", "style": "braids", "hair": "platinum", "skin": "tan", "accessory": "headphones", "outfit": "navy", "bg": "sky", "eye": "green", "face": "freckles"},
  {"id": "avatar_111", "gender": "f", "style": "wavy", "hair": "pink", "skin": "light", "accessory": "headphones", "outfit": "grape", "bg": "sky", "eye": "green", "face": "neutral"},
  {"id": "avatar_112", "gender": "m", "style": "wavy", "hair": "blonde", "skin": "light", "accessory": "headphones", "outfit": "grape", "bg": "sky", "eye": "green", "face": "smile"},
  {"id": "avatar_113", "gender": "m", "style": "bun", "hair": "lavender", "skin": "olive", "accessory": "glasses_square", "outfit": "coral", "bg": "peach", "eye": "brown", "face": "smile"},
  {"id": "avatar_114", "gender": "m", "style": "crop", "hair": "lavender", "skin": "rich", "accessory": "glasses_square", "outfit": "navy", "bg": "peach", "eye": "hazel", "face": "open"},
  {"id": "avatar_115", "gender": "f", "style": "crop", "hair": "blonde", "skin": "brown", "accessory": "beret", "outfit": "leaf", "bg": "peach", "eye": "hazel", "face": "smile"},
  {"id": "avatar_116", "gender": "m", "style": "sidepart", "hair": "auburn", "skin": "deep", "accessory": "cap", "outfit": "grape", "bg": "cream", "eye": "green", "face": "open"},
  {"id": "avatar_117", "gender": "m", "style": "braids", "hair": "lavender", "skin": "fair", "accessory": "flower", "outfit": "leaf", "bg": "cream", "eye": "brown", "face": "freckles"},
  {"id": "avatar_118", "gender": "m", "style": "spacebuns", "hair": "brown", "skin": "olive", "accessory": "none", "outfit": "rose", "bg": "cream", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_119", "gender": "f", "style": "bun", "hair": "teal", "skin": "porcelain", "accessory": "glasses_round", "outfit": "grape", "bg": "cream", "eye": "hazel", "face": "open"},
  {"id": "avatar_120", "gender": "f", "style": "braids", "hair": "pink", "skin": "light", "accessory": "beret", "outfit": "rose", "bg": "peach", "eye": "green", "face": "neutral"},
  {"id": "avatar_121", "gender": "m", "style": "long", "hair": "platinum", "skin": "tan", "accessory": "glasses_round", "outfit": "coral", "bg": "peach", "eye": "blue", "face": "open"},
  {"id": "avatar_122", "gender": "f", "style": "afro", "hair": "lavender", "skin": "deep", "accessory": "glasses_square", "outfit": "grape", "bg": "sky", "eye": "blue", "face": "smile"},
  {"id": "avatar_123", "gender": "f", "style": "pixie", "hair": "black", "skin": "light", "accessory": "flower", "outfit": "teal", "bg": "sky", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_124", "gender": "f", "style": "spacebuns", "hair": "platinum", "skin": "tan", "accessory": "none", "outfit": "mustard", "bg": "sky", "eye": "blue", "face": "neutral"},
  {"id": "avatar_125", "gender": "m", "style": "afro", "hair": "teal", "skin": "deep", "accessory": "none", "outfit": "leaf", "bg": "sky", "eye": "gray", "face": "open"},
  {"id": "avatar_126", "gender": "m", "style": "pixie", "hair": "ginger", "skin": "porcelain", "accessory": "none", "outfit": "rose", "bg": "cream", "eye": "green", "face": "smile"},
  {"id": "avatar_127", "gender": "f", "style": "bob", "hair": "auburn", "skin": "deep", "accessory": "stars", "outfit": "navy", "bg": "cream", "eye": "gray", "face": "smile"},
  {"id": "avatar_128", "gender": "f", "style": "lowpony", "hair": "teal", "skin": "rich", "accessory": "cap", "outfit": "navy", "bg": "cream", "eye": "hazel", "face": "smile"},
  {"id": "avatar_129", "gender": "m", "style": "spacebuns", "hair": "ginger", "skin": "fair", "accessory": "bow", "outfit": "rose", "bg": "sky", "eye": "green", "face": "open"},
  {"id": "avatar_130", "gender": "m", "style": "lowpony", "hair": "teal", "skin": "porcelain", "accessory": "cap", "outfit": "leaf", "bg": "peach", "eye": "brown", "face": "neutral"},
  {"id": "avatar_131", "gender": "f", "style": "braids", "hair": "teal", "skin": "rich", "accessory": "flower", "outfit": "teal", "bg": "cream", "eye": "green", "face": "smile"},
  {"id": "avatar_132", "gender": "m", "style": "pixie", "hair": "darkbrown", "skin": "tan", "accessory": "headphones", "outfit": "teal", "bg": "sky", "eye": "green", "face": "neutral"},
  {"id": "avatar_133", "gender": "m", "style": "spacebuns", "hair": "lavender", "skin": "tan", "accessory": "stars", "outfit": "navy", "bg": "mint", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_134", "gender": "m", "style": "afro", "hair": "platinum", "skin": "tan", "accessory": "flower", "outfit": "navy", "bg": "sky", "eye": "green", "face": "neutral"},
  {"id": "avatar_135", "gender": "f", "style": "braids", "hair": "auburn", "skin": "rich", "accessory": "beanie", "outfit": "rose", "bg": "peach", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_136", "gender": "f", "style": "braids", "hair": "brown", "skin": "brown", "accessory": "flower", "outfit": "rose", "bg": "mint", "eye": "brown", "face": "smile"},
  {"id": "avatar_137", "gender": "m", "style": "braids", "hair": "platinum", "skin": "rich", "accessory": "flower", "outfit": "leaf", "bg": "sky", "eye": "green", "face": "smile"},
  {"id": "avatar_138", "gender": "m", "style": "sidepart", "hair": "pink", "skin": "olive", "accessory": "beret", "outfit": "rose", "bg": "peach", "eye": "gray", "face": "neutral"},
  {"id": "avatar_139", "gender": "f", "style": "spacebuns", "hair": "ginger", "skin": "olive", "accessory": "none", "outfit": "grape", "bg": "mint", "eye": "gray", "face": "freckles"},
  {"id": "avatar_140", "gender": "m", "style": "spacebuns", "hair": "brown", "skin": "light", "accessory": "glasses_square", "outfit": "denim", "bg": "cream", "eye": "brown", "face": "smile"},
  {"id": "avatar_141", "gender": "f", "style": "pixie", "hair": "black", "skin": "porcelain", "accessory": "beret", "outfit": "coral", "bg": "cream", "eye": "gray", "face": "freckles"},
  {"id": "avatar_142", "gender": "m", "style": "bob", "hair": "blonde", "skin": "rich", "accessory": "glasses_square", "outfit": "coral", "bg": "mint", "eye": "green", "face": "open"},
  {"id": "avatar_143", "gender": "f", "style": "spacebuns", "hair": "black", "skin": "light", "accessory": "glasses_round", "outfit": "grape", "bg": "mint", "eye": "brown", "face": "open"},
  {"id": "avatar_144", "gender": "m", "style": "ponytail", "hair": "blonde", "skin": "light", "accessory": "glasses_square", "outfit": "leaf", "bg": "mint", "eye": "green", "face": "freckles"},
  {"id": "avatar_145", "gender": "f", "style": "lowpony", "hair": "ginger", "skin": "olive", "accessory": "glasses_round", "outfit": "denim", "bg": "peach", "eye": "green", "face": "freckles"},
  {"id": "avatar_146", "gender": "f", "style": "ponytail", "hair": "black", "skin": "rich", "accessory": "none", "outfit": "coral", "bg": "mint", "eye": "blue", "face": "freckles"},
  {"id": "avatar_147", "gender": "m", "style": "sidepart", "hair": "teal", "skin": "brown", "accessory": "headphones", "outfit": "rose", "bg": "sky", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_148", "gender": "m", "style": "pixie", "hair": "lavender", "skin": "deep", "accessory": "stars", "outfit": "navy", "bg": "sky", "eye": "green", "face": "neutral"},
  {"id": "avatar_149", "gender": "f", "style": "crop", "hair": "platinum", "skin": "light", "accessory": "glasses_square", "outfit": "coral", "bg": "sky", "eye": "blue", "face": "open"},
  {"id": "avatar_150", "gender": "f", "style": "bun", "hair": "brown", "skin": "light", "accessory": "glasses_square", "outfit": "grape", "bg": "peach", "eye": "brown", "face": "smile"},
  {"id": "avatar_151", "gender": "f", "style": "braids", "hair": "teal", "skin": "brown", "accessory": "none", "outfit": "grape", "bg": "peach", "eye": "gray", "face": "neutral"},
  {"id": "avatar_152", "gender": "f", "style": "wavy", "hair": "black", "skin": "tan", "accessory": "glasses_square", "outfit": "mustard", "bg": "mint", "eye": "blue", "face": "neutral"},
  {"id": "avatar_153", "gender": "m", "style": "pixie", "hair": "black", "skin": "brown", "accessory": "beanie", "outfit": "leaf", "bg": "sky", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_154", "gender": "f", "style": "ponytail", "hair": "teal", "skin": "deep", "accessory": "flower", "outfit": "grape", "bg": "mint", "eye": "gray", "face": "smile"},
  {"id": "avatar_155", "gender": "m", "style": "bun", "hair": "teal", "skin": "fair", "accessory": "stars", "outfit": "leaf", "bg": "cream", "eye": "gray", "face": "open"},
  {"id": "avatar_156", "gender": "m", "style": "bun", "hair": "ginger", "skin": "fair", "accessory": "none", "outfit": "coral", "bg": "peach", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_157", "gender": "f", "style": "bun", "hair": "blonde", "skin": "fair", "accessory": "glasses_round", "outfit": "denim", "bg": "sky", "eye": "blue", "face": "open"},
  {"id": "avatar_158", "gender": "m", "style": "wavy", "hair": "teal", "skin": "tan", "accessory": "beret", "outfit": "mustard", "bg": "peach", "eye": "gray", "face": "neutral"},
  {"id": "avatar_159", "gender": "m", "style": "crop", "hair": "pink", "skin": "brown", "accessory": "glasses_square", "outfit": "navy", "bg": "peach", "eye": "gray", "face": "neutral"},
  {"id": "avatar_160", "gender": "m", "style": "crop", "hair": "brown", "skin": "olive", "accessory": "flower", "outfit": "denim", "bg": "peach", "eye": "brown", "face": "smile"},
  {"id": "avatar_161", "gender": "m", "style": "crop", "hair": "pink", "skin": "rich", "accessory": "headphones", "outfit": "leaf", "bg": "sky", "eye": "blue", "face": "smile"},
  {"id": "avatar_162", "gender": "f", "style": "bob", "hair": "pink", "skin": "fair", "accessory": "stars", "outfit": "denim", "bg": "sky", "eye": "blue", "face": "freckles"},
  {"id": "avatar_163", "gender": "m", "style": "sidepart", "hair": "blonde", "skin": "porcelain", "accessory": "headphones", "outfit": "rose", "bg": "sky", "eye": "green", "face": "freckles"},
  {"id": "avatar_164", "gender": "m", "style": "spacebuns", "hair": "lavender", "skin": "porcelain", "accessory": "glasses_square", "outfit": "teal", "bg": "peach", "eye": "brown", "face": "freckles"},
  {"id": "avatar_165", "gender": "m", "style": "bob", "hair": "ginger", "skin": "porcelain", "accessory": "beanie", "outfit": "coral", "bg": "mint", "eye": "hazel", "face": "open"},
  {"id": "avatar_166", "gender": "f", "style": "bob", "hair": "black", "skin": "deep", "accessory": "none", "outfit": "mustard", "bg": "cream", "eye": "green", "face": "freckles"},
  {"id": "avatar_167", "gender": "m", "style": "afro", "hair": "pink", "skin": "porcelain", "accessory": "glasses_round", "outfit": "teal", "bg": "cream", "eye": "green", "face": "open"},
  {"id": "avatar_168", "gender": "f", "style": "long", "hair": "lavender", "skin": "fair", "accessory": "glasses_square", "outfit": "rose", "bg": "peach", "eye": "brown", "face": "freckles"},
  {"id": "avatar_169", "gender": "f", "style": "lowpony", "hair": "darkbrown", "skin": "brown", "accessory": "flower", "outfit": "navy", "bg": "mint", "eye": "green", "face": "open"},
  {"id": "avatar_170", "gender": "m", "style": "ponytail", "hair": "lavender", "skin": "brown", "accessory": "none", "outfit": "rose", "bg": "peach", "eye": "brown", "face": "neutral"},
  {"id": "avatar_171", "gender": "f", "style": "bun", "hair": "pink", "skin": "fair", "accessory": "glasses_square", "outfit": "coral", "bg": "cream", "eye": "gray", "face": "freckles"},
  {"id": "avatar_172", "gender": "m", "style": "spacebuns", "hair": "brown", "skin": "deep", "accessory": "stars", "outfit": "rose", "bg": "sky", "eye": "gray", "face": "smile"},
  {"id": "avatar_173", "gender": "m", "style": "spacebuns", "hair": "teal", "skin": "porcelain", "accessory": "flower", "outfit": "rose", "bg": "mint", "eye": "green", "face": "freckles"},
  {"id": "avatar_174", "gender": "f", "style": "pixie", "hair": "black", "skin": "brown", "accessory": "glasses_round", "outfit": "rose", "bg": "peach", "eye": "green", "face": "neutral"},
  {"id": "avatar_175", "gender": "m", "style": "pixie", "hair": "blonde", "skin": "fair", "accessory": "bow", "outfit": "denim", "bg": "peach", "eye": "green", "face": "neutral"},
  {"id": "avatar_176", "gender": "f", "style": "spacebuns", "hair": "platinum", "skin": "tan", "accessory": "none", "outfit": "grape", "bg": "sky", "eye": "green", "face": "freckles"},
  {"id": "avatar_177", "gender": "f", "style": "long", "hair": "lavender", "skin": "fair", "accessory": "cap", "outfit": "teal", "bg": "peach", "eye": "gray", "face": "open"},
  {"id": "avatar_178", "gender": "f", "style": "wavy", "hair": "pink", "skin": "deep", "accessory": "bow", "outfit": "mustard", "bg": "cream", "eye": "blue", "face": "freckles"},
  {"id": "avatar_179", "gender": "f", "style": "spacebuns", "hair": "brown", "skin": "olive", "accessory": "none", "outfit": "grape", "bg": "peach", "eye": "gray", "face": "freckles"},
  {"id": "avatar_180", "gender": "m", "style": "wavy", "hair": "blonde", "skin": "deep", "accessory": "glasses_round", "outfit": "teal", "bg": "mint", "eye": "hazel", "face": "open"},
  {"id": "avatar_181", "gender": "f", "style": "bun", "hair": "darkbrown", "skin": "brown", "accessory": "stars", "outfit": "coral", "bg": "cream", "eye": "brown", "face": "freckles"},
  {"id": "avatar_182", "gender": "m", "style": "long", "hair": "brown", "skin": "light", "accessory": "beret", "outfit": "grape", "bg": "mint", "eye": "gray", "face": "smile"},
  {"id": "avatar_183", "gender": "f", "style": "sidepart", "hair": "pink", "skin": "porcelain", "accessory": "none", "outfit": "coral", "bg": "sky", "eye": "blue", "face": "freckles"},
  {"id": "avatar_184", "gender": "f", "style": "wavy", "hair": "ginger", "skin": "fair", "accessory": "bow", "outfit": "leaf", "bg": "cream", "eye": "blue", "face": "open"},
  {"id": "avatar_185", "gender": "f", "style": "long", "hair": "black", "skin": "tan", "accessory": "beret", "outfit": "denim", "bg": "mint", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_186", "gender": "m", "style": "ponytail", "hair": "brown", "skin": "porcelain", "accessory": "glasses_round", "outfit": "grape", "bg": "cream", "eye": "brown", "face": "freckles"},
  {"id": "avatar_187", "gender": "m", "style": "crop", "hair": "brown", "skin": "porcelain", "accessory": "beanie", "outfit": "mustard", "bg": "cream", "eye": "brown", "face": "freckles"},
  {"id": "avatar_188", "gender": "f", "style": "pixie", "hair": "platinum", "skin": "rich", "accessory": "beanie", "outfit": "denim", "bg": "peach", "eye": "green", "face": "freckles"},
  {"id": "avatar_189", "gender": "m", "style": "afro", "hair": "ginger", "skin": "olive", "accessory": "glasses_square", "outfit": "rose", "bg": "peach", "eye": "gray", "face": "freckles"},
  {"id": "avatar_190", "gender": "f", "style": "afro", "hair": "blonde", "skin": "olive", "accessory": "bow", "outfit": "leaf", "bg": "peach", "eye": "hazel", "face": "open"},
  {"id": "avatar_191", "gender": "f", "style": "wavy", "hair": "pink", "skin": "porcelain", "accessory": "beanie", "outfit": "grape", "bg": "peach", "eye": "blue", "face": "freckles"},
  {"id": "avatar_192", "gender": "m", "style": "braids", "hair": "auburn", "skin": "rich", "accessory": "beret", "outfit": "coral", "bg": "cream", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_193", "gender": "m", "style": "crop", "hair": "darkbrown", "skin": "tan", "accessory": "headphones", "outfit": "navy", "bg": "peach", "eye": "blue", "face": "smile"},
  {"id": "avatar_194", "gender": "f", "style": "lowpony", "hair": "black", "skin": "rich", "accessory": "stars", "outfit": "mustard", "bg": "mint", "eye": "blue", "face": "smile"},
  {"id": "avatar_195", "gender": "f", "style": "pixie", "hair": "lavender", "skin": "deep", "accessory": "glasses_round", "outfit": "rose", "bg": "peach", "eye": "blue", "face": "neutral"},
  {"id": "avatar_196", "gender": "f", "style": "bun", "hair": "pink", "skin": "rich", "accessory": "bow", "outfit": "coral", "bg": "cream", "eye": "gray", "face": "open"},
  {"id": "avatar_197", "gender": "f", "style": "long", "hair": "auburn", "skin": "brown", "accessory": "cap", "outfit": "denim", "bg": "peach", "eye": "blue", "face": "neutral"},
  {"id": "avatar_198", "gender": "f", "style": "braids", "hair": "teal", "skin": "tan", "accessory": "beanie", "outfit": "grape", "bg": "peach", "eye": "green", "face": "smile"},
  {"id": "avatar_199", "gender": "m", "style": "ponytail", "hair": "darkbrown", "skin": "porcelain", "accessory": "stars", "outfit": "coral", "bg": "cream", "eye": "green", "face": "neutral"},
  {"id": "avatar_200", "gender": "m", "style": "wavy", "hair": "darkbrown", "skin": "fair", "accessory": "glasses_square", "outfit": "teal", "bg": "peach", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_201", "gender": "f", "style": "long", "hair": "brown", "skin": "tan", "accessory": "none", "outfit": "denim", "bg": "mint", "eye": "gray", "face": "freckles"},
  {"id": "avatar_202", "gender": "f", "style": "spacebuns", "hair": "teal", "skin": "brown", "accessory": "glasses_round", "outfit": "rose", "bg": "sky", "eye": "blue", "face": "open"},
  {"id": "avatar_203", "gender": "m", "style": "ponytail", "hair": "ginger", "skin": "light", "accessory": "glasses_round", "outfit": "coral", "bg": "cream", "eye": "blue", "face": "neutral"},
  {"id": "avatar_204", "gender": "m", "style": "bob", "hair": "auburn", "skin": "olive", "accessory": "headphones", "outfit": "grape", "bg": "mint", "eye": "brown", "face": "open"},
  {"id": "avatar_205", "gender": "f", "style": "long", "hair": "brown", "skin": "olive", "accessory": "beret", "outfit": "teal", "bg": "peach", "eye": "hazel", "face": "open"},
  {"id": "avatar_206", "gender": "m", "style": "spacebuns", "hair": "platinum", "skin": "fair", "accessory": "flower", "outfit": "teal", "bg": "sky", "eye": "brown", "face": "smile"},
  {"id": "avatar_207", "gender": "m", "style": "crop", "hair": "platinum", "skin": "fair", "accessory": "beanie", "outfit": "mustard", "bg": "mint", "eye": "hazel", "face": "open"},
  {"id": "avatar_208", "gender": "m", "style": "braids", "hair": "platinum", "skin": "brown", "accessory": "beanie", "outfit": "coral", "bg": "sky", "eye": "green", "face": "freckles"},
  {"id": "avatar_209", "gender": "m", "style": "bob", "hair": "ginger", "skin": "tan", "accessory": "glasses_square", "outfit": "grape", "bg": "cream", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_210", "gender": "f", "style": "pixie", "hair": "platinum", "skin": "brown", "accessory": "beret", "outfit": "navy", "bg": "peach", "eye": "brown", "face": "open"},
  {"id": "avatar_211", "gender": "m", "style": "sidepart", "hair": "darkbrown", "skin": "olive", "accessory": "beanie", "outfit": "leaf", "bg": "cream", "eye": "blue", "face": "freckles"},
  {"id": "avatar_212", "gender": "f", "style": "lowpony", "hair": "darkbrown", "skin": "olive", "accessory": "flower", "outfit": "rose", "bg": "sky", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_213", "gender": "f", "style": "bob", "hair": "ginger", "skin": "rich", "accessory": "headphones", "outfit": "mustard", "bg": "sky", "eye": "green", "face": "open"},
  {"id": "avatar_214", "gender": "f", "style": "crop", "hair": "brown", "skin": "rich", "accessory": "glasses_round", "outfit": "coral", "bg": "mint", "eye": "brown", "face": "smile"},
  {"id": "avatar_215", "gender": "f", "style": "spacebuns", "hair": "ginger", "skin": "fair", "accessory": "stars", "outfit": "teal", "bg": "peach", "eye": "brown", "face": "neutral"},
  {"id": "avatar_216", "gender": "f", "style": "pixie", "hair": "auburn", "skin": "olive", "accessory": "headphones", "outfit": "rose", "bg": "sky", "eye": "brown", "face": "freckles"},
  {"id": "avatar_217", "gender": "f", "style": "bun", "hair": "auburn", "skin": "fair", "accessory": "glasses_round", "outfit": "navy", "bg": "sky", "eye": "hazel", "face": "smile"},
  {"id": "avatar_218", "gender": "m", "style": "bun", "hair": "blonde", "skin": "porcelain", "accessory": "stars", "outfit": "leaf", "bg": "mint", "eye": "blue", "face": "neutral"},
  {"id": "avatar_219", "gender": "f", "style": "ponytail", "hair": "platinum", "skin": "porcelain", "accessory": "glasses_round", "outfit": "denim", "bg": "peach", "eye": "gray", "face": "neutral"},
  {"id": "avatar_220", "gender": "f", "style": "bob", "hair": "brown", "skin": "rich", "accessory": "beanie", "outfit": "leaf", "bg": "peach", "eye": "gray", "face": "neutral"},
  {"id": "avatar_221", "gender": "f", "style": "crop", "hair": "blonde", "skin": "deep", "accessory": "headphones", "outfit": "navy", "bg": "peach", "eye": "gray", "face": "smile"},
  {"id": "avatar_222", "gender": "f", "style": "sidepart", "hair": "pink", "skin": "rich", "accessory": "stars", "outfit": "leaf", "bg": "sky", "eye": "brown", "face": "open"},
  {"id": "avatar_223", "gender": "f", "style": "lowpony", "hair": "blonde", "skin": "fair", "accessory": "none", "outfit": "grape", "bg": "sky", "eye": "gray", "face": "open"},
  {"id": "avatar_224", "gender": "m", "style": "bob", "hair": "teal", "skin": "light", "accessory": "cap", "outfit": "coral", "bg": "peach", "eye": "green", "face": "freckles"},
  {"id": "avatar_225", "gender": "f", "style": "spacebuns", "hair": "darkbrown", "skin": "rich", "accessory": "none", "outfit": "coral", "bg": "mint", "eye": "hazel", "face": "open"},
  {"id": "avatar_226", "gender": "m", "style": "braids", "hair": "teal", "skin": "rich", "accessory": "headphones", "outfit": "teal", "bg": "cream", "eye": "blue", "face": "open"},
  {"id": "avatar_227", "gender": "f", "style": "lowpony", "hair": "ginger", "skin": "light", "accessory": "headphones", "outfit": "leaf", "bg": "cream", "eye": "brown", "face": "smile"},
  {"id": "avatar_228", "gender": "f", "style": "afro", "hair": "blonde", "skin": "fair", "accessory": "flower", "outfit": "grape", "bg": "mint", "eye": "hazel", "face": "smile"},
  {"id": "avatar_229", "gender": "f", "style": "afro", "hair": "auburn", "skin": "fair", "accessory": "flower", "outfit": "denim", "bg": "cream", "eye": "brown", "face": "freckles"},
  {"id": "avatar_230", "gender": "f", "style": "sidepart", "hair": "auburn", "skin": "fair", "accessory": "beret", "outfit": "coral", "bg": "cream", "eye": "gray", "face": "open"},
  {"id": "avatar_231", "gender": "f", "style": "ponytail", "hair": "platinum", "skin": "brown", "accessory": "bow", "outfit": "leaf", "bg": "cream", "eye": "blue", "face": "open"},
  {"id": "avatar_232", "gender": "m", "style": "wavy", "hair": "auburn", "skin": "fair", "accessory": "beanie", "outfit": "teal", "bg": "sky", "eye": "green", "face": "neutral"},
  {"id": "avatar_233", "gender": "m", "style": "ponytail", "hair": "pink", "skin": "tan", "accessory": "stars", "outfit": "rose", "bg": "sky", "eye": "hazel", "face": "smile"},
  {"id": "avatar_234", "gender": "f", "style": "long", "hair": "teal", "skin": "porcelain", "accessory": "cap", "outfit": "grape", "bg": "mint", "eye": "hazel", "face": "open"},
  {"id": "avatar_235", "gender": "m", "style": "crop", "hair": "teal", "skin": "olive", "accessory": "beanie", "outfit": "mustard", "bg": "cream", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_236", "gender": "m", "style": "afro", "hair": "lavender", "skin": "deep", "accessory": "glasses_square", "outfit": "rose", "bg": "mint", "eye": "gray", "face": "smile"},
  {"id": "avatar_237", "gender": "m", "style": "long", "hair": "darkbrown", "skin": "tan", "accessory": "beanie", "outfit": "mustard", "bg": "sky", "eye": "blue", "face": "neutral"},
  {"id": "avatar_238", "gender": "m", "style": "braids", "hair": "darkbrown", "skin": "tan", "accessory": "glasses_round", "outfit": "leaf", "bg": "cream", "eye": "blue", "face": "open"},
  {"id": "avatar_239", "gender": "m", "style": "spacebuns", "hair": "teal", "skin": "light", "accessory": "glasses_round", "outfit": "leaf", "bg": "cream", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_240", "gender": "m", "style": "crop", "hair": "brown", "skin": "brown", "accessory": "bow", "outfit": "navy", "bg": "peach", "eye": "brown", "face": "smile"},
  {"id": "avatar_241", "gender": "f", "style": "crop", "hair": "teal", "skin": "deep", "accessory": "glasses_round", "outfit": "denim", "bg": "mint", "eye": "brown", "face": "open"},
  {"id": "avatar_242", "gender": "f", "style": "afro", "hair": "ginger", "skin": "rich", "accessory": "glasses_square", "outfit": "grape", "bg": "mint", "eye": "hazel", "face": "open"},
  {"id": "avatar_243", "gender": "f", "style": "ponytail", "hair": "teal", "skin": "rich", "accessory": "bow", "outfit": "mustard", "bg": "mint", "eye": "gray", "face": "smile"},
  {"id": "avatar_244", "gender": "m", "style": "sidepart", "hair": "teal", "skin": "olive", "accessory": "bow", "outfit": "navy", "bg": "sky", "eye": "green", "face": "freckles"},
  {"id": "avatar_245", "gender": "m", "style": "wavy", "hair": "darkbrown", "skin": "deep", "accessory": "flower", "outfit": "grape", "bg": "cream", "eye": "gray", "face": "neutral"},
  {"id": "avatar_246", "gender": "m", "style": "bun", "hair": "pink", "skin": "light", "accessory": "flower", "outfit": "teal", "bg": "mint", "eye": "gray", "face": "smile"},
  {"id": "avatar_247", "gender": "m", "style": "long", "hair": "ginger", "skin": "deep", "accessory": "cap", "outfit": "denim", "bg": "sky", "eye": "blue", "face": "freckles"},
  {"id": "avatar_248", "gender": "f", "style": "wavy", "hair": "teal", "skin": "rich", "accessory": "flower", "outfit": "grape", "bg": "peach", "eye": "brown", "face": "smile"},
  {"id": "avatar_249", "gender": "f", "style": "sidepart", "hair": "blonde", "skin": "brown", "accessory": "beret", "outfit": "teal", "bg": "sky", "eye": "gray", "face": "smile"},
  {"id": "avatar_250", "gender": "f", "style": "afro", "hair": "auburn", "skin": "rich", "accessory": "bow", "outfit": "mustard", "bg": "sky", "eye": "hazel", "face": "smile"},
  {"id": "avatar_251", "gender": "m", "style": "long", "hair": "lavender", "skin": "light", "accessory": "none", "outfit": "rose", "bg": "cream", "eye": "gray", "face": "neutral"},
  {"id": "avatar_252", "gender": "m", "style": "pixie", "hair": "platinum", "skin": "tan", "accessory": "beret", "outfit": "leaf", "bg": "mint", "eye": "green", "face": "neutral"},
  {"id": "avatar_253", "gender": "m", "style": "lowpony", "hair": "teal", "skin": "rich", "accessory": "stars", "outfit": "leaf", "bg": "mint", "eye": "brown", "face": "smile"},
  {"id": "avatar_254", "gender": "m", "style": "bun", "hair": "darkbrown", "skin": "brown", "accessory": "bow", "outfit": "grape", "bg": "peach", "eye": "blue", "face": "open"},
  {"id": "avatar_255", "gender": "f", "style": "lowpony", "hair": "brown", "skin": "fair", "accessory": "bow", "outfit": "mustard", "bg": "sky", "eye": "green", "face": "open"},
  {"id": "avatar_256", "gender": "f", "style": "sidepart", "hair": "brown", "skin": "deep", "accessory": "headphones", "outfit": "mustard", "bg": "mint", "eye": "green", "face": "neutral"},
  {"id": "avatar_257", "gender": "m", "style": "afro", "hair": "teal", "skin": "fair", "accessory": "stars", "outfit": "navy", "bg": "mint", "eye": "green", "face": "smile"},
  {"id": "avatar_258", "gender": "f", "style": "afro", "hair": "brown", "skin": "brown", "accessory": "none", "outfit": "rose", "bg": "sky", "eye": "hazel", "face": "smile"},
  {"id": "avatar_259", "gender": "m", "style": "wavy", "hair": "black", "skin": "light", "accessory": "none", "outfit": "denim", "bg": "sky", "eye": "hazel", "face": "smile"},
  {"id": "avatar_260", "gender": "m", "style": "braids", "hair": "lavender", "skin": "light", "accessory": "beanie", "outfit": "denim", "bg": "peach", "eye": "green", "face": "freckles"},
  {"id": "avatar_261", "gender": "f", "style": "sidepart", "hair": "blonde", "skin": "fair", "accessory": "beret", "outfit": "rose", "bg": "cream", "eye": "blue", "face": "freckles"},
  {"id": "avatar_262", "gender": "f", "style": "long", "hair": "black", "skin": "brown", "accessory": "bow", "outfit": "mustard", "bg": "cream", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_263", "gender": "m", "style": "long", "hair": "darkbrown", "skin": "tan", "accessory": "beanie", "outfit": "rose", "bg": "cream", "eye": "hazel", "face": "smile"},
  {"id": "avatar_264", "gender": "f", "style": "lowpony", "hair": "pink", "skin": "tan", "accessory": "beret", "outfit": "coral", "bg": "cream", "eye": "green", "face": "open"},
  {"id": "avatar_265", "gender": "m", "style": "ponytail", "hair": "auburn", "skin": "porcelain", "accessory": "bow", "outfit": "mustard", "bg": "mint", "eye": "blue", "face": "smile"},
  {"id": "avatar_266", "gender": "m", "style": "braids", "hair": "platinum", "skin": "light", "accessory": "beret", "outfit": "navy", "bg": "mint", "eye": "gray", "face": "open"},
  {"id": "avatar_267", "gender": "f", "style": "long", "hair": "auburn", "skin": "deep", "accessory": "none", "outfit": "grape", "bg": "mint", "eye": "hazel", "face": "open"},
  {"id": "avatar_268", "gender": "m", "style": "afro", "hair": "black", "skin": "fair", "accessory": "glasses_round", "outfit": "navy", "bg": "cream", "eye": "gray", "face": "smile"},
  {"id": "avatar_269", "gender": "m", "style": "lowpony", "hair": "pink", "skin": "deep", "accessory": "stars", "outfit": "coral", "bg": "mint", "eye": "green", "face": "open"},
  {"id": "avatar_270", "gender": "m", "style": "bob", "hair": "platinum", "skin": "olive", "accessory": "stars", "outfit": "teal", "bg": "peach", "eye": "blue", "face": "freckles"},
  {"id": "avatar_271", "gender": "f", "style": "long", "hair": "blonde", "skin": "brown", "accessory": "beret", "outfit": "grape", "bg": "cream", "eye": "hazel", "face": "open"},
  {"id": "avatar_272", "gender": "m", "style": "wavy", "hair": "lavender", "skin": "porcelain", "accessory": "headphones", "outfit": "coral", "bg": "mint", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_273", "gender": "f", "style": "ponytail", "hair": "ginger", "skin": "light", "accessory": "none", "outfit": "leaf", "bg": "sky", "eye": "blue", "face": "open"},
  {"id": "avatar_274", "gender": "f", "style": "long", "hair": "pink", "skin": "porcelain", "accessory": "bow", "outfit": "coral", "bg": "peach", "eye": "green", "face": "freckles"},
  {"id": "avatar_275", "gender": "m", "style": "crop", "hair": "brown", "skin": "olive", "accessory": "cap", "outfit": "teal", "bg": "cream", "eye": "blue", "face": "smile"},
  {"id": "avatar_276", "gender": "f", "style": "crop", "hair": "auburn", "skin": "deep", "accessory": "none", "outfit": "denim", "bg": "mint", "eye": "green", "face": "smile"},
  {"id": "avatar_277", "gender": "m", "style": "bob", "hair": "teal", "skin": "porcelain", "accessory": "cap", "outfit": "grape", "bg": "peach", "eye": "gray", "face": "neutral"},
  {"id": "avatar_278", "gender": "m", "style": "long", "hair": "pink", "skin": "light", "accessory": "beret", "outfit": "coral", "bg": "sky", "eye": "brown", "face": "freckles"},
  {"id": "avatar_279", "gender": "f", "style": "bob", "hair": "blonde", "skin": "fair", "accessory": "glasses_square", "outfit": "leaf", "bg": "sky", "eye": "hazel", "face": "neutral"},
  {"id": "avatar_280", "gender": "f", "style": "long", "hair": "lavender", "skin": "deep", "accessory": "beret", "outfit": "navy", "bg": "cream", "eye": "brown", "face": "smile"},
  {"id": "avatar_281", "gender": "f", "style": "sidepart", "hair": "darkbrown", "skin": "olive", "accessory": "cap", "outfit": "mustard", "bg": "peach", "eye": "hazel", "face": "smile"},
  {"id": "avatar_282", "gender": "m", "style": "braids", "hair": "auburn", "skin": "fair", "accessory": "cap", "outfit": "grape", "bg": "peach", "eye": "blue", "face": "open"},
  {"id": "avatar_283", "gender": "m", "style": "bun", "hair": "ginger", "skin": "fair", "accessory": "flower", "outfit": "mustard", "bg": "mint", "eye": "green", "face": "smile"},
  {"id": "avatar_284", "gender": "f", "style": "sidepart", "hair": "darkbrown", "skin": "light", "accessory": "headphones", "outfit": "denim", "bg": "cream", "eye": "blue", "face": "open"},
  {"id": "avatar_285", "gender": "m", "style": "braids", "hair": "lavender", "skin": "light", "accessory": "beret", "outfit": "coral", "bg": "peach", "eye": "hazel", "face": "smile"},
  {"id": "avatar_286", "gender": "f", "style": "ponytail", "hair": "ginger", "skin": "rich", "accessory": "glasses_round", "outfit": "coral", "bg": "peach", "eye": "green", "face": "open"},
  {"id": "avatar_287", "gender": "f", "style": "bob", "hair": "darkbrown", "skin": "olive", "accessory": "beret", "outfit": "teal", "bg": "cream", "eye": "blue", "face": "freckles"},
  {"id": "avatar_288", "gender": "m", "style": "braids", "hair": "black", "skin": "tan", "accessory": "beret", "outfit": "teal", "bg": "sky", "eye": "brown", "face": "smile"},
  {"id": "avatar_289", "gender": "f", "style": "bun", "hair": "darkbrown", "skin": "porcelain", "accessory": "bow", "outfit": "rose", "bg": "cream", "eye": "brown", "face": "smile"},
  {"id": "avatar_290", "gender": "m", "style": "lowpony", "hair": "pink", "skin": "brown", "accessory": "bow", "outfit": "navy", "bg": "cream", "eye": "blue", "face": "freckles"},
  {"id": "avatar_291", "gender": "f", "style": "wavy", "hair": "blonde", "skin": "olive", "accessory": "cap", "outfit": "rose", "bg": "mint", "eye": "gray", "face": "smile"},
  {"id": "avatar_292", "gender": "m", "style": "wavy", "hair": "platinum", "skin": "brown", "accessory": "stars", "outfit": "mustard", "bg": "mint", "eye": "blue", "face": "smile"},
  {"id": "avatar_293", "gender": "f", "style": "crop", "hair": "pink", "skin": "porcelain", "accessory": "beanie", "outfit": "navy", "bg": "cream", "eye": "hazel", "face": "freckles"},
  {"id": "avatar_294", "gender": "f", "style": "lowpony", "hair": "platinum", "skin": "rich", "accessory": "glasses_round", "outfit": "denim", "bg": "sky", "eye": "brown", "face": "open"},
  {"id": "avatar_295", "gender": "m", "style": "crop", "hair": "ginger", "skin": "fair", "accessory": "bow", "outfit": "mustard", "bg": "mint", "eye": "brown", "face": "open"},
  {"id": "avatar_296", "gender": "m", "style": "braids", "hair": "black", "skin": "olive", "accessory": "beret", "outfit": "denim", "bg": "cream", "eye": "hazel", "face": "smile"},
  {"id": "avatar_297", "gender": "f", "style": "long", "hair": "black", "skin": "porcelain", "accessory": "cap", "outfit": "navy", "bg": "peach", "eye": "blue", "face": "freckles"},
  {"id": "avatar_298", "gender": "f", "style": "wavy", "hair": "pink", "skin": "tan", "accessory": "beanie", "outfit": "grape", "bg": "peach", "eye": "green", "face": "smile"},
  {"id": "avatar_299", "gender": "m", "style": "bun", "hair": "brown", "skin": "deep", "accessory": "none", "outfit": "denim", "bg": "peach", "eye": "brown", "face": "freckles"},
  {"id": "avatar_300", "gender": "f", "style": "lowpony", "hair": "ginger", "skin": "olive", "accessory": "beanie", "outfit": "teal", "bg": "peach", "eye": "brown", "face": "open"}
]

const LEGACY := [
  {"id": "girl", "gender": "f", "style": "klassisch", "hair": "brown", "skin": "fair", "accessory": "none", "outfit": "coral", "bg": "sky", "eye": "brown", "face": "smile", "legacy_label": "Mädchen"},
  {"id": "boy", "gender": "m", "style": "klassisch", "hair": "black", "skin": "fair", "accessory": "none", "outfit": "teal", "bg": "sky", "eye": "brown", "face": "smile", "legacy_label": "Junge"},
  {"id": "neutral", "gender": "n", "style": "klassisch", "hair": "brown", "skin": "light", "accessory": "none", "outfit": "leaf", "bg": "sky", "eye": "brown", "face": "smile", "legacy_label": "Neutral"}
]

static func is_valid_id(avatar_id: String) -> bool:
	if not avatar_id.begins_with("avatar_"):
		return false
	var number := avatar_id.substr(7)
	return number.length() == 3 and number.is_valid_int() and int(number) >= 1 and int(number) <= 300


static func find(avatar_id: String) -> Dictionary:
	for entry in ENTRIES:
		if str(entry["id"]) == avatar_id:
			return entry
	for entry in LEGACY:
		if str(entry["id"]) == avatar_id:
			return entry
	return {}


static func path_for(avatar_id: String) -> String:
	if is_valid_id(avatar_id):
		return AVATAR_DIR + avatar_id + ".png"
	for entry in LEGACY:
		if str(entry["id"]) == avatar_id:
			return "res://assets/ui/profile/avatar_%s.png" % avatar_id
	return "res://assets/ui/profile/avatar_girl.png"


static func label(entry: Dictionary, field: String) -> String:
	if field == "style":
		return str(STYLE_LABELS.get(entry.get("style", ""), entry.get("style", "")))
	if field == "accessory":
		return str(ACCESSORY_LABELS.get(entry.get("accessory", ""), entry.get("accessory", "")))
	if field == "skin":
		return str(SKIN_LABELS.get(entry.get("skin", ""), entry.get("skin", "")))
	if field == "hair":
		return str(HAIR_LABELS.get(entry.get("hair", ""), entry.get("hair", "")))
	if field == "outfit":
		return str(OUTFIT_LABELS.get(entry.get("outfit", ""), entry.get("outfit", "")))
	if field == "bg":
		return str(BACKGROUND_LABELS.get(entry.get("bg", ""), entry.get("bg", "")))
	if field == "eye":
		return str(EYE_LABELS.get(entry.get("eye", ""), entry.get("eye", "")))
	if field == "face":
		return str(FACE_LABELS.get(entry.get("face", ""), entry.get("face", "")))
	if field == "gender":
		return str(GENDER_LABELS.get(entry.get("gender", ""), entry.get("gender", "")))
	return ""


static func title(entry: Dictionary) -> String:
	if entry.has("legacy_label"):
		return "Klassisch · " + str(entry["legacy_label"])
	return "#%s · %s · %s" % [str(entry.get("id", "")).trim_prefix("avatar_"), label(entry, "style"), label(entry, "accessory")]


static func search_text(entry: Dictionary) -> String:
	var parts := PackedStringArray([
		str(entry.get("id", "")),
		label(entry, "gender"), label(entry, "style"), label(entry, "accessory"),
		label(entry, "skin"), label(entry, "hair"), label(entry, "outfit"),
		label(entry, "eye"), label(entry, "face"), label(entry, "bg"),
	])
	if entry.has("legacy_label"):
		parts.append(str(entry["legacy_label"]))
		parts.append("klassisch")
	return " ".join(parts).to_lower()
