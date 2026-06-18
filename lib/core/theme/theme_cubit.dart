import 'package:flutter_bloc/flutter_bloc.dart';
import '../helpers/shared_pref_helper.dart';

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(const ThemeInitial()) {
    loadSavedTheme();
  }

  bool _isDark = false;
  bool get isDark => _isDark;

  static const String _themeKey = 'isDarkMode';

  Future<void> loadSavedTheme() async {
    final hasThemePref = await SharedPrefHelper.containsKey(_themeKey);
    if (hasThemePref) {
      _isDark = await SharedPrefHelper.getBool(_themeKey);
    } else {
      _isDark = false;
      await SharedPrefHelper.setData(_themeKey, false);
    }
    emit(ThemeChanged(_isDark));
  }

  void toggleTheme() async {
    _isDark = !_isDark;
    await SharedPrefHelper.setData(_themeKey, _isDark);
    emit(ThemeChanged(_isDark));
  }

  void setTheme(bool isDarkTheme) async {
    _isDark = isDarkTheme;
    await SharedPrefHelper.setData(_themeKey, _isDark);
    emit(ThemeChanged(_isDark));
  }
}
