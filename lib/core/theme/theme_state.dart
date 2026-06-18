part of 'theme_cubit.dart';

abstract class ThemeState {
  const ThemeState();
}

class ThemeInitial extends ThemeState {
  const ThemeInitial();
}

class ThemeChanged extends ThemeState {
  final bool isDark;
  const ThemeChanged(this.isDark);
}
