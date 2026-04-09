import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_manager.dart';
import '../models/post_model.dart';

// ─── Contract ─────────────────────────────────────────────────────────────────

abstract class PostRemoteDataSource {
  Future<List<PostModel>> getPosts();
  Future<PostModel> addPost(PostModel post);
  Future<PostModel> updatePost(PostModel post);
  Future<PostModel> getPostById(int id);
  Future<void> deletePost(int id);
}

// ─── Implementation ───────────────────────────────────────────────────────────

/// Handles ALL Post HTTP calls via the global [ApiManager].
///
/// This class owns:
///   • Which endpoints to hit        → delegates to [AppConstants]
///   • How to serialize/deserialize  → delegates to [PostModel]
///
/// [ApiManager] is completely unaware of Posts — it only knows HTTP verbs.
class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final ApiManager apiManager;

  const PostRemoteDataSourceImpl({required this.apiManager});

  // ─── GET /posts ─────────────────────────────────────────────────────────────

  @override
  Future<List<PostModel>> getPosts() async {
    final data = await apiManager.get(AppConstants.postsEndpoint);
    return (data as List)
        .map((e) => PostModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ─── GET /posts/:id ──────────────────────────────────────────────────────────

  @override
  Future<PostModel> getPostById(int id) async {
    final data = await apiManager.get(AppConstants.postByIdEndpoint(id));
    return PostModel.fromJson(data as Map<String, dynamic>);
  }

  // ─── POST /posts ─────────────────────────────────────────────────────────────

  @override
  Future<PostModel> addPost(PostModel post) async {
    final data = await apiManager.post(
      AppConstants.postsEndpoint,
      body: post.toJson(),
    );
    return PostModel.fromJson(data as Map<String, dynamic>);
  }

  // ─── PUT /posts/:id ──────────────────────────────────────────────────────────

  @override
  Future<PostModel> updatePost(PostModel post) async {
    final data = await apiManager.put(
      AppConstants.postByIdEndpoint(post.id),
      body: post.toJson(),
    );
    return PostModel.fromJson(data as Map<String, dynamic>);
  }

  // ─── DELETE /posts/:id ───────────────────────────────────────────────────────

  @override
  Future<void> deletePost(int id) async {
    await apiManager.delete(AppConstants.postByIdEndpoint(id));
  }
}
