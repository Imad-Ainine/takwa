// Tests for Tajweed Learning
//
// Tests for Tajweed learning functionality.

import 'package:flutter_test/flutter_test.dart';
import 'package:takwa/features/quran_memorization/services/tajweed_learning_service.dart';

void main() {
  group('Tajweed Learning Service', () {
    setUp(() {
      // Service initializes with data
      TajweedLearningService.initialize();
    });

    test('Service has categories', () {
      final categories = TajweedLearningService.categories;
      expect(categories, isNotEmpty);
      expect(categories, contains('makharij'));
      expect(categories, contains('ghunnah'));
      expect(categories, contains('qalqalah'));
      expect(categories, contains('madd'));
      expect(categories, contains('tafkheem'));
      expect(categories, contains('laam_rules'));
      expect(categories, contains('nouani_qaida'));
    });

    test('Get rules by category returns rules', () {
      final makharijRules = TajweedLearningService.getRulesByCategory('makharij');
      expect(makharijRules, isNotEmpty);
      expect(makharijRules!.first.title, isNotEmpty);
    });

    test('Get rule by ID returns correct rule', () {
      final rule = TajweedLearningService.getRule('makharij-1');
      expect(rule, isNotNull);
      expect(rule!.id, equals('makharij-1'));
      expect(rule!.category, equals('makharij'));
    });

    test('Category descriptions are available', () {
      final descriptions = TajweedLearningService.categoryDescriptions;
      expect(descriptions, isNotEmpty);
      expect(descriptions['makharij'], isNotEmpty);
      expect(descriptions['ghunnah'], isNotEmpty);
    });

    test('Quiz questions are available', () {
      final questions = TajweedLearningService.getQuizQuestions();
      expect(questions, isNotEmpty);
      expect(questions.first.question, isNotEmpty);
      expect(questions.first.options, isNotEmpty);
    });

    test('Check answer returns correct result', () {
      final firstQuestion = TajweedLearningService.getQuizQuestions().first;
      final isCorrect = TajweedLearningService.checkAnswer(
        firstQuestion.id,
        firstQuestion.correctIndex,
      );
      expect(isCorrect, isTrue);
    });

    test('Check answer returns false for wrong answer', () {
      final firstQuestion = TajweedLearningService.getQuizQuestions().first;
      final isCorrect = TajweedLearningService.checkAnswer(
        firstQuestion.id,
        (firstQuestion.correctIndex + 1) % firstQuestion.options.length,
      );
      expect(isCorrect, isFalse);
    });

    test('Rules have required fields', () {
      final rule = TajweedLearningService.getRule('makharij-1');
      expect(rule, isNotNull);
      expect(rule!.id, isNotEmpty);
      expect(rule!.title, isNotEmpty);
      expect(rule!.description, isNotEmpty);
      expect(rule!.examples, isNotEmpty);
      expect(rule!.audioAsset, isNotEmpty);
    });

    test('Quiz questions have correct structure', () {
      final question = TajweedLearningService.getQuizQuestions().first;
      expect(question.id, isNotEmpty);
      expect(question.question, isNotEmpty);
      expect(question.options, hasLength(greaterThan(1)));
      expect(question.correctIndex, greaterThanOrEqualTo(0));
      expect(question.correctIndex, lessThan(question.options.length));
      expect(question.explanation, isNotEmpty);
    });
  });

  group('Tajweed Rule Data', () {
    test('TajweedRule has all required properties', () {
      const rule = TajweedRule(
        id: 'test',
        category: 'test',
        arabicName: 'اختبار',
        title: 'Test Rule',
        description: 'Test description',
        details: 'Test details',
        examples: [
          TajweedExample(
            text: 'Test',
            arabic: 'اختبار',
            rule: 'Test rule explanation',
          ),
        ],
        audioAsset: 'assets/test.mp3',
        isImportant: true,
      );

      expect(rule.id, equals('test'));
      expect(rule.category, equals('test'));
      expect(rule.arabicName, equals('اختبار'));
      expect(rule.title, equals('Test Rule'));
      expect(rule.description, equals('Test description'));
      expect(rule.details, equals('Test details'));
      expect(rule.examples, hasLength(1));
      expect(rule.audioAsset, equals('assets/test.mp3'));
      expect(rule.isImportant, isTrue);
    });

    test('TajweedExample has all required properties', () {
      const example = TajweedExample(
        text: 'Test text',
        arabic: 'اختبار',
        rule: 'Test explanation',
      );

      expect(example.text, equals('Test text'));
      expect(example.arabic, equals('اختبار'));
      expect(example.rule, equals('Test explanation'));
    });
  });
}
