import 'package:test/test.dart';

import 'support/build.dart';

const _tag = '''
class Tag {
  final String label;

  Tag(this.label);

  Map<String, dynamic> toJson() => {'label': label};
}
''';

const _plain = '''
class Plain {
  final String label;

  Plain(this.label);
}
''';

/// `toJson` comes from a mixin, as in a Freezed Model.
const _post = '''
import 'plain.dart';
import 'tag.dart';

mixin PostJson {
  int get id;
  Tag get tag;

  Map<String, Object?> toJson() => {'id': id, 'tag': tag.toJson()};
}

class Post with PostJson {
  @override
  final int id;
  @override
  final Tag tag;
  final Plain plain;

  Post({required this.id, required this.tag, required this.plain});
}
''';

Future<Build> _build(List<String> annotations) => Build.of({
  'lib/tag.dart': _tag,
  'lib/plain.dart': _plain,
  'lib/post.dart': _post,
  'test/fixtures.dart': fixtures(['post.dart', 'plain.dart'], annotations),
});

void main() {
  test('a Model with toJson gets a JSON Factory', () async {
    final build = await _build(['@FixtureFor(Post)']);

    final output = await build.run('''
  final (post, json) = PostFixture.factory().makeWithJson();
  print(json['id'] == post.id && (json['tag'] as Map)['label'] == post.tag.label);
  print(TagFixture.factory().makeJson().keys);
  print(PlainFixture.factory() is JsonFixtureFactory);
''');

    expect(output, 'true\n(label)\nfalse');
  });

  test('hasJson: false leaves the JSON out', () async {
    final build = await _build(['@FixtureFor(Post, hasJson: false)']);

    final output = await build.run('''
  print(PostFixture.factory() is JsonFixtureFactory);
  print(TagFixture.factory() is JsonFixtureFactory);
''');

    expect(output, 'false\ntrue');
  });

  test('hasJson: true needs toJson', () async {
    final build = await _build(['@FixtureFor(Plain, hasJson: true)']);

    expect(build.errors, contains('needs a `toJson` method'));
  });
}
