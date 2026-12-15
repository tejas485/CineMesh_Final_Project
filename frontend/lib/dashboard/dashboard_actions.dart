// lib/dashboard/dashboard_actions.dart
import 'dashboard_imports.dart';

class DashboardActionsHandler {
  /// Automated validation routing loop execution block
  static Future<void> pasteAndApplyKaggleTunnel(BuildContext context, VoidCallback onUpdate) async {
    final messenger = ScaffoldMessenger.of(context);

    messenger.showSnackBar(const SnackBar(
      backgroundColor: CinemaMeshTheme.fluidPurple,
      content: Text("Checking local CineMesh API Gateway connection..."),
    ));

    // The chat retry action should not launch the Kaggle workspace.
    // The dashboard will retry the local Gateway after this dialog is dismissed.
    messenger.showSnackBar(const SnackBar(
      content: Text("Start the local backend and API Gateway terminals, then retry chat."),
    ));
  }

  /// Processes contextual actions sent up from individual movie layout cards safely
  /// Injecting the X-Firebase-User-Token into header processing to remove service keys
  static Future<void> routeMovieInteraction({
    required BuildContext context,
    required String key,
    required int id,
    required String dataValue,
    required List<Map<String, dynamic>> chatHistory,
    required List<Map<String, dynamic>> localWatchLater,
    required String userUid,
    required VoidCallback onUpdate,
  }) async {
    if (key == "view_url") {
      final Uri url = Uri.parse(dataValue);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
      return;
    }

    Map<String, dynamic>? targetMovie;
    for (var chat in chatHistory.reversed) {
      final movies = chat["movies"] as List?;
      if (movies == null || movies.isEmpty) continue;

      for (var m in movies) {
        if (m is Map && m["id"] == id) {
          targetMovie = Map<String, dynamic>.from(m);
          break;
        }
      }
      if (targetMovie != null) break;
    }

    if (targetMovie == null) return;

    if (key == "watch_later") {
      if (!localWatchLater.any((m) => m["id"] == id)) {
        localWatchLater.add(targetMovie);
        onUpdate();
      }
    } else if (key == "bookmark") {
      await FirebaseFirestore.instance.collection('cinema_users').doc(userUid).set({
        'bookmarks': FieldValue.arrayUnion([targetMovie])
      }, SetOptions(merge: true));
    }
  }
}
