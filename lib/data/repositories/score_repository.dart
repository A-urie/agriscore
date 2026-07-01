import '../models/score_model.dart';
import '../services/api_service.dart';

class ScoreRepository {
  final ApiService _api;

  ScoreRepository(this._api);

  Future<ScoreModel> getScore(String agriculteurId) async {
    final response = await _api.get('/scores/$agriculteurId');
    return ScoreModel.fromJson(response.data);
  }

  Future<List<ScoreModel>> getScoreHistory(String agriculteurId) async {
    final response =
        await _api.get('/scores/$agriculteurId/history');
    final list = response.data as List;
    return list.map((e) => ScoreModel.fromJson(e)).toList();
  }

  Future<ScoreModel> requestRecalculation(String agriculteurId) async {
    final response =
        await _api.post('/scores/$agriculteurId/recalculate');
    return ScoreModel.fromJson(response.data);
  }
}
