import 'package:boilerplate/presentation/user/redux/user_actions.dart';
import 'package:boilerplate/presentation/user/view_model/user_list_view_model.dart';
import 'package:boilerplate/presentation/user/widget/error_view.dart';
import 'package:boilerplate/shared/core/alice/app_alice.dart';
import 'package:boilerplate/shared/core/base/state.dart';
import 'package:boilerplate/shared/core/di/di.dart';
import 'package:boilerplate/shared/core/redux/app_state.dart';
import 'package:boilerplate/shared/core/routes/app_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:go_router/go_router.dart';

class UserPage extends StatelessWidget {
  const UserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Users'),
        actions: [
          if (kDebugMode)
            IconButton(
              tooltip: 'HTTP Inspector',
              icon: const Icon(Icons.bug_report_outlined),
              onPressed: () => getIt<AppAlice>().showInspector(),
            ),
        ],
      ),
      body: StoreConnector<AppState, UserListViewModel>(
        // Only the first visit loads; coming back from a detail page reuses
        // what is already in the store.
        onInit: (store) {
          if (store.state.user.users is InitialState) store.dispatch(const FetchUsersAction());
        },
        converter: UserListViewModel.fromStore,
        distinct: true,
        builder: (context, vm) => switch (vm.users) {
          SuccessState(:final data) => RefreshIndicator(
              onRefresh: vm.refresh,
              child: ListView.separated(
                itemCount: data.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final user = data[index];
                  return ListTile(
                    leading: CircleAvatar(child: Text(user.name[0])),
                    title: Text(user.name),
                    subtitle: Text(user.email),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(RoutePath.userDetailOf(user.id)),
                  );
                },
              ),
            ),
          ErrorState(:final message) => ErrorView(error: message, onRetry: vm.retry),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
