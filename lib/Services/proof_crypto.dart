import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Models/util.dart';

/// Identidad de este dispositivo: la clave privada nunca sale de aquí; solo se publica la pública.
class DeviceIdentity {
  DeviceIdentity(this.deviceId, this.keyPair, this.publicKey);
  final String deviceId;
  final SimpleKeyPair keyPair;
  final String publicKey; // base64
}

/// Código para comparar en persona: 30 cifras sacadas de la clave pública.
Future<String> securityCode(String publicKey) async {
  final hash = (await Sha256().hash(base64Decode(publicKey))).bytes;
  return [
    for (var i = 0; i < 30; i += 5)
      (hash.sublist(i, i + 5).fold<int>(0, (n, b) => n * 256 + b) % 100000).toString().padLeft(5, '0'),
  ].join(' ');
}

/// Foto cifrada lista para subir.
class SealedProof {
  SealedProof(this.bytes, this.keys);
  final Uint8List bytes;

  /// deviceId → clave de la foto envuelta para ese dispositivo.
  final Map<String, Map<String, String>> keys;
}

/// Cifrado de extremo a extremo de las pruebas: AES-256-GCM para la foto y X25519 para entregar
/// la clave de esa foto a cada dispositivo. El servidor solo ve datos que no puede abrir.
class ProofCrypto {
  static const _prefsKey = 'you_and_me_proof_identity_v1';

  final _x = X25519();
  final _aes = AesGcm.with256bits();
  Future<DeviceIdentity>? _identity;

  Future<DeviceIdentity> identity() => _identity ??= _load();

  Future<DeviceIdentity> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final pair = await _x.newKeyPairFromSeed(base64Decode(j['seed'] as String));
      return DeviceIdentity(j['deviceId'] as String, pair, base64Encode((await pair.extractPublicKey()).bytes));
    }
    final pair = await _x.newKeyPair();
    final deviceId = newId();
    await prefs.setString(_prefsKey, jsonEncode({'deviceId': deviceId, 'seed': base64Encode(await pair.extractPrivateKeyBytes())}));
    return DeviceIdentity(deviceId, pair, base64Encode((await pair.extractPublicKey()).bytes));
  }

  Future<SecretKey> _wrapKey(SimpleKeyPair mine, String theirPublic) async {
    final shared = await _x.sharedSecretKey(
        keyPair: mine, remotePublicKey: SimplePublicKey(base64Decode(theirPublic), type: KeyPairType.x25519));
    return Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(secretKey: shared, info: utf8.encode('youandme-proof-v1'));
  }

  /// [recipients]: deviceId → clave pública. [proofId] ata el cifrado a esta prueba.
  Future<SealedProof> seal(List<int> photo, Map<String, String> recipients, String proofId) async {
    final aad = utf8.encode(proofId);
    final contentKey = await _aes.newSecretKey();
    final box = await _aes.encrypt(photo, secretKey: contentKey, aad: aad);
    final raw = await contentKey.extractBytes();
    final keys = <String, Map<String, String>>{};
    for (final r in recipients.entries) {
      final ephemeral = await _x.newKeyPair();
      final wrapped = await _aes.encrypt(raw, secretKey: await _wrapKey(ephemeral, r.value), aad: aad);
      keys[r.key] = {
        'epk': base64Encode((await ephemeral.extractPublicKey()).bytes),
        'box': base64Encode(wrapped.concatenation()),
      };
    }
    return SealedProof(box.concatenation(), keys);
  }

  /// Devuelve la foto, o null si no se cifró para este dispositivo o los datos no cuadran.
  Future<Uint8List?> open(List<int> sealed, Map<String, Map<String, String>> keys, String proofId) async {
    final me = await identity();
    final mine = keys[me.deviceId];
    if (mine == null) return null;
    try {
      final aad = utf8.encode(proofId);
      SecretBox parse(List<int> b) => SecretBox.fromConcatenation(b, nonceLength: 12, macLength: 16);
      final contentKey = await _aes.decrypt(parse(base64Decode(mine['box']!)),
          secretKey: await _wrapKey(me.keyPair, mine['epk']!), aad: aad);
      return Uint8List.fromList(await _aes.decrypt(parse(sealed), secretKey: SecretKey(contentKey), aad: aad));
    } catch (_) {
      return null;
    }
  }
}
