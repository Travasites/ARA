import 'dart:ui' show Color;

import '../ui/icons/ara_icon.dart';
import 'city.dart';

/// One material in a scent's notes, with a plain description.
class ScentMaterial {
  const ScentMaterial(this.name, this.glyph, this.about);
  final String name;
  final AraGlyph glyph;
  final String about;

  /// A photo of the material, or of what an accord is built to smell like.
  String get photo => name.replaceAll(' accord', '').replaceAll(' ', '_').toLowerCase();
}

/// A sample review shown for layout. PLACEHOLDER: real reviews come only from verified buyers.
class SampleReview {
  const SampleReview({
    required this.stars,
    required this.title,
    required this.text,
    required this.where,
    required this.temp,
    required this.size,
    this.tags = const {},
  });
  final int stars;
  final String title;
  final String text;
  final String where;
  final String temp;
  final String size;
  final Set<String> tags;
}

class Scent {
  const Scent({
    required this.id,
    required this.name,
    required this.family,
    required this.concentration,
    required this.liquid,
    required this.glyph,
    required this.keyNotes,
    required this.top,
    required this.heart,
    required this.base,
    required this.wearsBest,
    required this.day,
    required this.night,
    required this.heatAdvice,
    required this.tagline,
    required this.traits,
    required this.rating,
    required this.reviewCount,
    this.designSoldOut = const {},
  });

  final String id;
  final String name;
  final String family;
  final String concentration;
  final Color liquid;
  final AraGlyph glyph;
  final String keyNotes;
  final List<ScentMaterial> top;
  final List<ScentMaterial> heart;
  final List<ScentMaterial> base;
  final String wearsBest;

  /// Heat guide, 1–5.
  final int day;
  final int night;
  final String heatAdvice;
  final String tagline;

  /// Used by the Scent Finder and filters: families, moments, sweetness, strength.
  final Set<String> traits;

  /// PLACEHOLDER ratings for layout.
  final double rating;
  final int reviewCount;

  /// Sold-out sizes in the design, used until live stock loads.
  final Set<String> designSoldOut;

  /// Sizes currently out of stock (for restock alerts).
  Set<String> get soldOut => {
        for (final v in Volume.values)
          if (Stock.isSoldOut('$id-${v.ml}') ?? designSoldOut.contains(v.label)) v.label,
      };

  String notesFor(int layer) => [top, heart, base][layer].map((m) => m.name).join(', ');
}

const _pepper = ScentMaterial('Alligator pepper', AraGlyph.flame,
    'Peppery, citrus-bright seeds of the grains-of-paradise plant, long used in West African cooking.');
const _orange = ScentMaterial('Bitter orange', AraGlyph.drop, 'Sharp, juicy peel that lifts the opening in the heat.');
const _incense = ScentMaterial('Incense', AraGlyph.amber, 'Dry, glowing resin that gives the scent its evening warmth.');
const _cedar = ScentMaterial('Cedar', AraGlyph.leaf, 'Clean, pencil-shaving wood that keeps the heart from getting heavy.');
const _vetiver = ScentMaterial('Vetiver', AraGlyph.leaf, 'Earthy, smoky root that stays close to the skin.');
const _oud = ScentMaterial('Oud accord', AraGlyph.flame, 'A dark, leathery wood accord built for depth and lasting power.');

const List<Scent> catalog = [
  Scent(
    id: 'eko',
    name: 'Èkó Dusk',
    family: 'Spicy woody',
    concentration: 'Extrait de parfum',
    liquid: Color(0xFFC07A3A),
    glyph: AraGlyph.flame,
    keyNotes: 'Alligator pepper · bitter orange · vetiver · oud',
    top: [_pepper, _orange],
    heart: [_incense, _cedar],
    base: [_vetiver, _oud],
    wearsBest: 'Evenings, air-con',
    day: 2,
    night: 5,
    heatAdvice: 'Rich and warm: one spray in air-con, two for evenings out. Heat makes it project more, so go lighter outdoors. Store below 25°C.',
    tagline: 'Alligator pepper and oud for the hour the city lights up.',
    traits: {'woody', 'spicy', 'night', 'office', 'rich', 'strong'},
    rating: 4.8,
    reviewCount: 126,
  ),
  Scent(
    id: 'zobo',
    name: 'Zobo Silk',
    family: 'Floral musk',
    concentration: 'Eau de parfum',
    liquid: Color(0xFF9C2C4C),
    glyph: AraGlyph.flower,
    keyNotes: 'Hibiscus · pink pepper · white musk',
    top: [
      ScentMaterial('Pink pepper', AraGlyph.flame, 'A rosy, sparkling spice: the first thing you notice.'),
      ScentMaterial('Hibiscus', AraGlyph.flower, 'Tart and cooling, inspired by the chilled zobo sold across Lagos.'),
    ],
    heart: [
      ScentMaterial('Rose accord', AraGlyph.flower, 'Soft petals that keep the hibiscus from turning sharp.'),
      ScentMaterial('Red fruit', AraGlyph.drop, 'A juicy accord that echoes the drink.'),
    ],
    base: [
      ScentMaterial('White musk', AraGlyph.seal, 'Clean and close to the skin in humid air.'),
      _cedar,
    ],
    wearsBest: 'Day heat',
    day: 4,
    night: 3,
    heatAdvice: 'Light at first spray and still soft by late afternoon. Two sprays on pulse points; layer over Kola Velvet for evenings.',
    tagline: 'Tart hibiscus and soft musk for bright afternoons.',
    traits: {'floral', 'day', 'office', 'little', 'moderate'},
    rating: 4.7,
    reviewCount: 94,
  ),
  Scent(
    id: 'harbour',
    name: 'Harbour Salt',
    family: 'Fresh aquatic',
    concentration: 'Eau de parfum',
    liquid: Color(0xFF7FA9A6),
    glyph: AraGlyph.drop,
    keyNotes: 'Sea salt · neroli · cedar',
    top: [
      ScentMaterial('Sea salt', AraGlyph.drop, 'A mineral, skin-after-the-beach note.'),
      ScentMaterial('Neroli', AraGlyph.flower, 'Bitter-orange blossom: bright, green and clean.'),
    ],
    heart: [
      ScentMaterial('Mineral accord', AraGlyph.drop, 'Wet stone and spray, cool in the midday sun.'),
      ScentMaterial('Fig leaf', AraGlyph.leaf, 'Green and milky, it keeps the freshness soft.'),
    ],
    base: [_cedar, ScentMaterial('Ambrette', AraGlyph.seal, 'A plant musk from hibiscus seeds, warm and natural.')],
    wearsBest: 'Midday heat',
    day: 5,
    night: 2,
    heatAdvice: 'Built for 30°C and up: spray generously, it stays crisp. Reapply after four hours outdoors. Store below 25°C.',
    tagline: 'Sea salt and neroli that stay crisp in the midday sun.',
    traits: {'fresh', 'day', 'office', 'not', 'soft', 'moderate'},
    rating: 4.8,
    reviewCount: 112,
  ),
  Scent(
    id: 'rain',
    name: 'Nairobi Rain',
    family: 'Green tea',
    concentration: 'Eau de parfum',
    liquid: Color(0xFF76834F),
    glyph: AraGlyph.rain,
    keyNotes: 'Kenyan black tea · petrichor · frankincense',
    top: [
      ScentMaterial('Kenyan black tea', AraGlyph.leaf, 'Brisk, slightly smoky leaves.'),
      ScentMaterial('Bergamot', AraGlyph.drop, 'A citrus lift that makes the tea sparkle.'),
    ],
    heart: [
      ScentMaterial('Petrichor accord', AraGlyph.rain, 'The smell of first rain on dry earth.'),
      ScentMaterial('Violet leaf', AraGlyph.leaf, 'Green and watery, like crushed stems.'),
    ],
    base: [
      ScentMaterial('Frankincense', AraGlyph.amber, 'Clear, lemony resin with a quiet glow.'),
      _vetiver,
    ],
    wearsBest: 'Rainy season',
    day: 4,
    night: 3,
    heatAdvice: 'Calm and office-safe. Two sprays last through a working day in air-con; a little more on humid, rainy days.',
    tagline: 'Black tea and first rain for cool, humid days.',
    traits: {'green', 'fresh', 'office', 'rain', 'not', 'soft'},
    rating: 4.6,
    reviewCount: 71,
  ),
  Scent(
    id: 'kola',
    name: 'Kola Velvet',
    family: 'Amber gourmand',
    concentration: 'Extrait de parfum',
    liquid: Color(0xFF6E3F24),
    glyph: AraGlyph.amber,
    keyNotes: 'Kola nut · Ghanaian cocoa · tonka · amber',
    top: [
      ScentMaterial('Kola nut', AraGlyph.amber, 'Bitter, earthy and faintly spiced.'),
      ScentMaterial('Cardamom', AraGlyph.flame, 'Fresh, cooling spice that opens the warmth.'),
    ],
    heart: [
      ScentMaterial('Ghanaian cocoa', AraGlyph.amber, 'Dark, dry cocoa rather than sweet chocolate.'),
      ScentMaterial('Tonka', AraGlyph.amber, 'Almond and hay with a soft vanilla edge.'),
    ],
    base: [
      ScentMaterial('Amber', AraGlyph.amber, 'A warm resin accord that glows on skin.'),
      ScentMaterial('Benzoin', AraGlyph.amber, 'Balsamic and smooth, it holds everything together.'),
    ],
    wearsBest: 'Nights out',
    day: 2,
    night: 5,
    heatAdvice: 'Rich and sweet: one spray outdoors, two at night. Best after sunset or in air-con.',
    tagline: 'Kola and cocoa for long nights out.',
    traits: {'amber', 'sweet', 'rich', 'night', 'strong'},
    rating: 4.7,
    reviewCount: 88,
  ),
  Scent(
    id: 'shea',
    name: 'Shea Bloom',
    family: 'White floral',
    concentration: 'Eau de parfum',
    liquid: Color(0xFFE3D2AE),
    glyph: AraGlyph.flower,
    keyNotes: 'Shea flower · tuberose · sandalwood',
    top: [
      ScentMaterial('Pear', AraGlyph.drop, 'Crisp and juicy, it brightens the flowers.'),
      ScentMaterial('Shea flower accord', AraGlyph.flower, 'Creamy and soft, like warm skin.'),
    ],
    heart: [
      ScentMaterial('Tuberose', AraGlyph.flower, 'Lush, creamy white flower.'),
      ScentMaterial('Jasmine', AraGlyph.flower, 'Sunny and full, a wedding classic.'),
    ],
    base: [
      ScentMaterial('Sandalwood', AraGlyph.leaf, 'Milky, smooth wood.'),
      ScentMaterial('Musk', AraGlyph.seal, 'Soft and clean, close to the skin.'),
    ],
    wearsBest: 'Weddings, day',
    day: 4,
    night: 4,
    heatAdvice: 'Creamy and radiant: two sprays for daytime events, one for the office. Store below 25°C.',
    tagline: 'Creamy shea flower and tuberose for celebrations.',
    traits: {'floral', 'day', 'night', 'little', 'moderate'},
    rating: 4.7,
    reviewCount: 63,
    designSoldOut: {'100 ml'},
  ),
];

Scent scentById(String id) => catalog.firstWhere((s) => s.id == id, orElse: () => catalog.first);

/// Families used by Shop chips and Filters.
const shopFamilies = <String, Set<String>>{
  'All': {},
  'Fresh': {'fresh'},
  'Floral': {'floral'},
  'Woody': {'woody'},
  'Amber': {'amber'},
  'Green': {'green'},
};

const Map<String, List<SampleReview>> sampleReviews = {
  'eko': [
    SampleReview(
      stars: 5,
      title: 'Still there after a long evening',
      text: 'Two sprays before dinner on the island and I could still smell it on my wrist the next morning. Soft in the car, warm outside.',
      where: 'Lekki, Lagos',
      temp: '33°C',
      size: '50 ml',
      tags: {'Lasts in heat', 'Evening', 'Compliments'},
    ),
    SampleReview(
      stars: 5,
      title: 'Started with the sample',
      text: 'Wore the 2 ml for a week before buying. Spicy at first, then smooth and woody. The credit came off the bottle at checkout.',
      where: 'East Legon, Accra',
      temp: '30°C',
      size: '2 ml → 50 ml',
      tags: {'Lasts in heat', 'Compliments'},
    ),
    SampleReview(
      stars: 4,
      title: 'Beautiful, but go light in the office',
      text: 'It is strong in air-con, so one spray is enough for work. Perfect for evenings.',
      where: 'Westlands, Nairobi',
      temp: '24°C',
      size: '10 ml',
      tags: {'Office-safe', 'Evening'},
    ),
  ],
  'zobo': [
    SampleReview(
      stars: 5,
      title: 'Bright like the drink',
      text: 'Tart and cool on a hot afternoon, then it turns into soft rose. My sister asked for it before I had left the house.',
      where: 'Surulere, Lagos',
      temp: '32°C',
      size: '50 ml',
      tags: {'Compliments', 'Lasts in heat'},
    ),
    SampleReview(
      stars: 5,
      title: 'My office scent now',
      text: 'Light enough for a shared office and never sweet. I spray again after lunch.',
      where: 'Osu, Accra',
      temp: '30°C',
      size: '10 ml',
      tags: {'Office-safe'},
    ),
    SampleReview(
      stars: 4,
      title: 'Lovely, a little quiet at night',
      text: 'Perfect by day. For dinner I layer it over Kola Velvet, and it lasts until I am home.',
      where: 'Kilimani, Nairobi',
      temp: '23°C',
      size: '2 ml → 50 ml',
      tags: {'Evening', 'Compliments'},
    ),
  ],
  'harbour': [
    SampleReview(
      stars: 5,
      title: 'Like the beach after work',
      text: 'Salt and orange blossom, very clean. It did not turn sour in the heat, which is what I worry about.',
      where: 'Victoria Island, Lagos',
      temp: '33°C',
      size: '100 ml',
      tags: {'Lasts in heat', 'Compliments'},
    ),
    SampleReview(
      stars: 5,
      title: 'Easy to wear every day',
      text: 'Nobody in the office minds it, and I still notice it at four.',
      where: 'Airport Residential, Accra',
      temp: '31°C',
      size: '50 ml',
      tags: {'Office-safe', 'Lasts in heat'},
    ),
    SampleReview(
      stars: 4,
      title: 'Fresh, not long',
      text: 'Beautiful for the morning. I carry the 10 ml to refresh it in the evening.',
      where: 'Nyali, Mombasa',
      temp: '29°C',
      size: '10 ml',
      tags: {'Evening'},
    ),
  ],
  'rain': [
    SampleReview(
      stars: 5,
      title: 'Smells like June in Nairobi',
      text: 'Wet earth first, then black tea. It reminded my mother of her garden.',
      where: 'Karen, Nairobi',
      temp: '19°C',
      size: '50 ml',
      tags: {'Compliments'},
    ),
    SampleReview(
      stars: 5,
      title: 'Calm enough for meetings',
      text: 'Green and quiet. It stays close, so it is safe for long days indoors.',
      where: 'Westlands, Nairobi',
      temp: '22°C',
      size: '10 ml',
      tags: {'Office-safe'},
    ),
    SampleReview(
      stars: 4,
      title: 'Best in the rainy season',
      text: 'On very hot days it fades by mid-afternoon. When it rains it is perfect.',
      where: 'Yaba, Lagos',
      temp: '27°C',
      size: '2 ml',
      tags: {'Evening'},
    ),
  ],
  'kola': [
    SampleReview(
      stars: 5,
      title: 'Warm without being sugary',
      text: 'Real cocoa, dry and dark, with a little spice. I wore it to a wedding and people kept asking.',
      where: 'Kumasi, Ghana',
      temp: '28°C',
      size: '50 ml',
      tags: {'Compliments', 'Evening'},
    ),
    SampleReview(
      stars: 5,
      title: 'For nights out',
      text: 'One spray is plenty. It was still on my jacket two days later.',
      where: 'Ikeja, Lagos',
      temp: '29°C',
      size: '100 ml',
      tags: {'Evening'},
    ),
    SampleReview(
      stars: 4,
      title: 'Too rich for noon',
      text: 'I keep it for after sunset and air-con rooms. There it is wonderful.',
      where: 'Cantonments, Accra',
      temp: '31°C',
      size: '10 ml',
      tags: {'Evening', 'Office-safe'},
    ),
  ],
  'shea': [
    SampleReview(
      stars: 5,
      title: 'My wedding scent',
      text: 'Creamy white flowers that did not get heavy, even in the church. It lasted through the reception.',
      where: 'Ibadan, Oyo',
      temp: '30°C',
      size: '50 ml',
      tags: {'Compliments', 'Lasts in heat'},
    ),
    SampleReview(
      stars: 5,
      title: 'Soft and grown-up',
      text: 'Pear at the start, then warm skin. I get compliments every time.',
      where: 'Lavington, Nairobi',
      temp: '24°C',
      size: '2 ml → 50 ml',
      tags: {'Compliments'},
    ),
    SampleReview(
      stars: 4,
      title: 'Gentle in the office',
      text: 'One spray for work, two for dinner. I would like it a little stronger.',
      where: 'East Legon, Accra',
      temp: '31°C',
      size: '10 ml',
      tags: {'Office-safe', 'Evening'},
    ),
  ],
};
