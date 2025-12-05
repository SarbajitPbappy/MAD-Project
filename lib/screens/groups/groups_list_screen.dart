import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:split/models/group_model.dart';
import 'package:split/services/auth_service.dart';
import 'package:split/services/group_service.dart';

class GroupsListScreen extends StatelessWidget {
  const GroupsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;

    if (user == null) {
      return const CupertinoPageScaffold(
        child: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: Text('Groups'),
            ),
            SliverFillRemaining(
              child: Center(
                child: Text('Please log in to view groups'),
              ),
            ),
          ],
        ),
      );
    }

    return CupertinoPageScaffold(
      child: StreamBuilder<List<GroupModel>>(
        stream: context.read<GroupService>().getUserGroups(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CupertinoActivityIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final groups = snapshot.data ?? [];

          return CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: const Text('Groups'),
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  child: const Icon(CupertinoIcons.add),
                  onPressed: () => context.push('/create-group'),
                ),
              ),
              if (groups.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          CupertinoIcons.group,
                          size: 64,
                          color: CupertinoColors.systemGrey,
                        ),
                        const SizedBox(height: 16),
                        const Text('No groups yet'),
                        const SizedBox(height: 8),
                        CupertinoButton(
                          child: const Text('Create Your First Group'),
                          onPressed: () => context.push('/create-group'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final group = groups[index];
                      return CupertinoListTile(
                        title: Text(group.name),
                        subtitle: Text(
                          group.type == GroupType.trip ? 'Trip' : 'Bachelor Mess',
                        ),
                        trailing: const CupertinoListTileChevron(),
                        onTap: () {
                          context.push('/group/${group.id}');
                        },
                      );
                    },
                    childCount: groups.length,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
