import 'package:flutter/material.dart';
import 'package:survey/src/models/survey.dart';
import 'package:survey/src/services/local_storage_service.dart';

class CreateSurveyPage extends StatefulWidget {
  final LocalStorageService storage;
  const CreateSurveyPage({super.key, required this.storage});

  @override
  State<CreateSurveyPage> createState() => _CreateSurveyPageState();
}

class _CreateSurveyPageState extends State<CreateSurveyPage> {
  final _titleCtrl = TextEditingController();
  final List<Question> _questions = [];

  void _addQuestion() async {
    final qTextCtrl = TextEditingController();
    final optionCtrls = <TextEditingController>[];
    var selectedType = QuestionType.singleChoice;
    var ratingScale = 5;

    void addOption() => optionCtrls.add(TextEditingController());
    addOption();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Question'),
        content: StatefulBuilder(builder: (c, setS) {
          return SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(controller: qTextCtrl, decoration: const InputDecoration(labelText: 'Question')),
                  const SizedBox(height: 12),
                  DropdownButton<QuestionType>(
                    value: selectedType,
                    items: const [
                      DropdownMenuItem(value: QuestionType.singleChoice, child: Text('Single Choice')),
                      DropdownMenuItem(value: QuestionType.multipleChoice, child: Text('Multiple Choice')),
                      DropdownMenuItem(value: QuestionType.rating, child: Text('Rating')),
                      DropdownMenuItem(value: QuestionType.text, child: Text('Text Answer')),
                    ],
                    onChanged: (v) => setS(() {
                      selectedType = v!;
                      optionCtrls.clear();
                      if (selectedType == QuestionType.singleChoice || selectedType == QuestionType.multipleChoice) {
                        addOption();
                      }
                    }),
                  ),
                  const SizedBox(height: 12),
                  if (selectedType == QuestionType.singleChoice || selectedType == QuestionType.multipleChoice)
                    Column(
                      children: [
                        ...optionCtrls.map((oc) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: TextField(controller: oc, decoration: const InputDecoration(labelText: 'Option')),
                            )),
                        TextButton.icon(onPressed: () => setS(() => addOption()), icon: const Icon(Icons.add), label: const Text('Add option')),
                      ],
                    ),
                  if (selectedType == QuestionType.rating)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: [
                          const Text('Rating Scale: '),
                          Expanded(
                            child: Slider(
                              value: ratingScale.toDouble(),
                              min: 2,
                              max: 10,
                              divisions: 8,
                              label: ratingScale.toString(),
                              onChanged: (v) => setS(() => ratingScale = v.toInt()),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () {
                final text = qTextCtrl.text.trim();
                if (text.isEmpty) return;

                if ((selectedType == QuestionType.singleChoice || selectedType == QuestionType.multipleChoice) &&
                    optionCtrls.map((e) => e.text.trim()).where((s) => s.isNotEmpty).length < 2) {
                  return;
                }

                final opts = selectedType == QuestionType.text
                    ? []
                    : selectedType == QuestionType.rating
                        ? List.generate(ratingScale, (i) => (i + 1).toString())
                        : optionCtrls.map((e) => e.text.trim()).where((s) => s.isNotEmpty).toList();

                final q = Question(
                  id: UniqueKey().toString(),
                  text: text,
                  type: selectedType,
                  options: opts,
                  ratingScale: selectedType == QuestionType.rating ? ratingScale : null,
                );
                setState(() => _questions.add(q));
                Navigator.pop(context);
              },
              child: const Text('Add'))
        ],
      ),
    );
  }

  Future<void> _saveSurvey() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty || _questions.isEmpty) return;
    final surveys = widget.storage.loadSurveys();
    final survey = Survey(id: UniqueKey().toString(), title: title, questions: List.from(_questions));
    surveys.add(survey);
    await widget.storage.saveSurveys(surveys);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Survey saved')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Survey')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Survey title')),
            const SizedBox(height: 12),
            Expanded(
                child: ListView.builder(
              itemCount: _questions.length,
              itemBuilder: (_, i) {
                final q = _questions[i];
                return ListTile(
                  title: Text(q.text),
                  subtitle: Text(q.options.join(', ')),
                  trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => setState(() => _questions.removeAt(i))),
                );
              },
            )),
            Row(children: [
              ElevatedButton.icon(onPressed: _addQuestion, icon: const Icon(Icons.add), label: const Text('Add question')),
              const SizedBox(width: 12),
              ElevatedButton.icon(onPressed: _saveSurvey, icon: const Icon(Icons.save), label: const Text('Save'))
            ])
          ],
        ),
      ),
    );
  }
}
