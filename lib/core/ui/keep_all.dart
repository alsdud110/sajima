/// 한글 문단이 단어 중간에서 끊기지 않게 한다(CSS `word-break: keep-all` 흉내).
///
/// Flutter는 한글을 글자 단위로도 줄바꿈하고 `keep-all` 옵션이 없다. 그래서 단어 안 글자 사이에
/// 줄바꿈 금지 문자(U+2060 WORD JOINER, 폭 0)를 넣어 띄어쓰기에서만 줄이 바뀌게 한다.
/// 줄바꿈 위치를 `\n`으로 박지 않으므로 기기 글자 크기·화면 폭이 달라도 자연스럽게 흐른다.
String keepAll(String text) {
  final out = StringBuffer();
  String? prev;
  for (final ch in text.runes.map(String.fromCharCode)) {
    if (prev != null && !_isBreak(prev) && !_isBreak(ch)) out.write('\u2060');
    out.write(ch);
    prev = ch;
  }
  return out.toString();
}

bool _isBreak(String ch) => ch == ' ' || ch == '\n' || ch == '\t';

/// [keepAll]이 넣은 줄바꿈 금지 문자를 뺀다. 화면에서 복사해 붙여 넣은 글(검색어 등)에 섞여 들어올 수 있다.
String stripKeepAll(String text) => text.replaceAll('\u2060', '');
