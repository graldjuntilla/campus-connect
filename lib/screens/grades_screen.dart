import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/grade.dart';
import '../services/api_service.dart';

class GradesScreen extends StatefulWidget {
  final Future<GradeBookData> Function()? loadGrades;

  const GradesScreen({super.key, this.loadGrades});

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  bool _isLoading = true;
  String? _error;
  GradeBookData? _data;

  @override
  void initState() {
    super.initState();
    _fetchGrades();
  }

  Future<void> _fetchGrades() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final loader = widget.loadGrades ?? () => ApiService().getGrades();
      final result = await loader();
      if (!mounted) return;
      setState(() {
        _data = result;
        _isLoading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final msg = e.response?.data is Map
          ? (e.response?.data['message'] as String? ?? 'Could not load grades.')
          : (e.message ?? 'Could not load grades.');
      setState(() {
        _error = msg;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Color _remarksColor(String? remarks) {
    switch (remarks) {
      case 'passed':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'incomplete':
        return Colors.orange;
      case 'withdrawn':
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GradeBook')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _fetchGrades,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final data = _data;
    if (data == null || data.grades.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchGrades,
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Center(child: Text('No grade records available yet.')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchGrades,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _SummaryStat(
                    label: 'Subjects',
                    value: '${data.totalSubjects}',
                  ),
                  _SummaryStat(
                    label: 'Passed',
                    value: '${data.passedCount}',
                  ),
                  _SummaryStat(
                    label: 'Average',
                    value: data.averageFinalGrade != null
                        ? data.averageFinalGrade!.toStringAsFixed(2)
                        : '—',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          ...data.grades.map((g) {
            final color = _remarksColor(g.remarks);
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                title: Text(
                  '${g.subjectCode} · ${g.subjectName}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${g.schoolYear} (${g.semester} Sem)\n'
                  'Midterm: ${g.midtermGrade?.toStringAsFixed(2) ?? "—"}  •  '
                  'Final: ${g.finalGrade?.toStringAsFixed(2) ?? "—"}',
                ),
                isThreeLine: true,
                trailing: g.remarks != null
                    ? Chip(
                        label: Text(
                          g.remarks!.toUpperCase(),
                          style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        side: BorderSide(color: color.withValues(alpha: 0.4)),
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      )
                    : null,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}
