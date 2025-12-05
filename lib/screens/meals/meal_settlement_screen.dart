import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:split/models/expense_model.dart';
import 'package:split/models/group_model.dart';
import 'package:split/models/meal_model.dart';
import 'package:split/models/user_model.dart';
import 'package:split/services/expense_service.dart';
import 'package:split/services/group_service.dart';
import 'package:split/services/meal_service.dart';
import 'package:split/services/meal_settlement_service.dart';
import 'package:split/services/user_service.dart';

/// Screen for displaying meal-based settlement calculations
class MealSettlementScreen extends StatefulWidget {
  final String groupId;

  const MealSettlementScreen({
    required this.groupId,
    super.key,
  });

  @override
  State<MealSettlementScreen> createState() => _MealSettlementScreenState();
}

class _MealSettlementScreenState extends State<MealSettlementScreen> {
  DateTime _selectedMonth = DateTime.now();
  final MealSettlementService _settlementService = MealSettlementService();

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Meal Settlement'),
      ),
      child: StreamBuilder<List<MealModel>>(
        stream: context.read<MealService>().getGroupMeals(widget.groupId),
        builder: (context, mealSnapshot) {
          final meals = mealSnapshot.data ?? [];

          return StreamBuilder<List<ExpenseModel>>(
            stream: context.read<ExpenseService>().getGroupExpenses(widget.groupId),
            builder: (context, expenseSnapshot) {
              final expenses = expenseSnapshot.data ?? [];

              return FutureBuilder<GroupModel?>(
                future: context.read<GroupService>().getGroupById(widget.groupId),
                builder: (context, groupSnapshot) {
                  if (!groupSnapshot.hasData) {
                    return const Center(child: CupertinoActivityIndicator());
                  }

                  final group = groupSnapshot.data!;

                  return FutureBuilder<List<UserModel>>(
                    future: _loadMembers(context, group.memberIds),
                    builder: (context, membersSnapshot) {
                      if (!membersSnapshot.hasData) {
                        return const Center(child: CupertinoActivityIndicator());
                      }

                      final members = membersSnapshot.data!;

                      return FutureBuilder<List<MemberStatus>>(
                        future: _settlementService.calculateMemberStatuses(
                          meals: meals,
                          expenses: expenses,
                          members: members,
                          selectedMonth: _selectedMonth,
                        ),
                        builder: (context, statusSnapshot) {
                          if (!statusSnapshot.hasData) {
                            return const Center(child: CupertinoActivityIndicator());
                          }

                          final memberStatuses = statusSnapshot.data!;
                          final transactions = _settlementService
                              .calculateSettlementTransactions(
                            memberStatuses: memberStatuses,
                          );

                          return CustomScrollView(
                            slivers: [
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Month selector
                                      CupertinoButton(
                                        color: CupertinoColors.systemGrey5,
                                        onPressed: () => _selectMonth(context),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(CupertinoIcons.calendar),
                                            const SizedBox(width: 8),
                                            Text(
                                              DateFormat('MMMM yyyy').format(_selectedMonth),
                                              style: const TextStyle(fontSize: 16),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      // Summary cards
                                      if (memberStatuses.isNotEmpty) ...[
                                        _SummaryCard(
                                          title: 'Meal Rate',
                                          value: 'BDT ${memberStatuses.first.mealRate.toStringAsFixed(2)}',
                                          icon: CupertinoIcons.number,
                                          color: const Color(0xFF007AFF),
                                        ),
                                        const SizedBox(height: 16),
                                        _SummaryCard(
                                          title: 'Total Expenses',
                                          value: 'BDT ${expenses.where((e) {
                                            final d = e.date;
                                            return d.year == _selectedMonth.year && d.month == _selectedMonth.month;
                                          }).fold<double>(0.0, (sum, e) => sum + e.amount).toStringAsFixed(2)}',
                                          icon: CupertinoIcons.money_dollar_circle,
                                          color: const Color(0xFF34C759),
                                        ),
                                        const SizedBox(height: 16),
                                        _SummaryCard(
                                          title: 'Total Meals',
                                          value: '${meals.where((m) {
                                            final d = m.date;
                                            return d.year == _selectedMonth.year && d.month == _selectedMonth.month;
                                          }).length}',
                                          icon: CupertinoIcons.square_list,
                                          color: const Color(0xFF5856D6),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                              // Member Statuses
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: const Text(
                                    'Member Status',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final status = memberStatuses[index];
                                    return _MemberStatusTile(status: status);
                                  },
                                  childCount: memberStatuses.length,
                                ),
                              ),
                              // Settlement Transactions
                              if (transactions.isNotEmpty) ...[
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: const Text(
                                      'Settlement Transactions',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final transaction = transactions[index];
                                      return _SettlementTransactionTile(
                                        transaction: transaction,
                                      );
                                    },
                                    childCount: transactions.length,
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _selectMonth(BuildContext context) async {
    final picked = await showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (ctx) => Container(
        height: 216,
        padding: const EdgeInsets.only(top: 6),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: CupertinoColors.systemBackground,
          border: Border(
            top: BorderSide(
              color: CupertinoColors.systemGrey4,
              width: 0,
            ),
          ),
        ),
        child: CupertinoDatePicker(
          initialDateTime: _selectedMonth,
          mode: CupertinoDatePickerMode.monthYear,
          onDateTimeChanged: (date) {
            setState(() => _selectedMonth = date);
          },
        ),
      ),
    );
    if (picked != null) {
      setState(() => _selectedMonth = picked);
    }
  }

  Future<List<UserModel>> _loadMembers(
    BuildContext context,
    List<String> memberIds,
  ) async {
    final userService = context.read<UserService>();
    final members = <UserModel>[];

    for (final memberId in memberIds) {
      final user = await userService.getUserById(memberId);
      if (user != null) {
        members.add(user);
      }
    }

    return members;
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CupertinoColors.systemGroupedBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CupertinoColors.systemGrey5),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberStatusTile extends StatelessWidget {
  final MemberStatus status;

  const _MemberStatusTile({required this.status});

  @override
  Widget build(BuildContext context) {
    final isPositive = status.balance > 0.01;
    final isNegative = status.balance < -0.01;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CupertinoColors.systemGroupedBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPositive
              ? const Color(0xFF34C759)
              : isNegative
                  ? const Color(0xFFFF3B30)
                  : CupertinoColors.systemGrey5,
          width: isPositive || isNegative ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isPositive
                    ? CupertinoIcons.arrow_up_circle_fill
                    : isNegative
                        ? CupertinoIcons.arrow_down_circle_fill
                        : CupertinoIcons.circle,
                color: isPositive
                    ? const Color(0xFF34C759)
                    : isNegative
                        ? const Color(0xFFFF3B30)
                        : CupertinoColors.systemGrey,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  status.member.displayName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                isPositive
                    ? '+BDT ${status.balance.toStringAsFixed(2)}'
                    : isNegative
                        ? '-BDT ${(-status.balance).toStringAsFixed(2)}'
                        : 'BDT 0.00',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isPositive
                      ? const Color(0xFF34C759)
                      : isNegative
                          ? const Color(0xFFFF3B30)
                          : CupertinoColors.systemGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatusDetail(
                  label: 'Meals',
                  value: '${status.mealCount}',
                ),
              ),
              Expanded(
                child: _StatusDetail(
                  label: 'Deposit',
                  value: 'BDT ${status.totalDeposit.toStringAsFixed(2)}',
                ),
              ),
              Expanded(
                child: _StatusDetail(
                  label: 'Cost',
                  value: 'BDT ${status.totalCost.toStringAsFixed(2)}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusDetail extends StatelessWidget {
  final String label;
  final String value;

  const _StatusDetail({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: CupertinoColors.systemGrey,
          ),
        ),
      ],
    );
  }
}

class _SettlementTransactionTile extends StatelessWidget {
  final SettlementTransaction transaction;

  const _SettlementTransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CupertinoColors.systemGroupedBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CupertinoColors.systemGrey5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFF3B30).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              CupertinoIcons.arrow_right_circle,
              color: Color(0xFFFF3B30),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.getTransactionString(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'BDT ${transaction.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF3B30),
            ),
          ),
        ],
      ),
    );
  }
}

