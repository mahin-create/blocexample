import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

class ErrorMessage {
  const ErrorMessage._();

  static String auth(Object error) {
    if (error is AuthException) {
      final message = error.message.toLowerCase();

      if (message.contains('invalid login credentials') ||
          message.contains('invalid credentials')) {
        return 'Invalid email or password.';
      }
      if (message.contains('email not confirmed')) {
        return 'Please confirm your email before logging in.';
      }
      if (message.contains('already registered') ||
          message.contains('user already exists')) {
        return 'An account with this email already exists.';
      }
      if (message.contains('password') && message.contains('weak')) {
        return 'Password is too weak. Please choose a stronger password.';
      }
      if (message.contains('rate limit') ||
          message.contains('too many requests')) {
        return 'Too many attempts. Please try again later.';
      }
      if (message.contains('email') && message.contains('invalid')) {
        return 'Please enter a valid email address.';
      }
      if (message.contains('network') || message.contains('connection')) {
        return 'Unable to connect. Please check your internet connection.';
      }

      return _knownMessage(error.message, 'Authentication failed.');
    }

    return _generic(error, 'Authentication failed.');
  }

  static String file(Object error) {
    if (error is FileSystemException) {
      return 'Unable to access the file on this device.';
    }
    if (error is StorageException) {
      final message = error.message.toLowerCase();
      if (message.contains('not found') || message.contains('does not exist')) {
        return 'File not found in storage or it was already deleted.';
      }
      if (message.contains('permission') || message.contains('not allowed')) {
        return 'You do not have permission to access this file.';
      }
      if (message.contains('hidden') || message.contains('placeholder')) {
        return 'Hidden system files cannot be uploaded.';
      }
      return _knownMessage(error.message, 'File operation failed.');
    }
    if (error is PostgrestException) {
      if (error.code == '42501') {
        return 'You do not have permission to access these files.';
      }
      return _knownMessage(error.message, 'File operation failed.');
    }

    return _generic(error, 'File operation failed.');
  }

  static String _generic(Object error, String fallback) {
    final text = error.toString().trim();
    final lowerText = text.toLowerCase();

    if (lowerText.contains('not logged in') ||
        lowerText.contains('unauthorized') ||
        lowerText.contains('jwt')) {
      return 'Please log in to continue.';
    }
    if (lowerText.contains('network') ||
        lowerText.contains('connection') ||
        lowerText.contains('socket')) {
      return 'Unable to connect. Please check your internet connection.';
    }

    return _knownMessage(text, fallback);
  }

  static String _knownMessage(String message, String fallback) {
    final cleaned = message.trim().replaceFirst(
      RegExp(r'^(Exception|Error|StorageException):\s*'),
      '',
    );
    if (cleaned.isEmpty || RegExp(r'^\d+$').hasMatch(cleaned)) {
      return fallback;
    }
    return cleaned;
  }
}
