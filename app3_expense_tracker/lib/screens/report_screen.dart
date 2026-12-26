import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/month_report.dart';
import '../services/share_service.dart';
import '../services/transaction_sheet.dart';
import '../state/budget_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_bars.dart';
import '../widgets/month_header.dart';
import '../widgets/month_trend.dart';
import '../widgets/plum_app_bar.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.store});

  final BudgetStore store;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late var _month = DateTime(_today.year, _today.month);

  DateTime get _today => DateTime.now();

  bool get _isCurrentMonth {
    return _month.year == _today.year && _month.month == _today.month;
  }

  void _changeMonth(int offset) {
    HapticFeedback.selectionClick();
    setState(() => _month = DateTime(_month.year, _month.month + offset));
  }

  void _export(BuildContext context) {
    ShareService.file(
      context,
      name: 'holiday-budget.csv',
      type: 'text/csv',
      content: TransactionSheet.build(widget.store.transactions),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => _buildReport(),
    );
  }

  Widget _buildReport() {
    final report = widget.store.reportFor(_month, now: _today);
    final previous = widget.store.reportFor(
      DateTime(_month.year, _month.month - 1),
      now: _today,
    );

    return Scaffold(
      appBar: PlumAppBar(
        title: 'Monthly report',
        actions: [
          Builder(
            builder: (context) => IconButton(
              tooltip: 'Export transactions',
              onPressed: widget.store.isEmpty ? null : () => _export(context),
              disabledColor: AppColors.mauve,
              icon: const Icon(Icons.ios_share_rounded),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MonthHeader(
              report: report,
              previousReport: previous,
              onPrevious: () => _changeMonth(-1),
              onNext: _isCurrentMonth ? null : () => _changeMonth(1),
            ),
            SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (report.isEmpty)
                          const _EmptyMonth()
                        else
                          _ReportDetails(report: report),
                        if (!widget.store.isEmpty) ...[
                          const SizedBox(height: 24),
                          const Text(
                            'Last 6 months',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 16),
                          MonthTrend(
                            reports: widget.store.recentReports(now: _today),
                            selected: _month,
                            onSelected: (month) =>
                                setState(() => _month = month),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportDetails extends StatelessWidget {
  const _ReportDetails({required this.report});

  final MonthReport report;

  @override
  Widget build(BuildContext context) {
    final largest = report.largestExpense;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (report.categories.isNotEmpty) ...[
          const Text(
            'Where it went',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              child: CategoryBars(report: report),
            ),
          ),
          const SizedBox(height: 24),
        ],
        const Text(
          'The month in short',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              _Fact(label: 'Income', value: Formatters.money(report.earned)),
              const Divider(height: 1),
              _Fact(
                label: 'Daily average',
                value: Formatters.money(report.dailyAverage.roundToDouble()),
              ),
              if (largest != null) ...[
                const Divider(height: 1),
                _Fact(
                  label: 'Biggest expense',
                  detail: largest.title,
                  value: Formatters.money(largest.amount),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.detail});

  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final note = detail;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (note != null)
                  Text(
                    note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyMonth extends StatelessWidget {
  const _EmptyMonth();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Nothing recorded this month',
      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
    );
  }
}
