import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:split/models/group_model.dart';
import 'package:split/services/auth_service.dart';
import 'package:split/services/group_service.dart';
import 'package:uuid/uuid.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  GroupType _selectedType = GroupType.trip;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createGroup() async {
    if (_nameController.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final auth = context.read<AuthService>();
      final groupService = context.read<GroupService>();
      final user = auth.currentUser;

      if (user == null) throw Exception('Not logged in');

      final group = GroupModel(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        memberIds: [user.uid],
        createdBy: user.uid,
        createdAt: DateTime.now(),
      );

      await groupService.createGroup(group);

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: const Text('Error'),
            content: Text(e.toString()),
            actions: [
              CupertinoDialogAction(
                child: const Text('OK'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(
            largeTitle: Text('Create Group'),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  CupertinoTextField(
                    controller: _nameController,
                    placeholder: 'Group Name',
                    padding: const EdgeInsets.all(12),
                  ),
                  const SizedBox(height: 16),
                  CupertinoTextField(
                    controller: _descriptionController,
                    placeholder: 'Description (Optional)',
                    padding: const EdgeInsets.all(12),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  const Text('Group Type:', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoSlidingSegmentedControl<GroupType>(
                      groupValue: _selectedType,
                      onValueChanged: (value) {
                        if (value != null) setState(() => _selectedType = value);
                      },
                      children: const {
                        GroupType.trip: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          child: Text('Trip'),
                        ),
                        GroupType.bachelorMess: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          child: Text('Bachelor Mess'),
                        ),
                      },
                    ),
                  ),
                  const Spacer(),
                  CupertinoButton.filled(
                    onPressed: _isLoading ? null : _createGroup,
                    child: _isLoading
                        ? const CupertinoActivityIndicator(
                            color: CupertinoColors.white)
                        : const Text('Create Group'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
