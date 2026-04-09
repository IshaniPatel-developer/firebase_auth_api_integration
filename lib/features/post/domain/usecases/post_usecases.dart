import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_entity.dart';
import '../repositories/post_repository.dart';

// ─── Get Posts ────────────────────────────────────────────────────────────────

class GetPostsUseCase implements UseCase<List<PostEntity>, NoParams> {
  final PostRepository repository;
  GetPostsUseCase(this.repository);

  @override
  Future<Either<Failure, List<PostEntity>>> call(NoParams params) =>
      repository.getPosts();
}

// ─── Add Post ─────────────────────────────────────────────────────────────────

class AddPostUseCase implements UseCase<PostEntity, PostParams> {
  final PostRepository repository;
  AddPostUseCase(this.repository);

  @override
  Future<Either<Failure, PostEntity>> call(PostParams params) =>
      repository.addPost(params.post);
}

// ─── Delete Post ──────────────────────────────────────────────────────────────

class DeletePostUseCase implements UseCase<void, DeletePostParams> {
  final PostRepository repository;
  DeletePostUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeletePostParams params) =>
      repository.deletePost(params.id);
}

// ─── Params ───────────────────────────────────────────────────────────────────

class PostParams {
  final PostEntity post;
  const PostParams({required this.post});
}

class DeletePostParams {
  final int id;
  const DeletePostParams({required this.id});
}
