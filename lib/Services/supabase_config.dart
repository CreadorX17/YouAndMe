/// Datos públicos del proyecto. La clave "publishable" está pensada para ir en la app:
/// la seguridad real la ponen las políticas del servidor (RLS), no esta clave.
abstract final class SupabaseConfig {
  static const url = 'https://vfssjbucgkbctpehvatd.supabase.co';
  static const publishableKey = 'sb_publishable_R5Qet_MCUkh4kn_BK1jsog_NGY2_wuU';

  /// Dirección a la que vuelve el inicio de sesión con Google en móvil.
  static const mobileRedirect = 'io.supabase.youandme://login-callback/';
}
