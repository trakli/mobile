import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trakli/core/error/failures/failures.dart';
import 'package:trakli/gen/translations/locale_keys.g.dart';
import 'package:trakli/presentation/billing/cubit/billing_cubit.dart';
import 'package:trakli/presentation/utils/helpers.dart'
    show openUrl, showSnackBar;

/// Refreshes billing status when the app returns from the Stripe checkout or
/// customer portal in the browser, launches the URLs the cubit produces and
/// reports failures. Renders nothing.
class BillingResumeObserver extends StatefulWidget {
  const BillingResumeObserver({super.key});

  @override
  State<BillingResumeObserver> createState() => _BillingResumeObserverState();
}

class _BillingResumeObserverState extends State<BillingResumeObserver>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<BillingCubit>().onAppResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<BillingCubit, BillingState>(
      listenWhen: (p, c) =>
          p.redirectUrl != c.redirectUrl ||
          p.failure != c.failure ||
          p.restoreOutcome != c.restoreOutcome,
      listener: (context, state) async {
        final restore = state.restoreOutcome;
        if (restore != null) {
          context.read<BillingCubit>().clearRestoreOutcome();
          showSnackBar(
            message: restore == RestoreOutcome.restored
                ? LocaleKeys.restoreSucceeded.tr()
                : LocaleKeys.restoreNothingFound.tr(),
          );
          return;
        }
        final url = state.redirectUrl;
        if (url != null) {
          context.read<BillingCubit>().redirectHandled();
          try {
            await openUrl(url: url);
          } catch (e) {
            showSnackBar(message: LocaleKeys.couldNotLaunchUrl.tr());
          }
        } else if (state.failure.hasError &&
            state.failure is! CancelFailure) {
          // Store sheet dismiss / back is Failure.cancel — not an error.
          showSnackBar(message: state.failure);
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}
