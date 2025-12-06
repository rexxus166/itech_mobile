// lib/services/quiz_service.dart
import 'package:iTech/models/api_response.dart';
import 'package:iTech/models/quiz.dart';
import 'package:iTech/models/quiz_attempt.dart';
import 'package:iTech/services/api_service.dart';

class QuizService {
  final ApiService _apiService = ApiService();

  Future<ApiResponse<List<Quiz>>> getQuizzes({
    String? search,
    String? category,
    String? difficulty,
  }) async {
    final Map<String, dynamic> queryParams = {};

    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    if (category != null && category != 'all') {
      queryParams['category'] = category;
    }
    if (difficulty != null && difficulty != 'all') {
      queryParams['difficulty'] = difficulty;
    }

    return await _apiService.get<List<Quiz>>(
      '/quizzes',
      queryParameters: queryParams,
      fromJson: (json) {
        if (json is List) {
          return json.map((item) => Quiz.fromJson(item)).toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<Quiz>> getQuizDetail(int id) async {
    return await _apiService.get<Quiz>(
      '/quizzes/$id',
      fromJson: (json) => Quiz.fromJson(json),
    );
  }

  Future<ApiResponse<Quiz>> startQuiz(int id) async {
    return await _apiService.get<Quiz>(
      '/quizzes/$id/start',
      fromJson: (json) => Quiz.fromJson(json['data'] ?? json),
    );
  }

  // lib/services/quiz_service.dart (Update bagian submitQuiz saja)

  Future<ApiResponse<QuizAttempt>> submitQuiz({
    required int quizId,
    required List<QuizAnswer>
    answers, // Parameter attemptId sudah kita hapus sebelumnya
  }) async {
    // === PERBAIKAN FORMAT DATA DISINI ===
    // Mengubah List menjadi Map { "question_id": answer_id }
    // Supaya Laravel bisa membacanya dengan benar: $request->answers[$question->id]

    final Map<String, dynamic> answersMap = {};
    for (var answer in answers) {
      final json = answer.toJson();
      // Pastikan key-nya adalah string ID pertanyaan, value-nya ID jawaban
      if (json['question_id'] != null && json['answer_id'] != null) {
        answersMap[json['question_id'].toString()] = json['answer_id'];
      }
    }

    return await _apiService.post<QuizAttempt>(
      '/quizzes/$quizId/submit',
      data: {
        'answers': answersMap, // Kirim Map, bukan List
      },
      fromJson: (json) => QuizAttempt.fromSubmitJson(json['data'] ?? json),
    );
  }

  Future<ApiResponse<Quiz>> getQuizResult(int id) async {
    return await _apiService.get<Quiz>(
      '/quizzes/$id/result',
      fromJson: (json) => Quiz.fromResultJson(json['data'] ?? json),
    );
  }

  Future<ApiResponse<List<QuizAttempt>>> getQuizHistory() async {
    return await _apiService.get<List<QuizAttempt>>(
      '/quiz-history',
      fromJson: (json) {
        if (json is List) {
          return json.map((item) => QuizAttempt.fromJson(item)).toList();
        }
        return [];
      },
    );
  }
}
