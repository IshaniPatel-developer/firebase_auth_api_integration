import '../../domain/entities/post_entity.dart';

/// Data-layer model that extends [PostEntity].
/// Knows how to serialize/deserialize JSON.
class PostModel extends PostEntity {
  const PostModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.body,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id:     json['id']     as int,
      userId: json['userId'] as int,
      title:  json['title']  as String,
      body:   json['body']   as String,
    );
  }

  factory PostModel.fromEntity(PostEntity post) {
    return PostModel(
      id:     post.id,
      userId: post.userId,
      title:  post.title,
      body:   post.body,
    );
  }

  Map<String, dynamic> toJson() => {
        'id':     id,
        'userId': userId,
        'title':  title,
        'body':   body,
      };
}
