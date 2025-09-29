import 'package:intl/intl.dart';

abstract class DateFormatter {
  /// Formats a DateTime to a human-readable relative time string for both past and future dates.
  /// e.g., "just now", "2 minutes ago", "Yesterday", "in 5 minutes", "Tomorrow", "next Tuesday"
  ///
  /// [dateTime]: The DateTime object to format.
  /// [numericDates]: If true, uses numeric dates (e.g., "1 day ago", "in 1 day")
  ///                 instead of words (e.g., "Yesterday", "Tomorrow").
  static String formatTimeAgo(DateTime dateTime, {bool numericDates = false}) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds.abs() <
        5) { // Handle "just now" for very recent past or future
      return "just now";
    }

    if (dateTime.isBefore(now)) {
      // It's a past date
      if (difference.inSeconds < 60) {
        return "${difference.inSeconds} second${difference.inSeconds == 1
            ? ''
            : 's'} ago";
      } else if (difference.inMinutes < 60) {
        return "${difference.inMinutes} minute${difference.inMinutes == 1
            ? ''
            : 's'} ago";
      } else if (difference.inHours < 24) {
        return "${difference.inHours} hour${difference.inHours == 1
            ? ''
            : 's'} ago";
      } else if (difference.inDays == 1 && !numericDates) {
        final yesterday = now.subtract(const Duration(days: 1));
        if (dateTime.year == yesterday.year &&
            dateTime.month == yesterday.month &&
            dateTime.day == yesterday.day) {
          return "Yesterday at ${DateFormat.jm().format(dateTime.toLocal())}";
        }
      } else if (difference.inDays < 7) {
        if (numericDates) {
          return "${difference.inDays} day${difference.inDays == 1
              ? ''
              : 's'} ago";
        } else {
          return "${DateFormat('EEEE').format(
              dateTime.toLocal())} at ${DateFormat.jm().format(
              dateTime.toLocal())}"; // "Tuesday at 5:00 PM"
        }
      } else if (dateTime.year == now.year) {
        return "${DateFormat.MMMd().format(dateTime.toLocal())} at ${DateFormat
            .jm().format(dateTime.toLocal())}"; // "Sep 10 at 5:00 PM"
      } else {
        return "${DateFormat.yMMMd().format(dateTime.toLocal())} at ${DateFormat
            .jm().format(dateTime.toLocal())}"; // "Sep 10, 2022 at 5:00 PM"
      }
    } else {
      // It's a future date
      final futureDifference = dateTime.difference(now); // Positive difference

      if (futureDifference.inSeconds < 60) {
        return "in ${futureDifference.inSeconds} second${futureDifference
            .inSeconds == 1 ? '' : 's'}";
      } else if (futureDifference.inMinutes < 60) {
        return "in ${futureDifference.inMinutes} minute${futureDifference
            .inMinutes == 1 ? '' : 's'}";
      } else if (futureDifference.inHours < 24) {
        return "in ${futureDifference.inHours} hour${futureDifference.inHours ==
            1 ? '' : 's'}";
      } else if (futureDifference.inDays == 1 && !numericDates) {
        final tomorrow = now.add(const Duration(days: 1));
        if (dateTime.year == tomorrow.year &&
            dateTime.month == tomorrow.month &&
            dateTime.day == tomorrow.day) {
          return "Tomorrow at ${DateFormat.jm().format(dateTime.toLocal())}";
        }
      } else if (futureDifference.inDays < 7) {
        if (numericDates) {
          return "in ${futureDifference.inDays} day${futureDifference.inDays ==
              1 ? '' : 's'}";
        } else {
          // Could say "next Tuesday" or just the day name if it's clear enough
          return "on ${DateFormat('EEEE').format(
              dateTime.toLocal())} at ${DateFormat.jm().format(
              dateTime.toLocal())}"; // "on Tuesday at 5:00 PM"
        }
      } else if (dateTime.year == now.year) {
        return "on ${DateFormat.MMMd().format(
            dateTime.toLocal())} at ${DateFormat.jm().format(
            dateTime.toLocal())}"; // "on Sep 10 at 5:00 PM"
      } else {
        return "on ${DateFormat.yMMMd().format(
            dateTime.toLocal())} at ${DateFormat.jm().format(
            dateTime.toLocal())}"; // "on Sep 10, 2024 at 5:00 PM"
      }
    }
    // Fallback for cases not explicitly handled (should be rare)
    return DateFormat.yMMMd().add_jm().format(dateTime.toLocal());
  }

  /// Formats a DateTime to a simple human-readable date and time string.
  /// e.g., "September 10, 2023, 5:30 PM"
  static String formatFullDateTime(DateTime dateTime) {
    return DateFormat.yMMMMd().add_jm().format(dateTime.toLocal());
  }

  /// Formats a DateTime to a human-readable date string.
  /// e.g., "September 10, 2023"
  static String formatFullDate(DateTime dateTime) {
    return DateFormat.yMMMMd().format(dateTime.toLocal());
  }

  /// Formats a DateTime to a human-readable time string.
  /// e.g., "5:30 PM"
  static String formatTimeOnly(DateTime dateTime) {
    return DateFormat.jm().format(dateTime.toLocal());
  }

  /// Formats a date range for humans
  /// e.g., "Sep 10 - Sep 12, 2023" or "Sep 10, 2023 - Jan 5, 2024"
  static String formatDateRange(DateTime start, DateTime end) {
    final now = DateTime.now();
    final localStart = start.toLocal();
    final localEnd = end.toLocal();
    String startFormat;
    String endFormat;

    // Determine start date format
    if (localStart.year == now.year) {
      startFormat = DateFormat.MMMd().format(localStart); // "Sep 10"
    } else {
      startFormat = DateFormat.yMMMd().format(localStart); // "Sep 10, 2022"
    }

    // Determine end date format
    if (localEnd.year == localStart.year) {
      if (localEnd.month == localStart.month &&
          localEnd.day == localStart.day) {
        // If same day, decide if you want to show time range or just the date
        // For simplicity, just showing the start date here (implying full day)
        // You could extend this: "${DateFormat.MMMd().format(localStart)} (${DateFormat.jm().format(localStart)} - ${DateFormat.jm().format(localEnd)})"
        return startFormat;
      }
      endFormat = DateFormat.MMMd().format(localEnd); // "Sep 12" (if same year)
      // Append year to the end date part if the range spans across new year but start year was not current OR if start year was different from now's year
      if (localStart.year != now.year ||
          (localEnd.year != now.year && localStart.year == now.year)) {
        endFormat += ", ${localEnd.year}";
      } else if (localEnd.year == now.year && localStart.year != now.year) {
        // start was last year, end is this year - start already has year
      } else if (localEnd.year != now.year) {
        // If end year is different and not already handled (e.g. start was not current year)
        endFormat += ", ${localEnd.year}";
      }
    } else {
      endFormat = DateFormat.yMMMd().format(localEnd); // "Jan 5, 2024"
    }

    // If the start date didn't include the year (because it was the current year)
    // but the end date is in a different year, add the year to the start date for clarity.
    if (localStart.year == now.year && localEnd.year != now.year &&
        !startFormat.contains(localStart.year.toString())) {
      startFormat += ", ${localStart.year}";
    }


    return "$startFormat - $endFormat";
  }
}