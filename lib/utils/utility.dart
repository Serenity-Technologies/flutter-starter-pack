import 'dart:io';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:serenity_technologies/constants/app_string.dart';
import 'package:serenity_technologies/enums/enum_type.dart';
import 'package:serenity_technologies/extensions/string_extension.dart';
import 'package:serenity_technologies/global/k_size.dart';
import 'package:serenity_technologies/utils/app_colors.dart';
import 'package:serenity_technologies/utils/dimens.dart';
import 'package:serenity_technologies/utils/styles/app_decoration.dart';
import 'package:serenity_technologies/widgets/common/ayush_text_btn.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'styles/app_text_style.dart';

abstract class AppUtility {
  /// _Logger
  static final _logger = TalkerFlutter.init();
  static void log(dynamic message, {LogType? tag}) {
    switch (tag) {
      case LogType.error:
        _logger.error(message);
        break;
      case LogType.verbose:
        _logger.verbose(message);
        break;
      case LogType.info:
        _logger.info(message);
        break;
      case LogType.debug:
        _logger.debug(message);
        break;
      case LogType.critical:
        _logger.critical(message);
        break;
      default:
        _logger.warning(message);
        break;
    }
  }

  /// Close any open snack bar.
  static void closeSnackBar() {
    if (Get.isSnackbarOpen) Get.back<void>();
  }

  /// Close any open dialog.
  static void closeDialog() {
    if (Get.isDialogOpen ?? false) Get.back<void>();
  }

  /// Close any open bottom sheet.
  static void closeBottomSheet() {
    if (Get.isBottomSheetOpen ?? false) Get.back<void>();
  }

  static void closeFocus() {
    if (FocusManager.instance.primaryFocus!.hasFocus) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  /// Show Loading Dialog

  static void showLoadingDialog({
    double? value,
    bool? barrierDismissible,
    String? message,
  }) {
    closeSnackBar();
    closeDialog();
    Get.dialog(
      PopScope(
        onPopInvoked: (_) async => false,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: Container(
              padding: Dimens.edgA16,
              margin: Dimens.edgA16,
              decoration: BoxDecoration(
                color: Theme.of(Get.context!).dialogTheme.backgroundColor,
                borderRadius: BorderRadius.circular(Dimens.r8),
              ),
              constraints: BoxConstraints(
                maxWidth: Dimens.screenWidth / 2.8,
                maxHeight: Dimens.screenHeight,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  Dimens.boxHeight12,
                  Text(
                    message ?? AppString.pleaseWait,
                    style: AppStyles.style14Normal.copyWith(
                      color: Theme.of(Get.context!).textTheme.bodyLarge!.color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: barrierDismissible ?? false,
      name: 'loading_dialog',
      navigatorKey: GlobalKey<NavigatorState>(),
    );
  }

  static void showSimpleDialog({
    required Widget child,
    bool barrierDismissible = false,
    double? height,
    double? width,
  }) {
    closeSnackBar();
    closeDialog();
    Get.dialog(
      ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: Dimens.screenHeight / 5,
          maxHeight: height ?? Dimens.screenHeight / 5,
          maxWidth: width ?? Dimens.screenWidth / 1.2,
        ),
        child: Container(
          margin: kDefaultPadding,
          padding: kDefaultPadding,
          child: Align(
            alignment: Alignment.center,
            child: Material(
              type: MaterialType.card,
              color: Theme.of(Get.context!).dialogBackgroundColor,
              elevation: 5,
              borderRadius: BorderRadius.all(
                Radius.circular(Dimens.r15),
              ),
              child: child.paddingAll(Dimens.f12),
            ),
          ),
        ),
      ),
      barrierDismissible: barrierDismissible,
      barrierColor: AppColors.lightPrimaryColor.withOpacity(0.2),
      name: 'simple_dialog',
    );
  }

  static void showError(String message) {
    closeSnackBar();
    closeDialog();
    closeBottomSheet();
    if (message.isEmpty) return;
    Get.rawSnackbar(
      messageText: Text(
        message,
        style: AppStyles.style14Bold.copyWith(color: AppColors.lightWhiteColor),
      ),
      snackPosition: SnackPosition.TOP,
      mainButton: TextButton(
        onPressed: () {
          if (Get.isSnackbarOpen) {
            Get.back<void>();
          }
        },
        child: Text(
          AppString.okay,
          style: AppStyles.style14Bold.copyWith(color: AppColors.lightWhiteColor),
        ),
      ),
      backgroundColor: AppColors.lightErrorColor,
      margin: kDefaultPadding,
      borderRadius: Dimens.r15,
      snackStyle: SnackStyle.FLOATING,
    );
  }

  /// Show No Internet Dialog

  static void showNoInternetDialog(Function()? onRetry) {
    closeDialog();
    Get.dialog<void>(
      PopScope(
        onPopInvoked: (_) async => false,
        child: Scaffold(
          body: Padding(
            padding: Dimens.edgA16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: Dimens.screenWidth * 0.75,
                  height: Dimens.screenWidth * 0.75,
                ),
                Dimens.boxHeight16,
                Text(
                  'No Internet!',
                  textAlign: TextAlign.center,
                  style: AppStyles.style24Bold.copyWith(
                    color: AppColors.lightErrorColor,
                  ),
                ),
                Dimens.boxHeight20,
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
      name: 'no_internet_dialog',
    );
  }

  // Show BottomSheet
  static void showBottomSheet({
    required Widget child,
    double? borderRadius,
    MainAxisAlignment? mainAxisAlignment,
    CrossAxisAlignment? crossAxisAlignment,
    bool? isScrollControlled,
    bool isDismissible = true,
  }) {
    closeBottomSheet();
    Get.bottomSheet(
      PopScope(
        canPop: true,
        child: Padding(
          padding: Dimens.edgA10,
          child: Column(
            mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.start,
            crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Ink(
                  height: 10,
                  width: 80,
                  decoration: AppDecoration.roundedBoxDecoration(Get.context!).copyWith(color: AppColors.lightGrayColor),
                ),
              ),
              Dimens.boxHeight16,
              child
            ],
          ),
        ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(borderRadius ?? kDefaultPaddingValue),
          topRight: Radius.circular(borderRadius ?? kDefaultPaddingValue),
        ),
      ),
      isScrollControlled: isScrollControlled ?? false,
      backgroundColor: Theme.of(Get.context!).bottomSheetTheme.modalBackgroundColor,
      elevation: 0.0,
      enterBottomSheetDuration: const Duration(milliseconds: 200),
      exitBottomSheetDuration: Duration.zero,
      useRootNavigator: true,
      isDismissible: isDismissible,
      enableDrag: false,
    );
  }

  //show general dialog
  static void showGeneralDialog({
    List<Widget> children = const <Widget>[],
    double? height,
    double? width,
    MainAxisAlignment? mainAxisAlignment,
    CrossAxisAlignment? crossAxisAlignment,
  }) {
    Get.generalDialog(
      barrierColor: Colors.black.withOpacity(0.5),
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
        return Align(
          alignment: Alignment.topCenter,
          child: Container(
            padding: kDefaultPadding,
            decoration: BoxDecoration(
              color: AppColors.lightScafoldBgColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8.0,
                  spreadRadius: 2.0,
                ),
              ],
            ),
            width: width ?? MediaQuery.of(context).size.width,
            height: height ?? MediaQuery.of(context).size.height / 2.5,
            child: Material(
              color: AppColors.lightScafoldBgColor,
              child: Column(
                crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.start,
                mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: children,
              ),
            ),
          ),
        );
      },
      transitionBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: const Offset(0, 0),
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          )),
          child: child,
        );
      },
    );
  }

  /// Show SnackBar

  static void showSnackBar(String message, SnackType type, {int? duration}) {
    closeSnackBar();
    closeDialog();
    Get.showSnackbar(
      GetSnackBar(
        margin: EdgeInsets.zero,
        overlayBlur: 0.2,
        borderRadius: 0,
        padding: Dimens.edgeV16H12,
        snackStyle: SnackStyle.FLOATING,
        snackPosition: SnackPosition.TOP,
        borderWidth: 0,
        messageText: Text(
          message.trimLeft().trim().toCapitalFirst,
          maxLines: 4,
          style: AppStyles.style13Bold.copyWith(
            color: renderTextColor(type),
          ),
        ),
        icon: Icon(
          renderIcon(type),
          color: renderIconColor(type),
          size: Dimens.f20,
        ),
        mainButton: Padding(
          padding: Dimens.edgeH8,
          child: AyushTextButton(
            onTap: closeSnackBar,
            label: AppString.ok.toUpperCase(),
            textColor: Colors.white,
          ),
        ),
        shouldIconPulse: false,
        backgroundColor: type == SnackType.error ? AppColors.lightErrorColor : Theme.of(Get.context!).snackBarTheme.backgroundColor!,
        dismissDirection: DismissDirection.horizontal,
        duration: Duration(seconds: duration ?? 3),
      ),
    );
  }

  /// Render Text Color
  static Color renderTextColor(SnackType type) {
    return Theme.of(Get.context!).snackBarTheme.contentTextStyle!.color!;
  }

  /// Render Icon Color
  static Color renderIconColor(SnackType type) {
    if (type == SnackType.success) {
      return AppColors.lightWhiteColor;
    }
    return Theme.of(Get.context!).snackBarTheme.contentTextStyle!.color!;
  }

  /// Render Icon
  static IconData renderIcon(SnackType type) {
    if (type == SnackType.success) {
      return CupertinoIcons.checkmark_alt_circle_fill;
    }

    return CupertinoIcons.info_circle_fill;
  }

  /// --------------------------------------------------------------------------

  static void printLog(message) {
    debugPrint("=======================================================================");
    debugPrint(message.toString(), wrapWidth: 1024);
    debugPrint("=======================================================================");
  }

  /// --------------------------------------------------------------------------

  /// Open Url
  static Future<void> openUrl(String url) async {
    try {
      if (!await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      )) {
        showError("Couldn't launch url");
      }
    } catch (e) {
      showError("Couldn't launch url");
    }
  }

  /// Random String
  static String generateUid(int length) {
    const chars = 'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890@!%&_';
    var rnd = Random();

    return String.fromCharCodes(
      Iterable.generate(
        16,
        (_) => chars.codeUnitAt(rnd.nextInt(chars.length)),
      ),
    );
  }

  static bool isNetwork(String url) {
    if (url.contains("https") || url.contains("http")) return true;
    return false;
  }

  static String generateRandomString(int length) {
    const _chars = 'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
    Random _rnd = Random();

    return String.fromCharCodes(
        Iterable.generate(length, (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length))
        )
    );
  }

  static String getPlatform(){
    return "${Platform.localeName} ${Platform.operatingSystem} ${Platform.operatingSystemVersion}";
    // if (Platform.isAndroid) {
    //   return 'Android';
    // } else if (Platform.isIOS) {
    //   return 'iOS';
    // } else if (Platform.isWindows) {
    //   return 'Windows';
    // }
    // else if(Platform.isLinux){
    //   return 'Linux';
    // }
    // else if(Platform.isMacOS){
    //   return 'MacOS';
    // }
    // else if(Platform.isFuchsia){
    //   return 'Fuchsia';
    // }
    // else{
    //   return 'Unknown';
    // }
  }

  static String shortenText(String text, {int textLength = 20}) {
    return text.length > textLength ? '${text.substring(0, textLength)}...' : text;
  }

  static void showCustomizedSnackbar(BuildContext? context, String message, IconData icon) {
    final snackBar = SnackBar(
      content: Row(
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ],
      ),
      duration: const Duration(seconds: 3),
      backgroundColor: Colors.blueGrey[700],
      // Custom background color
      behavior: SnackBarBehavior.floating,
      // Makes the snackbar float above content
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      // Margin when floating
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      // Inner padding
      elevation: 6.0,
    );
    ScaffoldMessenger.of(context ?? Get.context!).showSnackBar(snackBar);
  }

  static void showSnackbarWithAction(BuildContext? context,
      String message,
      String actionLabel,
      VoidCallback onActionPressed,) {
    final snackBar = SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 5), // Longer duration for actions
      action: SnackBarAction(
        label: actionLabel,
        textColor: Colors.yellow, // Customize action text color
        onPressed: () {
          // Code to execute when the action is pressed
          onActionPressed();
          ScaffoldMessenger.of(context ?? Get.context!).hideCurrentSnackBar(
              reason: SnackBarClosedReason.action); // Optionally hide on action
        },
      ),
    );
    ScaffoldMessenger.of(context ?? Get.context!).showSnackBar(snackBar);
  }

// Success Message
  static void showSuccessSnackbar({BuildContext? context, required String message}) {
    _showStyledSnackbar(
      context,
      message,
      icon: Icons.check_circle,
      backgroundColor: Colors.green[700]!,
      iconColor: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  static void showSWWErrorSnackbar() {
    showErrorSnackbar(message: 'Something went wrong');
  }
// Error Message
  static void showErrorSnackbar({BuildContext? context, required String message}) {
    _showStyledSnackbar(
      context,
      message,
      icon: Icons.error,
      backgroundColor: Colors.red[700]!,
      iconColor: Colors.white,
      duration: const Duration(seconds: 5),
    );
  }

// Warning Message
  static void showWarningSnackbar({BuildContext? context, required String message}) {
    _showStyledSnackbar(
      context,
      message,
      icon: Icons.warning,
      backgroundColor: Colors.orange[700]!,
      iconColor: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }

// Info Message
  static void showInfoSnackbar({BuildContext? context, required String message}) {
    _showStyledSnackbar(
      context,
      message,
      icon: Icons.info,
      backgroundColor: Colors.blue[700]!,
      iconColor: Colors.white,
      duration: const Duration(seconds: 5),
    );
  }

// Action Required Message
  static void showActionSnackbar({
    BuildContext? context,
    required String message,
    required String actionLabel,
    required VoidCallback onActionPressed,
  }) {
    _showStyledSnackbarWithAction(
      context,
      message,
      actionLabel,
      onActionPressed,
      icon: Icons.notifications,
      backgroundColor: Colors.indigo[600]!,
      iconColor: Colors.white,
      actionColor: Colors.yellow,
      duration: const Duration(seconds: 5),
    );
  }

// Network/Loading Message
  static void showNetworkSnackbar({BuildContext? context, required String message}) {
    _showStyledSnackbar(
      context,
      message,
      icon: Icons.cloud_queue,
      backgroundColor: Colors.purple[600]!,
      iconColor: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }

// Helper method for basic styled snackbars
  static void _showStyledSnackbar(
      BuildContext? context,
      String message, {
        required IconData icon,
        required Color backgroundColor,
        required Color iconColor,
        required Duration duration,
      }) {
    final snackBar = SnackBar(
      content: Row(
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      duration: duration,
      backgroundColor: backgroundColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      elevation: 10.0,
    );
    ScaffoldMessenger.of(context ?? Get.context!).showSnackBar(snackBar);
  }

// Helper method for snackbars with actions
  static void _showStyledSnackbarWithAction(
      BuildContext? context,
      String message,
      String actionLabel,
      VoidCallback onActionPressed, {
        required IconData icon,
        required Color backgroundColor,
        required Color iconColor,
        required Color actionColor,
        required Duration duration,
      }) {
    final snackBar = SnackBar(
      content: Row(
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      duration: duration,
      backgroundColor: backgroundColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      elevation: 6.0,
      action: SnackBarAction(
        label: actionLabel,
        textColor: actionColor,
        onPressed: () {
          onActionPressed();
          ScaffoldMessenger.of(context ?? Get.context!)
              .hideCurrentSnackBar(reason: SnackBarClosedReason.action);
        },
      ),
    );
    ScaffoldMessenger.of(context ?? Get.context!).showSnackBar(snackBar);
  }

  static void showAlertDialog(BuildContext context, {
    required String title,
    required String content,
    String confirmButtonText = "OK",
    VoidCallback? onConfirm,
  }) {
    // Using Flutter's built-in showDialog
    showDialog(
      context: context,
      barrierDismissible: false, // User must tap button to close
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: <Widget>[
            TextButton(
              child: Text(confirmButtonText),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Dismiss dialog
                onConfirm?.call(); // Call the callback if provided
              },
            ),
          ],
        );
      },
    );
  }

// --- 2. Simple Dialog (List of choices) ---
  static Future<String?> showSimpleDialog2(BuildContext context, {
    required String title,
    required List<String> options,
  }) async {
    return await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return SimpleDialog(
          title: Text(title),
          children: options.map((option) {
            return SimpleDialogOption(
              onPressed: () {
                Navigator.of(dialogContext).pop(option); // Return selected option
              },
              child: Text(option),
            );
          }).toList(),
        );
      },
    );
  }

// --- 3. Confirmation Dialog (Yes/No) ---
  static Future<bool?> showConfirmationDialog(BuildContext context, {
    required String title,
    required String content,
    String confirmText = "Yes",
    String cancelText = "No",
  }) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: <Widget>[
            TextButton(
              child: Text(cancelText),
              onPressed: () {
                Navigator.of(dialogContext).pop(false); // Return false (cancelled)
              },
            ),
            TextButton(
              child: Text(confirmText),
              onPressed: () {
                Navigator.of(dialogContext).pop(true); // Return true (confirmed)
              },
            ),
          ],
        );
      },
    );
  }

// --- 4. Custom Dialog ---
  static void showCustomDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog( // Base Dialog widget
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          elevation: 5,
          backgroundColor: Colors.transparent, // To make container's shape visible
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10.0,
                  offset: Offset(0.0, 10.0),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min, // To make the dialog compact
              children: <Widget>[
                const Text(
                  "Custom Dialog",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 15),
                const Text(
                  "This is a dialog with a completely custom layout. You can put any widgets here!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 22),
                Align(
                  alignment: Alignment.bottomRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop(); // To close the dialog
                    },
                    child: const Text("CLOSE", style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

// --- 5. Date Picker Dialog ---
  static Future<DateTime?> showAppDatePicker(BuildContext context) async {
    return await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000), // The earliest allowable date
      lastDate: DateTime(2101),  // The latest allowable date
      helpText: 'Select a Date', // Optional
      // You can customize colors and themes via Theme or builder
    );
  }

// --- 6. Time Picker Dialog ---
  static Future<TimeOfDay?> showAppTimePicker(BuildContext context) async {
    return await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      helpText: 'Select a Time', // Optional
      // You can customize colors and themes via Theme or builder
    );
  }

// --- 7. Full-Screen Dialog ---
  static void showAppFullScreenDialog(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Full-Screen Dialog'),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'This is a full-screen dialog.',
                    style: TextStyle(fontSize: 20),
                  ),
                  SizedBox(height: 20),
                  Text('It behaves like a new page but is presented modally.'),
                  SizedBox(height: 30),
                  // Add your complex form or content here
                ],
              ),
            ),
          ),
        );
      },
      fullscreenDialog: true, // This is the key property
    ));
  }
}
