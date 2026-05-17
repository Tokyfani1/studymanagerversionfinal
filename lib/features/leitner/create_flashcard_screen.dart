import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_theme.dart';
import '../../models/flashcard_model.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/subject_provider.dart';
import '../../models/subject_model.dart';

class CreateFlashcardScreen extends ConsumerStatefulWidget {
  final String? preSelectedSubjectId;  // ← AJOUTER
  final String? preSelectedChapterId;  // ← AJOUTER
  
  const CreateFlashcardScreen({
    super.key,
    this.preSelectedSubjectId,
    this.preSelectedChapterId,
  });

  @override
  ConsumerState<CreateFlashcardScreen> createState() => _CreateFlashcardScreenState();
}

class _CreateFlashcardScreenState extends ConsumerState<CreateFlashcardScreen> {
  @override
  void initState() {
    super.initState();
    // Pré-sélectionner la matière
    _selectedSubjectId = widget.preSelectedSubjectId;
    _selectedChapterId = widget.preSelectedChapterId;
  }
  
  final _formKey = GlobalKey<FormState>();
  String? _selectedSubjectId;
  String? _selectedChapterId;
  CardType _selectedType = CardType.text;
  
  final _questionTextController = TextEditingController();
  final _answerTextController = TextEditingController();
  final _questionCodeController = TextEditingController();
  final _answerCodeController = TextEditingController();
  final _hintController = TextEditingController();
  
  File? _questionImage;
  File? _answerImage;
  double _blurIntensity = 5.0;
  
  final _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectProvider);
    Subject? selectedSubject;
    if (_selectedSubjectId != null && subjects.isNotEmpty) {
      try {
        selectedSubject = subjects.firstWhere((s) => s.id == _selectedSubjectId);
      } catch (e) {
        selectedSubject = subjects.first;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Créer une flashcard')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Sélection matière
            DropdownButtonFormField<String>(
              value: _selectedSubjectId,
              decoration: const InputDecoration(
                labelText: 'Matière',
                prefixIcon: Icon(Icons.book),
              ),
              items: subjects.map((s) => DropdownMenuItem(
                value: s.id,
                child: Text(s.name),
              )).toList(),
              onChanged: (val) => setState(() => _selectedSubjectId = val),
            ),
            
            const SizedBox(height: 16),
            
            // Sélection chapitre
            if (selectedSubject != null)
              DropdownButtonFormField<String>(
                value: _selectedChapterId,
                decoration: const InputDecoration(
                  labelText: 'Chapitre (optionnel)',
                  prefixIcon: Icon(Icons.menu_book),
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Sans chapitre')),
                  ...selectedSubject.chapters.map((c) => DropdownMenuItem(
                    value: c.id,
                    child: Text(c.name),
                  )),
                ],
                onChanged: (val) => setState(() => _selectedChapterId = val),
              ),
            
            const SizedBox(height: 20),
            
            // Type de carte
            const Text('Type de carte', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: CardType.values.map((type) => _buildTypeChip(type)).toList(),
            ),
            
            const SizedBox(height: 20),
            
            // Contenu selon le type
            ..._buildTypeSpecificFields(),
            
            const SizedBox(height: 24),
            
            // Bouton créer
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _createCard,
                icon: const Icon(Icons.save),
                label: const Text('Créer la flashcard', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(CardType type) {
    final isSelected = _selectedType == type;
    final labels = {
      CardType.text: 'Texte',
      CardType.imageToText: 'Image→Texte',
      CardType.textToImage: 'Texte→Image',
      CardType.codeCompletion: 'Code',
      CardType.blurredImage: 'Image floue',
      CardType.audio: 'Audio',
    };
    final icons = {
      CardType.text: Icons.text_fields,
      CardType.imageToText: Icons.image,
      CardType.textToImage: Icons.article,
      CardType.codeCompletion: Icons.code,
      CardType.blurredImage: Icons.blur_on,
      CardType.audio: Icons.volume_up,
    };

    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icons[type], size: 16, color: isSelected ? Colors.white : Colors.grey),
            const SizedBox(width: 4),
            Text(
              labels[type]!,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTypeSpecificFields() {
    switch (_selectedType) {
      case CardType.text:
        return [
          TextFormField(
            controller: _questionTextController,
            decoration: const InputDecoration(
              labelText: 'Question',
              prefixIcon: Icon(Icons.help_outline),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _answerTextController,
            decoration: const InputDecoration(
              labelText: 'Réponse',
              prefixIcon: Icon(Icons.lightbulb),
            ),
            maxLines: 3,
          ),
        ];

      case CardType.imageToText:
        return [
          _buildImagePicker('Image question', (file) => setState(() => _questionImage = file)),
          const SizedBox(height: 16),
          TextFormField(
            controller: _questionTextController,
            decoration: const InputDecoration(labelText: 'Question (optionnelle)'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _answerTextController,
            decoration: const InputDecoration(labelText: 'Réponse attendue'),
          ),
        ];

      case CardType.blurredImage:
        return [
          _buildImagePicker('Image à deviner', (file) => setState(() => _questionImage = file)),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Intensité du flou : '),
              Expanded(
                child: Slider(
                  value: _blurIntensity,
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: _blurIntensity.toStringAsFixed(0),
                  onChanged: (val) => setState(() => _blurIntensity = val),
                ),
              ),
              Text(_blurIntensity.toStringAsFixed(0)),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _hintController,
            decoration: const InputDecoration(labelText: 'Indice'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _answerTextController,
            decoration: const InputDecoration(labelText: 'Réponse'),
          ),
        ];

      case CardType.codeCompletion:
        return [
          TextFormField(
            controller: _questionCodeController,
            decoration: const InputDecoration(
              labelText: 'Code à compléter',
              hintText: '// TODO: Compléter la fonction...',
            ),
            maxLines: 5,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _answerCodeController,
            decoration: const InputDecoration(
              labelText: 'Code solution',
            ),
            maxLines: 5,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _answerTextController,
            decoration: const InputDecoration(labelText: 'Explication'),
            maxLines: 2,
          ),
        ];

      default:
        return [];
    }
  }

  Widget _buildImagePicker(String label, Function(File) onPicked) {
    return Column(
      children: [
        if (_questionImage != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(_questionImage!, height: 150, fit: BoxFit.contain),
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final picked = await _picker.pickImage(source: ImageSource.gallery);
                  if (picked != null) onPicked(File(picked.path));
                },
                icon: const Icon(Icons.photo_library),
                label: Text(label),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await _picker.pickImage(source: ImageSource.camera);
                if (picked != null) onPicked(File(picked.path));
              },
              icon: const Icon(Icons.camera_alt),
              label: const Text('Photo'),
            ),
          ],
        ),
      ],
    );
  }

  void _createCard() {
    if (_selectedSubjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une matière')),
      );
      return;
    }

    final card = Flashcard(
      id: const Uuid().v4(),
      subjectId: _selectedSubjectId!,
      chapterId: _selectedChapterId,
      type: _selectedType,
      questionText: _questionTextController.text.isNotEmpty ? _questionTextController.text : null,
      questionImagePath: _questionImage?.path,
      questionCode: _questionCodeController.text.isNotEmpty ? _questionCodeController.text : null,
      answerText: _answerTextController.text.isNotEmpty ? _answerTextController.text : null,
      answerCode: _answerCodeController.text.isNotEmpty ? _answerCodeController.text : null,
      hint: _hintController.text.isNotEmpty ? _hintController.text : null,
      blurIntensity: _blurIntensity,
    );

    ref.read(flashcardProvider.notifier).addCard(card);
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Flashcard créée !'),
        backgroundColor: AppTheme.secondaryColor,
      ),
    );
  }
}