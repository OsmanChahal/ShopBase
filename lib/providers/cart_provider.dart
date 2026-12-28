import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../utils/cash_payment.dart';
import 'auth_provider.dart';
import '../utils/app_error.dart';

/// Manages the shopping cart state.
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  /// Add a product to the cart, or increment its quantity if already present.
  /// Throws if adding would exceed available stock.
  void addToCart(Product product) {
    final existingIndex = state.indexWhere((c) => c.productId == product.id);

    if (existingIndex >= 0) {
      final existing = state[existingIndex];
      if (existing.quantity >= product.quantity) {
        throw AppError((l) => l.errorOnlyLeftInStock(product.quantity));
      }
      final updated = existing.copyWith(
        quantity: existing.quantity + 1,
        availableStock: product.quantity,
      );
      state = [
        ...state.sublist(0, existingIndex),
        updated,
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      if (product.quantity <= 0) {
        throw AppError((l) => l.errorOutOfStock(product.name));
      }
      state = [...state, CartItem.fromProduct(product)];
    }
  }

  /// Remove a product entirely from the cart.
  void removeFromCart(String productId) {
    state = state.where((c) => c.productId != productId).toList();
  }

  /// Increment quantity by 1, respecting stock limit.
  void incrementQuantity(String productId) {
    state = state.map((c) {
      if (c.productId == productId) {
        if (c.quantity >= c.availableStock) {
          throw AppError((l) => l.errorOnlyLeftInStock(c.availableStock));
        }
        return c.copyWith(quantity: c.quantity + 1);
      }
      return c;
    }).toList();
  }

  /// Decrement quantity by 1; removes the item if quantity reaches 0.
  void decrementQuantity(String productId) {
    final updated = <CartItem>[];
    for (final c in state) {
      if (c.productId == productId) {
        if (c.quantity > 1) {
          updated.add(c.copyWith(quantity: c.quantity - 1));
        }
        // If quantity would be 0, skip it (remove from cart)
      } else {
        updated.add(c);
      }
    }
    state = updated;
  }

  /// Set a custom/override price for an item.
  /// Pass null to clear the override and revert to the original price.
  void setOverridePrice(String productId, double? price) {
    state = state.map((c) {
      if (c.productId == productId) {
        return c.copyWith(overridePrice: () => price);
      }
      return c;
    }).toList();
  }

  /// Update the available stock for a specific cart item (used during checkout validation).
  void updateAvailableStock(String productId, int newStock) {
    state = state.map((c) {
      if (c.productId == productId) {
        return c.copyWith(availableStock: newStock);
      }
      return c;
    }).toList();
  }

  /// Clear the entire cart.
  void clear() {
    state = [];
  }
}

/// The cart state provider.
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

/// Total USD amount of all items in the cart.
final cartTotalUsdProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (sum, item) => sum + item.subtotalUsd);
});

/// Total LBP amount (USD total × current exchange rate).
final cartTotalLbpProvider = Provider<double>((ref) {
  final totalUsd = ref.watch(cartTotalUsdProvider);
  final business = ref.watch(currentBusinessProvider);
  final rate = business?.currencyRate ?? 0;
  return totalUsd * rate;
});

/// Number of items in the cart (sum of quantities).
final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});

/// Currency display toggle: 'USD' or 'LBP'.
final currencyDisplayProvider = StateProvider<String>((ref) => 'USD');

/// Payment type toggle: 'cash', 'card' or 'split' (cash + card).
final paymentTypeProvider = StateProvider<String>((ref) => 'cash');

// The card part and the amount received go back to null whenever the cart
// becomes empty (Clear, location switch, finished sale), so amounts never
// carry over to the next sale.

/// Card part of a split sale, in USD; null until entered.
final cardAmountProvider = StateProvider<double?>((ref) {
  ref.listen<List<CartItem>>(cartProvider, (_, next) {
    if (next.isEmpty) ref.controller.state = null;
  });
  return null;
});

/// Notes the customer handed over; null = "Exact".
final cashTenderProvider = StateProvider<CashTender?>((ref) {
  ref.listen<List<CartItem>>(cartProvider, (_, next) {
    if (next.isEmpty) ref.controller.state = null;
  });
  return null;
});

/// Currency the change is given in. Keeps the cashier's last choice.
final changeModeProvider = StateProvider<ChangeMode>((ref) => ChangeMode.lbp);

/// Everything the cart shows about how the sale is being paid.
class CartPayment {
  final String paymentType;
  final double cashDueUsd;

  /// What is wrong with the card part of a split sale; null otherwise.
  final SplitCardError? splitError;
  final CashResult cash;
  final double rate;

  const CartPayment({
    required this.paymentType,
    required this.cashDueUsd,
    required this.splitError,
    required this.cash,
    required this.rate,
  });

  bool get canCheckout => splitError == null && !cash.isShort;
}

/// How the current cart is being paid, recomputed live from the cart, the
/// payment choices and the business's rate and LBP rounding.
final cartPaymentProvider = Provider<CartPayment>((ref) {
  final total = ref.watch(cartTotalUsdProvider);
  final type = ref.watch(paymentTypeProvider);
  final business = ref.watch(currentBusinessProvider);
  final rate = business?.currencyRate ?? 0;
  final card = ref.watch(cardAmountProvider);

  final splitError = type == 'split' ? splitCardError(card, total) : null;
  final due = cashDueUsd(
    totalUsd: total,
    paymentType: type,
    // An invalid card part counts as nothing until it's fixed.
    cardUsd: type == 'split' && splitError == null ? card! : 0,
  );
  final cash = rate <= 0
      ? CashResult(
          cashDueUsd: due,
          cashDueLbp: 0,
          receivedUsd: 0,
          receivedLbp: 0,
        )
      : computeCash(
          cashDueUsd: due,
          rate: rate,
          lbpStep: business?.lbpChangeRounding ?? 1,
          tender: ref.watch(cashTenderProvider),
          exactInLbp: ref.watch(currencyDisplayProvider) == 'LBP',
          mode: ref.watch(changeModeProvider),
        );
  return CartPayment(
    paymentType: type,
    cashDueUsd: due,
    splitError: splitError,
    cash: cash,
    rate: rate,
  );
});

/// Selected customer for linking to sale (optional).
final selectedCustomerIdProvider = StateProvider<String?>((ref) => null);
final selectedCustomerNameProvider = StateProvider<String?>((ref) => null);
