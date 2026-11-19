import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'new_user_screen.dart';
import 'user.dart';
import 'users_model.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          if (!model.loading && model.error == null)
            IconButton(
              tooltip: 'New user',
              icon: const Icon(Icons.person_add_outlined),
              onPressed: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => const NewUserScreen()),
                );
              },
            ),
        ],
      ),
      body: model.loading
          ? const LoadingView()
          : switch (model.error) {
              null => RefreshIndicator(
                onRefresh: model.load,
                child: UserList(model.items),
              ),
              NoConnectionException() => _ErrorView(
                message: 'No internet connection.',
                onRetry: model.load,
              ),
              NotFoundException() => const _ErrorView(
                message: 'Users were not found.',
              ),
              UnauthorizedException() => const _ErrorView(
                message: 'You do not have access to this list.',
              ),
              ServerException(:final status) => _ErrorView(
                message: 'Server error ($status).',
                onRetry: model.load,
              ),
              BadResponseException() => const _ErrorView(
                message: 'The server sent an unreadable response.',
              ),
            },
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (onRetry case final retry?) ...[
              const SizedBox(height: 12),
              FilledButton(onPressed: retry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}

class UserList extends StatelessWidget {
  const UserList(this.users, {super.key});

  final List<User> users;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: users.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final user = users[index];
        final city = user.address.city;
        return ListTile(
          title: Text(user.name),
          subtitle: Text(city.isEmpty ? user.email : '${user.email}\n$city'),
          isThreeLine: city.isNotEmpty,
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            await Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => UserDetailScreen(user)),
            );
          },
        );
      },
    );
  }
}

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen(this.user, {super.key});

  final User user;

  @override
  Widget build(BuildContext context) {
    final address = user.address;

    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          _field('ID', '${user.id}'),
          _field('Name', user.name),
          _field('Username', user.username),
          _field('Email', user.email),
          _field('Phone', user.phone, onTap: () {}),
          _field('Website', user.website ?? '', onTap: () {}),
          _field('Street', address.street),
          _field('Suite', address.suite),
          _field('City', address.city),
          _field('ZIP code', address.zipcode),
          _field('Latitude', '${address.geo.lat}'),
          _field('Longitude', '${address.geo.lng}'),
          _field('Company', user.company.name),
          _field('Catchphrase', user.company.catchPhrase),
          _field('Company BS', user.companyBs),
        ],
      ),
    );
  }

  Widget _field(String label, String value, {VoidCallback? onTap}) {
    return ListTile(
      title: Text(label),
      subtitle: Text(value.isEmpty ? '—' : value),
      onTap: value.isEmpty ? null : onTap,
    );
  }
}
