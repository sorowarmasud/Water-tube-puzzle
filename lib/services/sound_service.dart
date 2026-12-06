import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundService {
  SoundService._internal();
  static final SoundService instance = SoundService._internal();

  static const String _soundPrefKey = 'sound_enabled';

  final AudioPlayer _sfxPlayer = AudioPlayer();
  bool _isEnabled = true;
  bool _initialized = false;

  bool get isEnabled => _isEnabled;

  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    _isEnabled = prefs.getBool(_soundPrefKey) ?? true;
    await _sfxPlayer.setPlayerMode(PlayerMode.lowLatency);
    _initialized = true;
  }

  Future<void> setEnabled(bool value) async {
    _isEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundPrefKey, value);
  }

  Future<void> toggle() async {
    await setEnabled(!_isEnabled);
  }

  Future<void> _playAsset(String relativePath) async {
    if (!_isEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(relativePath));
    } catch (_) {
      // সাউন্ড ফাইল না থাকলে বা ব্রাউজার অটোপ্লে ব্লক করলে অ্যাপ যেন ক্র্যাশ না করে
    }
  }

  Future<void> playSelect() => _playAsset('sounds/select.wav');
  Future<void> playPour() => _playAsset('sounds/pour.wav');
  Future<void> playWin() => _playAsset('sounds/win.wav');

  void dispose() {
    _sfxPlayer.dispose();
  }
}