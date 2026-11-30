import 'package:bookia/features/book_details/data/models/book_details_models.dart';
import 'package:bookia/features/book_details/presentation/cubit/book_details_cubit.dart';
import 'package:bookia/features/book_details/presentation/ui/book_details_screen.dart';
import 'package:bookia/features/cart/data/model/cart_response.dart';
import 'package:bookia/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:bookia/features/cart/presentation/ui/cart_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestCartCubit extends CartCubit {
  _TestCartCubit(CartState initialState) {
    emit(initialState);
  }

  @override
  Future<void> getCartData({bool showLoading = true}) async {}
}

class _TestBookDetailsCubit extends BookDetailsCubit {
  int? addedProductId;
  int? addedQuantity;

  _TestBookDetailsCubit(BookDetailsState initialState) {
    emit(initialState);
  }

  @override
  Future<void> getDetails(int id) async {}

  @override
  Future<void> addToCart({required int productId, int quantity = 1}) async {
    addedProductId = productId;
    addedQuantity = quantity;
    emit(AddBookToCartLoading());
    emit(
      AddBookToCartSuccess(
        "Added $quantity ${quantity > 1 ? 'copies' : 'copy'} to your Cart!",
      ),
    );
  }
}

Widget _wrapCartScreen(CartCubit cubit) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => MaterialApp(
      home: Scaffold(
        body: BlocProvider<CartCubit>.value(
          value: cubit,
          child: const CartScreen(),
        ),
      ),
    ),
  );
}

void main() {
  group('CartResponse model parsing', () {
    test('parses valid API payload with string and numeric prices', () {
      final json = {
        'data': {
          'id': 12,
          'user': {'user_id': 7, 'user_name': 'Youssef'},
          'total': '450.50',
          'cart_items': [
            {
              'item_id': 101,
              'item_product_id': 55,
              'item_product_name': 'Clean Code',
              'item_product_image': '',
              'item_product_price': '250.00',
              'item_product_discount': 10,
              'item_product_price_after_discount': 225.25,
              'item_product_stock': 4,
              'item_quantity': 2,
              'item_total': 450.5,
            },
          ],
        },
        'message': 'Success',
        'error': [],
        'status': 200,
      };

      final response = CartResponse.fromJson(json);

      expect(response.status, 200);
      expect(response.data, isNotNull);
      expect(response.data!.id, 12);
      expect(response.data!.user.userName, 'Youssef');
      expect(response.data!.total, 450.50);
      expect(response.data!.totalItemsCount, 2);

      final item = response.data!.cartItems.single;
      expect(item.itemId, 101);
      expect(item.productId, 55);
      expect(item.productName, 'Clean Code');
      expect(item.hasDiscount, isTrue);
      expect(item.unitPrice, 225.25);
      expect(item.total, 450.5);
    });

    test('handles empty data list without throwing', () {
      final json = {
        'data': [],
        'message': 'Cart is empty',
        'error': [],
        'status': 200,
      };

      final response = CartResponse.fromJson(json);

      expect(response.data, isNull);
      expect(response.status, 200);
    });
  });

  group('CartScreen UI states', () {
    testWidgets('renders empty state when cartItems is empty', (tester) async {
      final cubit = _TestCartCubit(GetCartDataSuccess(CartData.empty()));
      await tester.pumpWidget(_wrapCartScreen(cubit));
      await tester.pumpAndSettle();

      expect(find.text('My Cart'), findsOneWidget);
      expect(find.text('Your Cart is Empty'), findsOneWidget);
      expect(find.text('Refresh Cart'), findsOneWidget);
    });

    testWidgets('renders error state with Try Again button', (tester) async {
      final cubit = _TestCartCubit(GetCartDataError());
      await tester.pumpWidget(_wrapCartScreen(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Unable to Load Cart'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('renders cart items and summary total on success', (
      tester,
    ) async {
      final cartData = CartData(
        id: 1,
        user: CartUser(userId: 1, userName: 'Youssef'),
        total: 300.0,
        cartItems: [
          CartItem(
            itemId: 10,
            productId: 20,
            productName: 'Design Patterns',
            productImage: '',
            productPrice: 200.0,
            productDiscount: 25,
            productPriceAfterDiscount: 150.0,
            productStock: 5,
            quantity: 2,
            total: 300.0,
          ),
        ],
      );
      final cubit = _TestCartCubit(GetCartDataSuccess(cartData));
      await tester.pumpWidget(_wrapCartScreen(cubit));
      await tester.pumpAndSettle();

      expect(find.text('My Cart'), findsOneWidget);
      expect(find.text('2 items'), findsOneWidget);
      expect(find.text('Design Patterns'), findsOneWidget);
      expect(find.text('-25%'), findsOneWidget);
      expect(find.text('£150.00'), findsOneWidget);
      expect(find.text('£300.00'), findsNWidgets(2));
      expect(find.text('Checkout'), findsOneWidget);
    });
  });

  group('BookDetailsScreen Add to Cart integration', () {
    testWidgets('calls addToCart on cubit with selected quantity and shows feedback', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final details = Data(
        id: 42,
        name: 'Flutter in Action',
        price: '120',
        discount: 0,
        priceAfterDiscount: 120,
        stock: 5,
        category: 'Code',
        description: 'A practical guide to Flutter.',
      );
      final cubit = _TestBookDetailsCubit(GetBookDetailsSuccess(details));

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(0.55),
              ),
              child: child!,
            ),
            home: BlocProvider<BookDetailsCubit>.value(
              value: cubit,
              child: const BookDetailsScreen(bookId: 42),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      await tester.tap(find.text('Add To Cart'));
      await tester.pumpAndSettle();

      expect(cubit.addedProductId, 42);
      expect(cubit.addedQuantity, 2);
      expect(find.text('Added 2 copies to your Cart!'), findsOneWidget);
      expect(find.text('View Cart'), findsOneWidget);
    });
  });
}
