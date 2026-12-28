import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:leancode_app_rating/src/widgets/common/base_dialog.dart';
import 'package:leancode_app_rating/src/widgets/star_dialog/rate_star_cubit.dart';
import 'package:leancode_contracts/leancode_contracts.dart';
import 'package:leancode_hooks/leancode_hooks.dart';

typedef ButtonBuilder = Widget Function(
  BuildContext context,
  int rating, {
  required VoidCallback onPressed,
});

typedef TextFieldBuilder = Widget Function(
  BuildContext context,
  int rating,
  TextEditingController textController,
);

typedef RatingBuilder = Widget Function(
  BuildContext context,
  int rating, {
  required ValueChanged<int> onChanged,
});

typedef RatedWidgetBuilder = Widget Function(BuildContext context, int rating);

typedef RatedButtonBuilder = Widget? Function(
  BuildContext context,
  int rating, {
  required VoidCallback onPressed,
});

class const RateStarDialog({
  super.key,
  required final Cqrs cqrs,
  required final InAppReview inAppReview,
  required final String appleStoreId,
  required final String appVersion,
  required final RatedWidgetBuilder headerBuilder,
  required final RatedWidgetBuilder subtitleBuilder,
  required final ButtonBuilder primaryButtonBuilder,
  required final ButtonBuilder secondaryButtonBuilder,
  required final RatedWidgetBuilder ratedHeaderBuilder,
  required final RatedWidgetBuilder ratedSubtitleBuilder,
  required final RatedButtonBuilder ratedPrimaryButtonBuilder,
  required final RatedButtonBuilder ratedSecondaryButtonBuilder,
  required final TextFieldBuilder additionalCommentBuilder,
  required final RatingBuilder ratingBuilder,
  required final EdgeInsets padding,
}) extends HookWidget {
  @override
  Widget build(BuildContext context) {
    final rateCubit = useBloc<RatingCubit>(
      () => RatingCubit(
        cqrs: cqrs,
        inAppReview: inAppReview,
        appStoreId: appleStoreId,
        appVersion: appVersion,
      ),
    );

    useOnStreamChange(
      rateCubit.presentation,
      onData: (event) {
        switch (event) {
          case CloseDialogEvent():
            Navigator.of(context).pop();
        }
      },
    );

    final textController = useTextEditingController();

    return BaseDialog(
      child: Padding(
        padding: padding,
        child: BlocBuilder<RatingCubit, RatingState>(
          bloc: rateCubit,
          builder: (context, state) {
            if (state.rated) {
              return _Rated(
                rating: state.rating,
                rateCubit: rateCubit,
                headerBuilder: ratedHeaderBuilder,
                subtitleBuilder: ratedSubtitleBuilder,
                primaryButtonBuilder: ratedPrimaryButtonBuilder,
                secondaryButtonBuilder: ratedSecondaryButtonBuilder,
              );
            } else {
              return _NotRatedYet(
                rating: state.rating,
                headerBuilder: headerBuilder,
                subtitleBuilder: subtitleBuilder,
                ratingBuilder: ratingBuilder,
                rateCubit: rateCubit,
                additionalCommentBuilder: additionalCommentBuilder,
                textController: textController,
                primaryButtonBuilder: primaryButtonBuilder,
                secondaryButtonBuilder: secondaryButtonBuilder,
                expanded: state.expanded,
              );
            }
          },
        ),
      ),
    );
  }
}

class const _NotRatedYet({
  required final int rating,
  required final RatedWidgetBuilder headerBuilder,
  required final RatedWidgetBuilder subtitleBuilder,
  required final RatingBuilder ratingBuilder,
  required final RatingCubit rateCubit,
  required final TextFieldBuilder additionalCommentBuilder,
  required final TextEditingController textController,
  required final ButtonBuilder primaryButtonBuilder,
  required final ButtonBuilder secondaryButtonBuilder,
  required final bool expanded,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        headerBuilder(context, rating),
        const SizedBox(height: 8),
        subtitleBuilder(context, rating),
        const SizedBox(height: 24),
        ratingBuilder(context, rating, onChanged: rateCubit.setRating),
        const SizedBox(height: 24),
        if (expanded)
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: additionalCommentBuilder(context, rating, textController),
          ),
        primaryButtonBuilder(
          context,
          rating,
          onPressed: () {
            rateCubit.submit(additionalComment: textController.text);
          },
        ),
        const SizedBox(height: 8),
        secondaryButtonBuilder(
          context,
          rating,
          onPressed: Navigator.of(context).pop,
        ),
      ],
    );
  }
}

class const _Rated({
  required final int rating,
  required final RatingCubit rateCubit,
  required final RatedWidgetBuilder headerBuilder,
  required final RatedWidgetBuilder subtitleBuilder,
  required final RatedButtonBuilder primaryButtonBuilder,
  required final RatedButtonBuilder secondaryButtonBuilder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final primaryButton = primaryButtonBuilder(
      context,
      rating,
      onPressed: rateCubit.openStore,
    );
    final secondaryButton = secondaryButtonBuilder(
      context,
      rating,
      onPressed: Navigator.of(context).pop,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        headerBuilder(context, rating),
        const SizedBox(height: 8),
        subtitleBuilder(context, rating),
        if (primaryButton != null) ...[
          const SizedBox(height: 24),
          primaryButton,
        ],
        if (secondaryButton != null) ...[
          SizedBox(height: primaryButton != null ? 8 : 24),
          secondaryButton,
        ],
      ],
    );
  }
}
