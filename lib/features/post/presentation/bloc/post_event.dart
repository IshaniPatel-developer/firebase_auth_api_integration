import 'package:equatable/equatable.dart';
import '../../domain/entities/post_entity.dart';

abstract class PostEvent extends Equatable {
  const PostEvent();

  @override
  List<Object> get props => [];
}

class GetPostsEvent extends PostEvent {}

class AddPostEvent extends PostEvent {
  final PostEntity post;

  const AddPostEvent(this.post);

  @override
  List<Object> get props => [post];
}

class DeletePostEvent extends PostEvent {
  final int id;

  const DeletePostEvent(this.id);

  @override
  List<Object> get props => [id];
}
