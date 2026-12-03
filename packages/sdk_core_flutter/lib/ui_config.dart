class UIConfig {
  bool showIntroScreen = true;
  bool showCloseButton = true;
  bool canUpload = true;
  bool showPrimaryButton = true;

  // Optional constructor for custom configuration
  UIConfig({
    this.showIntroScreen = true,
    this.showCloseButton = true,
    this.canUpload = true,
    this.showPrimaryButton = true,
  });

  Map<String, dynamic> toJson() => {
        'showIntroScreen': showIntroScreen,
        'showCloseButton': showCloseButton,
        'canUpload': canUpload,
        'showPrimaryButton': showPrimaryButton,
      };
}
