import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class TimeUtils {
  static const int gmtOffset = 7; // GMT+7
  
  /// Convert UTC time to GMT+7
  static DateTime toGMT7(DateTime utcTime) {
    return utcTime.add(Duration(hours: gmtOffset));
  }
  
  /// Get human-readable relative time (e.g., "2 minutes ago", "3 hours ago")
  static String getRelativeTime(DateTime time) {
    // Convert UTC time from backend to GMT+7 for display
    final gmt7Time = toGMT7(time);
    final now = DateTime.now();
    
    final difference = now.difference(gmt7Time);
    
    // Check if it's a different day
    final timeDate = DateTime(gmt7Time.year, gmt7Time.month, gmt7Time.day);
    final nowDate = DateTime(now.year, now.month, now.day);
    final isDifferentDay = !timeDate.isAtSameMomentAs(nowDate);
    
    if (isDifferentDay) {
      // Different day - show "Yesterday" or date
      final yesterday = nowDate.subtract(const Duration(days: 1));
      if (timeDate.isAtSameMomentAs(yesterday)) {
        return 'Yesterday';
      } else {
        return getFormattedDate(gmt7Time);
      }
    } else {
      // Same day - show relative time
      if (difference.inHours > 0) {
        return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
      } else if (difference.inSeconds > 30) {
        return '${difference.inSeconds} seconds ago';
      } else {
        return 'Just now';
      }
    }
  }
  
  /// Get formatted time (e.g., "14:30")
  static String getFormattedTime(DateTime time) {
    // Convert UTC time from backend to GMT+7 for display
    final gmt7Time = toGMT7(time);
    return DateFormat('HH:mm').format(gmt7Time);
  }
  
  /// Get formatted date (e.g., "Dec 25, 2024")
  static String getFormattedDate(DateTime time) {
    // Convert UTC time from backend to GMT+7 for display
    final gmt7Time = toGMT7(time);
    return DateFormat('MMM dd, yyyy').format(gmt7Time);
  }
  
  /// Get formatted date and time (e.g., "Dec 25, 2024 14:30")
  static String getFormattedDateTime(DateTime time) {
    // Convert UTC time from backend to GMT+7 for display
    final gmt7Time = toGMT7(time);
    return DateFormat('MMM dd, yyyy HH:mm').format(gmt7Time);
  }
  
  /// Get relative time with fallback to formatted time for very recent times
  static String getSmartTimeDisplay(DateTime time) {
    // Convert UTC time from backend to GMT+7 for display
    final gmt7Time = toGMT7(time);
    final now = DateTime.now();
    
    final difference = now.difference(gmt7Time);
    
    // For very recent times (less than 1 minute), show "Just now"
    if (difference.inSeconds < 60) {
      return 'Just now';
    }
    
    // For times within the last 24 hours, show relative time
    if (difference.inHours < 24) {
      return getRelativeTime(time);
    }
    
    // For older times, show formatted date
    return getFormattedDate(time);
  }
  
  /// Get detailed time display with both relative and absolute time
  static String getDetailedTimeDisplay(DateTime time) {
    final relative = getRelativeTime(time);
    final formatted = getFormattedDateTime(time);
    
    // If it's very recent, just show relative time
    if (relative == 'Just now' || relative.contains('minute') || relative.contains('hour')) {
      return relative;
    }
    
    // For older times, show both relative and absolute
    return '$relative ($formatted)';
  }
}
