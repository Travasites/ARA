/// Cities ÀRÀ delivers to. The city sets currency, prices, payment order and
/// the delivery promise. All amounts below are PLACEHOLDERS for design and QA:
/// the business sets real prices and fees.
enum City {
  lagos('Lagos', 'Nigeria', '₦', 'Naira', '+234', '803 000 0000'),
  accra('Accra', 'Ghana', 'GH₵', 'Cedi', '+233', '24 000 0000'),
  nairobi('Nairobi', 'Kenya', 'KSh ', 'Shilling', '+254', '712 000 000');

  const City(this.label, this.country, this.symbol, this.currencyName, this.dialCode, this.phoneHint);

  final String label;
  final String country;
  final String symbol;
  final String currencyName;
  final String dialCode;
  final String phoneHint;

  String get currencyLine => '$country · ${symbol.trim()} $currencyName';
  String get deliveryPromise => this == City.lagos ? 'Same-day delivery before 2 pm' : 'Delivery in 1–2 days';
  /// Lagos delivers the same day until 2 pm, Lagos time (UTC+1, no summer time).
  static bool sameDayOpen([DateTime? now]) => (now ?? clock()).toUtc().add(const Duration(hours: 1)).hour < 14;

  /// The time now. Tests replace it so that screens don't change with the hour.
  static DateTime Function() clock = DateTime.now;

  String get productDelivery => this == City.lagos && sameDayOpen()
      ? 'Order before 2 pm for delivery today, 4–8 pm'
      : 'Order today for delivery tomorrow, 10 am – 6 pm';
  String get fastestSlot => this == City.lagos && sameDayOpen() ? 'Today, 4–8 pm' : 'Tomorrow, 10 am – 6 pm';

  /// Free delivery threshold and the fee below it.
  int get freeDeliveryOver => const {City.lagos: 100000, City.accra: 900, City.nairobi: 8500}[this]!;
  int get deliveryFee => const {City.lagos: 3500, City.accra: 35, City.nairobi: 300}[this]!;
  int get paidWrap => const {City.lagos: 3500, City.accra: 35, City.nairobi: 320}[this]!;
}

/// Bottle sizes. The 2 ml sample's price is credited to a full bottle within 30 days.
enum Volume {
  ml2('2 ml', 2),
  ml10('10 ml', 10),
  ml50('50 ml', 50),
  ml100('100 ml', 100);

  const Volume(this.label, this.ml);
  final String label;
  final int ml;

  bool get isFullBottle => ml >= 50;
}

const Map<City, Map<Volume, int>> _bottlePrices = {
  City.lagos: {Volume.ml2: 9500, Volume.ml10: 38000, Volume.ml50: 145000, Volume.ml100: 220000},
  City.accra: {Volume.ml2: 90, Volume.ml10: 350, Volume.ml50: 1350, Volume.ml100: 2050},
  City.nairobi: {Volume.ml2: 850, Volume.ml10: 3300, Volume.ml50: 12500, Volume.ml100: 19000},
};

const Map<City, int> _discoverySetPrice = {City.lagos: 48000, City.accra: 450, City.nairobi: 4200};

const discoverySetId = 'discovery-set';

/// Live prices and stock from the back end. Until they load, and in tests, the
/// design's placeholder prices above are used.
abstract final class Stock {
  static Map<String, Map<City, int>> _prices = const {};
  static Set<String>? _soldOut;

  static void set({required Map<String, Map<City, int>> prices, required Set<String> soldOut}) {
    _prices = prices;
    _soldOut = soldOut;
  }

  static void clear() {
    _prices = const {};
    _soldOut = null;
  }

  static int? price(String itemId, City city) => _prices[itemId]?[city];

  /// Null while stock is unknown.
  static bool? isSoldOut(String itemId) => _soldOut?.contains(itemId);
}

/// The price of one scent in one size. Leave out [scentId] for a "from" price.
int bottlePrice(City city, Volume volume, [String scentId = 'eko']) => Stock.price('$scentId-${volume.ml}', city) ?? _bottlePrices[city]![volume]!;
int discoverySetPrice(City city) => Stock.price(discoverySetId, city) ?? _discoverySetPrice[city]!;

/// Formats whole currency units: ₦145,000 · GH₵1,350 · KSh 12,500 · −₦9,500.
String money(int amount, City city) {
  final digits = amount.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return '${amount < 0 ? '−' : ''}${city.symbol}$out';
}
