import '../data/city.dart';
import '../state/models.dart';

/// Everything the app needs from the back end. Screens never use these directly:
/// they talk to `AppState` (customers) or `BusinessDesk` (the owner), which do.
class AraServices {
  const AraServices({required this.auth, required this.catalogue, required this.orders, required this.business, this.demo});
  final AuthService auth;
  final CatalogueService catalogue;
  final OrderService orders;
  final BusinessService business;

  /// Shared accounts for visitors, or null if there are none.
  final DemoLogin? demo;
}

/// The shared demo accounts. Their password is public on purpose.
class DemoLogin {
  const DemoLogin({required this.customerEmail, required this.ownerEmail, required this.password});
  final String customerEmail;
  final String ownerEmail;
  final String password;
}

enum AraProblem {
  offline("You're offline. Check your connection and try again."),
  wrongPassword("That email and password don't match. Check them and try again."),
  emailTaken('There is already an account with that email. Sign in instead.'),
  weakPassword('Choose a longer password: at least 8 characters.'),
  badEmail('Enter an email address like you@example.com.'),
  confirmEmail('Open the link we emailed you first, then sign in.'),
  tooMany('Too many tries. Wait a few minutes, then try again.'),
  priceChanged('A price has changed. Check your new total, then pay.'),
  soldOut('Something in your bag has just sold out. Remove it to carry on.'),
  addressNeeded('Add a delivery address first.'),
  demoLocked("The demo account is shared, so this can't be changed. Create your own account to try it."),
  signedOut('Sign in to carry on.'),
  statusMoved('This order has already moved on. The list is now up to date.'),
  cannotReturn("This order can't be returned."),
  other('Something went wrong on our side. Please try again.');

  const AraProblem(this.message);
  final String message;
}

class AraFailure implements Exception {
  const AraFailure(this.problem);
  final AraProblem problem;
  String get message => problem.message;

  @override
  String toString() => 'AraFailure(${problem.name})';
}

abstract interface class AuthService {
  /// The person signed in on this device, or null.
  Future<Account?> load();

  /// Fires when someone signs in or out, or the session ends.
  Stream<bool> get signedInChanges;
  Future<void> signIn(String email, String password);

  /// True if the person is signed in now; false if they must confirm their email first.
  Future<bool> signUp({required String name, required String email, required String password});
  Future<void> signOut();
  Future<void> saveDetails({required String phone, required String address, required String landmark});
  Future<void> deleteAccount();
}

abstract interface class CatalogueService {
  /// Prices and availability for every bottle size, and the discovery set.
  Future<List<StockItem>> load();
}

abstract interface class OrderService {
  Future<List<Order>> mine();
  Future<List<SampleCredit>> credits();

  /// Returns the new order's row id. Safe to retry with the same draft.
  Future<String> place(OrderDraft draft);
  Future<void> requestReturn(String rowId, String reason);

  /// Fires when one of the person's orders may have changed.
  Stream<void> changes();
}

abstract interface class BusinessService {
  Future<List<Order>> all();
  Future<void> moveTo(String rowId, OrderStage stage);
  Stream<void> changes();
}

class Account {
  const Account({required this.id, required this.name, required this.phone, required this.address, required this.landmark, required this.isOwner, required this.isDemo});
  final String id;
  final String name;
  final String phone;
  final String address;
  final String landmark;
  final bool isOwner;
  final bool isDemo;

  Account withDetails({required String phone, required String address, required String landmark}) =>
      Account(id: id, name: name, phone: phone, address: address, landmark: landmark, isOwner: isOwner, isDemo: isDemo);
}

class StockItem {
  const StockItem({required this.id, required this.prices, required this.available});
  final String id;
  final Map<City, int> prices;
  final bool available;
}

/// An order on its way to the server. [expectedTotal] is what the customer saw:
/// the server works out its own total and refuses if they differ.
class OrderDraft {
  const OrderDraft({
    required this.clientRef,
    required this.city,
    required this.lines,
    required this.slot,
    required this.address,
    required this.landmark,
    required this.riderNote,
    required this.gift,
    required this.payment,
    required this.expectedTotal,
  });
  final String clientRef;
  final City city;
  final List<BagLine> lines;
  final DeliverySlot slot;
  final String address;
  final String landmark;
  final String riderNote;
  final GiftOptions? gift;
  final String payment;
  final int expectedTotal;
}
