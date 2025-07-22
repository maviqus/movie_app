import 'package:flutter/widgets.dart';
import 'package:toastification/toastification.dart';

class ShowMessage {
  static void success({title = ''}) {
    toastification.show(
      title: Text(title),
      autoCloseDuration: Duration(seconds: 3),
      type: ToastificationType.success,
    );
  }

  static void error({title = ''}) {
    toastification.show(
      title: Text(title),
      autoCloseDuration: Duration(seconds: 3),
      type: ToastificationType.error,
      style: ToastificationStyle.flatColored,
    );
  }
}
