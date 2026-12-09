/// 빌드 시 `--dart-define-from-file=config/app.json` 으로 주입되는 값.
/// 공유누리 인증키는 앱에 들어가지 않는다(서버에서만 사용).
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const mapTileUrl = String.fromEnvironment(
    'MAP_TILE_URL',
    defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );
  static const mapAttribution = String.fromEnvironment(
    'MAP_ATTRIBUTION',
    defaultValue: '© OpenStreetMap contributors',
  );

  /// `--dart-define=PREVIEW=true`: assets/preview/items.json(공유누리 응답 변환본)으로 화면을 본다.
  static const preview = bool.fromEnvironment('PREVIEW');

  static bool get hasBackend =>
      supabaseUrl.startsWith('https://') && !supabaseUrl.contains('<') && supabaseAnonKey.length > 20;

  static const appVersion = '1.0.0';
  static const userAgentPackage = 'kr.sajima.sajima';
}
