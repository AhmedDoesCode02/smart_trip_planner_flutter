import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'logger.dart';

/// Crash reporting and error tracking utility
class CrashReporter {
  static bool _initialized = false;
  static final List<CrashReport> _crashReports = [];

  /// Initialize crash reporting
  static void initialize() {
    if (_initialized) return;

    // Set up Flutter error handling
    FlutterError.onError = (FlutterErrorDetails details) {
      _handleFlutterError(details);
    };

    // Set up Dart error handling
    PlatformDispatcher.instance.onError = (error, stack) {
      _handleDartError(error, stack);
      return true;
    };

    _initialized = true;
    AppLogger.info('Crash reporter initialized');
  }

  /// Handle Flutter framework errors
  static void _handleFlutterError(FlutterErrorDetails details) {
    final crashReport = CrashReport(
      type: CrashType.flutter,
      error: details.exception,
      stackTrace: details.stack,
      context: details.context?.toString(),
      library: details.library,
      timestamp: DateTime.now(),
    );

    _recordCrash(crashReport);

    // In debug mode, also print to console
    if (kDebugMode) {
      FlutterError.presentError(details);
    }
  }

  /// Handle Dart runtime errors
  static void _handleDartError(Object error, StackTrace stackTrace) {
    final crashReport = CrashReport(
      type: CrashType.dart,
      error: error,
      stackTrace: stackTrace,
      timestamp: DateTime.now(),
    );

    _recordCrash(crashReport);
  }

  /// Record a crash report
  static void _recordCrash(CrashReport report) {
    _crashReports.add(report);

    // Log the crash
    AppLogger.fatal(
      'Crash reported: ${report.type.name}',
      report.error,
      report.stackTrace,
    );

    // Keep only the last 50 crash reports
    if (_crashReports.length > 50) {
      _crashReports.removeAt(0);
    }

    // In production, you would send this to a crash reporting service
    // like Firebase Crashlytics, Sentry, etc.
    if (kReleaseMode) {
      _sendCrashReport(report);
    }
  }

  /// Send crash report to external service (placeholder)
  static Future<void> _sendCrashReport(CrashReport report) async {
    try {
      // TODO: Implement actual crash reporting service integration
      // Example: Firebase Crashlytics, Sentry, Bugsnag, etc.
      
      AppLogger.info('Crash report sent to external service');
    } catch (e) {
      AppLogger.error('Failed to send crash report', e);
    }
  }

  /// Manually report an error
  static void reportError(
    Object error, [
    StackTrace? stackTrace,
    String? context,
  ]) {
    final crashReport = CrashReport(
      type: CrashType.manual,
      error: error,
      stackTrace: stackTrace ?? StackTrace.current,
      context: context,
      timestamp: DateTime.now(),
    );

    _recordCrash(crashReport);
  }

  /// Get all crash reports
  static List<CrashReport> getCrashReports() {
    return List.unmodifiable(_crashReports);
  }

  /// Clear all crash reports
  static void clearCrashReports() {
    _crashReports.clear();
    AppLogger.info('Crash reports cleared');
  }

  /// Get crash statistics
  static Map<String, dynamic> getCrashStats() {
    final now = DateTime.now();
    final last24Hours = now.subtract(const Duration(hours: 24));
    final last7Days = now.subtract(const Duration(days: 7));

    final recent24h = _crashReports
        .where((report) => report.timestamp.isAfter(last24Hours))
        .length;

    final recent7d = _crashReports
        .where((report) => report.timestamp.isAfter(last7Days))
        .length;

    final byType = <String, int>{};
    for (final report in _crashReports) {
      byType[report.type.name] = (byType[report.type.name] ?? 0) + 1;
    }

    return {
      'totalCrashes': _crashReports.length,
      'crashesLast24Hours': recent24h,
      'crashesLast7Days': recent7d,
      'crashesByType': byType,
      'lastCrash': _crashReports.isNotEmpty 
          ? _crashReports.last.timestamp.toIso8601String()
          : null,
    };
  }
}

/// Types of crashes that can be reported
enum CrashType {
  flutter,
  dart,
  manual,
}

/// Represents a crash report
class CrashReport {
  const CrashReport({
    required this.type,
    required this.error,
    required this.timestamp,
    this.stackTrace,
    this.context,
    this.library,
  });

  final CrashType type;
  final Object error;
  final StackTrace? stackTrace;
  final String? context;
  final String? library;
  final DateTime timestamp;

  /// Convert crash report to JSON for external reporting
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'error': error.toString(),
      'stackTrace': stackTrace?.toString(),
      'context': context,
      'library': library,
      'timestamp': timestamp.toIso8601String(),
      'platform': Platform.operatingSystem,
      'platformVersion': Platform.operatingSystemVersion,
    };
  }

  @override
  String toString() {
    return 'CrashReport(type: $type, error: $error, timestamp: $timestamp)';
  }
}