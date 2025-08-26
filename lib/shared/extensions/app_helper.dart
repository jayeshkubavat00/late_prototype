import 'dart:developer';

Future<bool> isOlderThan20Minutes(String timestamp) async {
  try {
    // Example input: "Timestamp(seconds=1756225012, nanoseconds=877000000)"
    final regex = RegExp(r"seconds=(\d+)");
    final match = regex.firstMatch(timestamp);

    if (match == null) {
      throw FormatException("Invalid Firestore timestamp string");
    }

    // Extract seconds and convert to DateTime
    int seconds = int.parse(match.group(1)!);
    DateTime givenTime = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);

    log("Trip Created Time ===> $givenTime");

    // Current time
    DateTime now = DateTime.now();

    // Difference
    Duration diff = now.difference(givenTime);

    bool result = diff.inMinutes >= 20;
    log("Check result: $result");

    return result;
  } catch (e) {
    log("Invalid timestamp format: $e");
    return false;
  }
}
