import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:survey/src/models/survey.dart';
import 'package:survey/src/services/local_storage_service.dart';

class ResultsPage extends StatefulWidget {
  final LocalStorageService storage;
  const ResultsPage({super.key, required this.storage});

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  List<Survey> surveys = [];
  Survey? selected;
  List<ResponseEntry> responses = [];

  @override
  void initState() {
    super.initState();
    surveys = widget.storage.loadSurveys();
    responses = widget.storage.loadResponses();
    if (surveys.isNotEmpty) selected = surveys.first;
  }

  List<int> _countsForQuestion(Question q) {
    final counts = List<int>.filled(q.options.length, 0);
    for (final r in responses.where((r) => r.surveyId == selected?.id)) {
      final answer = r.answers[q.id];
      if (q.type == QuestionType.singleChoice || q.type == QuestionType.rating) {
        if (answer is int && answer >= 0 && answer < counts.length) counts[answer]++;
      } else if (q.type == QuestionType.multipleChoice) {
        if (answer is List) {
          for (final idx in answer.cast<int>()) {
            if (idx >= 0 && idx < counts.length) counts[idx]++;
          }
        }
      }
    }
    return counts;
  }

  List<String> _textAnswersForQuestion(Question q) {
    final answers = <String>[];
    for (final r in responses.where((r) => r.surveyId == selected?.id)) {
      final answer = r.answers[q.id];
      if (answer is String && answer.isNotEmpty) {
        answers.add(answer);
      }
    }
    return answers;
  }

  String _buildCsvForSurvey(Survey s) {
    final rows = <List<String>>[];
    for (final q in s.questions) {
      final counts = _countsForQuestion(q);
      final row = [q.text, ...List.generate(q.options.length, (i) => '${q.options[i]}: ${counts[i]}')];
      rows.add(row);
    }
    final sb = StringBuffer();
    for (final row in rows) {
      sb.writeln(row.map((c) => '"${c.replaceAll('"', '""')}"').join(','));
    }
    return sb.toString();
  }

  void _exportCsv() {
    if (selected == null) return;
    final csv = _buildCsvForSurvey(selected!);
    Clipboard.setData(ClipboardData(text: csv));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV copied to clipboard')));
  }

  Widget _buildBarChart(List<int> counts) {
    if (counts.every((c) => c == 0)) return const Text('No responses yet');
    final groups = List.generate(counts.length, (i) =>
        BarChartGroupData(x: i, barRods: [BarChartRodData(toY: counts[i].toDouble(), width: 22)]));
    return SizedBox(
      height: 160,
      child: BarChart(BarChartData(
        barGroups: groups,
        titlesData: FlTitlesData(show: true, bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, meta) => Padding(padding: const EdgeInsets.only(top:4), child: Text('${v.toInt()+1}'))))),
        gridData: FlGridData(show: false),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Results')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: [
          if (surveys.isEmpty) const Text('No surveys available.'),
          if (surveys.isNotEmpty)
            DropdownButton<Survey>(
                value: selected,
                items: surveys.map((s) => DropdownMenuItem(value: s, child: Text(s.title))).toList(),
                onChanged: (v) => setState(() => selected = v)),
          const SizedBox(height: 12),
          if (selected != null)
            Expanded(
                child: ListView(
              children: selected!.questions.map((q) {
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(q.text, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      if (q.type == QuestionType.text) ...[
                        const Text('Responses:', style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        ..._textAnswersForQuestion(q).map((answer) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4)),
                                child: Text(answer),
                              ),
                            )),
                      ] else ...[
                        Builder(builder: (c) {
                          final counts = _countsForQuestion(q);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildBarChart(counts),
                              const SizedBox(height: 8),
                              Wrap(spacing: 8, children: List.generate(q.options.length, (i) => Chip(label: Text('${q.options[i]} (${counts[i]})'))))
                            ],
                          );
                        })
                      ]
                    ]),
                  ),
                );
              }).toList(),
            )),
          ElevatedButton.icon(onPressed: _exportCsv, icon: const Icon(Icons.download), label: const Text('Export CSV'))
        ]),
      ),
    );
  }
}
