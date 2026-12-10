abstract interface class NoticeDebugControls {
  bool get failNextLoad;
  bool get failNextSave;
  bool get emptyNextLoad;
  Duration? get delayNextLoad;

  set failNextLoad(bool value);
  set failNextSave(bool value);
  set emptyNextLoad(bool value);
  set delayNextLoad(Duration? value);
}
