import 'package:boilerplate/presentation/user/redux/user_actions.dart';
import 'package:boilerplate/presentation/user/view_model/user_detail_view_model.dart';
import 'package:boilerplate/presentation/user/widget/error_view.dart';
import 'package:boilerplate/shared/core/base/state.dart';
import 'package:boilerplate/shared/core/redux/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';

class UserDetailPage extends StatelessWidget {
  final int id;

  const UserDetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return StoreConnector<AppState, UserDetailViewModel>(
      onInit: (store) => store.dispatch(FetchUserDetailAction(id)),
      converter: (store) => UserDetailViewModel.fromStore(store, id),
      distinct: true,
      builder: (context, vm) => Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text(vm.title ?? 'User'),
        ),
        body: switch (vm.user) {
          SuccessState(:final data) => ListView(
              children: [
                ListTile(leading: const Icon(Icons.person), title: Text(data.name), subtitle: Text('@${data.username}')),
                ListTile(leading: const Icon(Icons.email), title: Text(data.email)),
                if (data.phone != null) ListTile(leading: const Icon(Icons.phone), title: Text(data.phone!)),
                if (data.website != null) ListTile(leading: const Icon(Icons.language), title: Text(data.website!)),
              ],
            ),
          ErrorState(:final message) => ErrorView(error: message, onRetry: vm.retry),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
