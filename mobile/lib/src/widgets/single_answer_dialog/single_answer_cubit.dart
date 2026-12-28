import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:leancode_app_rating/src/data/contracts/contracts.dart';
import 'package:leancode_app_rating/src/utils/platform_info.dart';
import 'package:leancode_app_rating/src/widgets/single_answer_dialog/options_enum.dart';
import 'package:leancode_contracts/leancode_contracts.dart';

class SingleAnswerCubit({
  required final InAppReview inAppReview,
  required final Cqrs cqrs,
  required final String appVersion,
}) extends Cubit<SingleAnswerState>
    with
        BlocPresentationMixin<
          SingleAnswerState,
          SingleAnswerPresentationEvent
        > {
  this : super(const SingleAnswerState());

  Future<void> submitWithAdditionalInfo(String text) async {
    emit(state.copyWith(inProgress: true));
    await cqrs.run(
      SubmitAppRating(
        rating: 1,
        metadata: {},
        appVersion: appVersion,
        platform: operatingSystem,
        systemVersion: systemVersion,
        additionalComment: text,
      ),
    );
    emit(state.copyWith(inProgress: false));
    emitPresentation(const CloseDialogEvent());
  }

  Future<void> handleOptionSelection(RateOptions userChoice) async {
    switch (userChoice) {
      case RateOptions.yes:
        emit(state.copyWith(inProgress: true));
        await cqrs.run(
          SubmitAppRating(
            rating: 5,
            metadata: {},
            platform: operatingSystem,
            systemVersion: systemVersion,
            appVersion: appVersion,
            additionalComment: null,
          ),
        );
        emit(state.copyWith(inProgress: false));
        if (await inAppReview.isAvailable()) {
          await inAppReview.requestReview();
        }
        emitPresentation(const CloseDialogEvent());

      case RateOptions.no:
        emit(state.copyWith(expanded: true));

      case RateOptions.later:
        emitPresentation(const CloseDialogEvent());
    }
  }
}

class const SingleAnswerState({
  final bool inProgress = false,
  final bool expanded = false,
  final bool rateUs = false,
}) with Equatable {
  SingleAnswerState copyWith({
    bool? inProgress,
    bool? expanded,
    bool? rateUs,
  }) => SingleAnswerState(
    inProgress: inProgress ?? this.inProgress,
    expanded: expanded ?? this.expanded,
    rateUs: rateUs ?? this.rateUs,
  );

  @override
  List<Object?> get props => [inProgress, expanded, rateUs];
}

sealed class SingleAnswerPresentationEvent();

class const CloseDialogEvent() implements SingleAnswerPresentationEvent;
