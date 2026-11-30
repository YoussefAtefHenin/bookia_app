import 'package:bookia/features/book_details/data/models/book_details_models.dart';
import 'package:bookia/features/book_details/data/repo/book_details_repo.dart';
import 'package:bookia/features/cart/data/repo/cart_repo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'book_details_state.dart';

class BookDetailsCubit extends Cubit<BookDetailsState> {
  BookDetailsCubit() : super(BookDetailsInitial());

  bool _isAddingToCart = false;

  Future<void> getDetails(int id) async {
    emit(GetBookDetailsLoading());
    final details = await BookDetailsRepo.getBookDetails(id);
    if (isClosed) return;
    if (details is BookDetailsModels) {
      emit(GetBookDetailsSuccess(details.data));
    } else {
      emit(GetBookDetailsError());
    }
  }

  Future<void> addToCart({
    required int productId,
    int quantity = 1,
  }) async {
    if (_isAddingToCart || productId <= 0) return;
    _isAddingToCart = true;
    emit(AddBookToCartLoading());

    final result = await CartRepo.addToCart(
      productId: productId,
      quantity: quantity,
    );
    if (isClosed) return;

    _isAddingToCart = false;
    if (result != null) {
      emit(
        AddBookToCartSuccess(
          "Added $quantity ${quantity > 1 ? 'copies' : 'copy'} to your Cart!",
        ),
      );
    } else {
      emit(
        AddBookToCartError("Failed to add book to cart. Please try again."),
      );
    }
  }
}
