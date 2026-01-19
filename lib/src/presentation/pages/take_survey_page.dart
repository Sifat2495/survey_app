import 'package:flutter/material.dart';
import 'package:survey/src/models/survey.dart';
import 'package:survey/src/services/local_storage_service.dart';

class TakeSurveyPage extends StatefulWidget {
  final LocalStorageService storage;
  const TakeSurveyPage({super.key, required this.storage});

  @override
  State<TakeSurveyPage> createState() => _TakeSurveyPageState();
}

class _TakeSurveyPageState extends State<TakeSurveyPage> {
  List<Survey> surveys = [];
  Survey? selected;
  Map<String, dynamic> answers = {};

  @override
  void initState() {
    super.initState();
    surveys = widget.storage.loadSurveys();
    if (surveys.isNotEmpty) selected = surveys.first;
  }

  void _submit() async {
    if (selected == null) return;
    final resp = ResponseEntry(surveyId: selected!.id, answers: Map.from(answers));
    await widget.storage.addResponse(resp);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Response recorded')));
    setState(() => answers.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Take Survey')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: [
          if (surveys.isEmpty) const Text('No surveys found. Create one first.'),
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
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(q.text, style: const TextStyle(fontWeight: FontWeight.bold)),
                      if (q.type == QuestionType.singleChoice) ...[
                        const SizedBox(height: 8),
                        ...List.generate(q.options.length, (i) {
                          final sel = answers[q.id] as int?;
                          return RadioListTile<int>(
                              value: i,
                              groupValue: sel,
                              title: Text(q.options[i]),
                              onChanged: (v) => setState(() => answers[q.id] = v!));
                        })
                      ],
                      if (q.type == QuestionType.multipleChoice) ...[
                        const SizedBox(height: 8),
                        ...List.generate(q.options.length, (i) {
                          final selectedList = answers[q.id] as List<int>? ?? [];
                          return CheckboxListTile(
                              value: selectedList.contains(i),
                              title: Text(q.options[i]),
                              onChanged: (v) {
                                setState(() {
                                  final list = List<int>.from(selectedList);
                                  if (v == true) {
                                    if (!list.contains(i)) list.add(i);
                                  } else {
                                    list.remove(i);
                                  }
                                  answers[q.id] = list;
                                });
                              });
                        })
                      ],
                      if (q.type == QuestionType.rating) ...[
                        const SizedBox(height: 8),
                        Builder(builder: (_) {
                          final n = q.ratingScale ?? 5;
                          Widget buildButton(int rating) {
                            final isSelected = answers[q.id] == rating;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(40, 36),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
                                  foregroundColor: isSelected ? Colors.white : Colors.black,
                                ),
                                onPressed: () => setState(() => answers[q.id] = rating),
                                child: Text(rating.toString()),
                              ),
                            );
                          }

                          if (n > 5) {
                            final first = (n / 2).ceil();
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: List.generate(first, (i) => buildButton(i + 1))),
                                const SizedBox(height: 6),
                                Row(children: List.generate(n - first, (j) => buildButton(first + j + 1))),
                              ],
                            );
                          }

                          return Row(children: List.generate(n, (i) => buildButton(i + 1)));
                        })
                      ],
                      if (q.type == QuestionType.text) ...[
                        const SizedBox(height: 8),
                        TextField(
                          decoration: const InputDecoration(hintText: 'Enter your answer', border: OutlineInputBorder()),
                          onChanged: (v) => setState(() => answers[q.id] = v),
                        )
                      ]
                    ]),
                  ),
                );
              }).toList(),
            )),
          ElevatedButton(onPressed: _submit, child: const Text('Submit'))
        ]),
      ),
    );
  }
}
