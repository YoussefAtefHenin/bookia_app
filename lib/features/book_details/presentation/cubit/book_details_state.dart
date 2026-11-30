part of 'book_details_cubit.dart';

@immutable
sealed class BookDetailsState {}

final class BookDetailsInitial extends BookDetailsState {}

final class GetBookDetailsLoading extends BookDetailsState {}

final class GetBookDetailsError extends BookDetailsState {}

final class GetBookDetailsSuccess extends BookDetailsState {
  final Data? details;

  GetBookDetailsSuccess(this.details);
}

final class AddBookToCartLoading extends BookDetailsState {}

final class AddBookToCartSuccess extends BookDetailsState {
  final String message;

  AddBookToCartSuccess(this.message);
}

final class AddBookToCartError extends BookDetailsState {
  final String message;

  AddBookToCartError(this.message);
}
