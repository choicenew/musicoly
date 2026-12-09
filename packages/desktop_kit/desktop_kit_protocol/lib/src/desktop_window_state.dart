class DesktopWindowState {
  final bool isMiniPlayerActive;
  final bool isAlwaysOnTop;
  final double windowOpacity;

  const DesktopWindowState({
    this.isMiniPlayerActive = false,
    this.isAlwaysOnTop = false,
    this.windowOpacity = 0.95,
  });
}
