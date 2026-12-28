import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:leancode_app_rating/src/data/contracts/contracts.dart';
import 'package:leancode_app_rating/src/utils/platform_info.dart';
import 'package:leancode_contracts/leancode_contracts.dart';

class RatingCubit({
  required final Cqrs cqrs,
  required final InAppReview inAppReview,
  required final String appStoreId,
  required final String appVersion,
}) extends Cubit<RatingState>
    with BlocPresentationMixin<RatingState, RatingPresentationEvent> {
  this : super(const RatingState());

  void setRating(int rating) {
    final expanded = rating <= 4;
    emit(state.copyWith(rating: rating, expanded: expanded));
  }

  void openStore() {
    inAppReview.openStoreListing(appStoreId: appStoreId);

    emitPresentation(const CloseDialogEvent());
  }

  void submit({String? additionalComment}) {
    emit(state.copyWith(rated: true));

    cqrs
        .run(
          SubmitAppRating(
            rating: state.rating.toDouble(),
            metadata: {},
            platform: operatingSystem,
            systemVersion: systemVersion,
            appVersion: appVersion,
            additionalComment: additionalComment,
          ),
        )
        .ignore();
  }
}

class const RatingState({
  final int rating = 0,
  final bool expanded = false,
  final bool rated = false,
}) with Equatable {
  RatingState copyWith({int? rating, bool? expanded, bool? rated}) =>
      RatingState(
        rating: rating ?? this.rating,
        expanded: expanded ?? this.expanded,
        rated: rated ?? this.rated,
      );

  @override
  List<Object?> get props => [rating, expanded, rated];
}

sealed class RatingPresentationEvent();

class const CloseDialogEvent() implements RatingPresentationEvent;
