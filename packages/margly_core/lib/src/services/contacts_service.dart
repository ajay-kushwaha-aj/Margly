import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PickedDeviceContact {
  final String name;
  final String phone;

  const PickedDeviceContact({
    required this.name,
    required this.phone,
  });
}

enum ContactsPickOutcome {
  picked,
  cancelled,
  permissionDenied,
  unavailable,
}

class ContactsPickResult {
  final ContactsPickOutcome outcome;
  final PickedDeviceContact? contact;

  const ContactsPickResult(this.outcome, [this.contact]);
}

/// Bridges native Android Contacts permission (`READ_CONTACTS`) and the system
/// contact picker via `MethodChannel`, with graceful fallback on Web/Desktop/tests.
abstract final class MarglyContactsService {
  static const MethodChannel _channel = MethodChannel('in.margly.app/contacts');

  static bool get _supportsNativeChannel =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Checks whether device contacts read permission is currently granted.
  /// Returns `null` when the platform does not support the native channel.
  static Future<bool?> hasPermission() async {
    if (!_supportsNativeChannel) return null;
    try {
      return await _channel.invokeMethod<bool>('hasPermission');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return false;
    }
  }

  /// Prompts the OS contacts permission dialog.
  /// Returns `null` when running in Web/Desktop/test environments without the channel.
  static Future<bool?> requestPermission() async {
    if (!_supportsNativeChannel) return null;
    try {
      return await _channel.invokeMethod<bool>('requestPermission');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return false;
    }
  }

  /// Opens the native Android contact picker (after ensuring permission is granted).
  static Future<ContactsPickResult> pickContact() async {
    if (!_supportsNativeChannel) {
      return const ContactsPickResult(ContactsPickOutcome.unavailable);
    }
    try {
      final granted = await _channel.invokeMethod<bool>('requestPermission');
      if (granted != true) {
        return const ContactsPickResult(ContactsPickOutcome.permissionDenied);
      }
      final map = await _channel.invokeMapMethod<String, dynamic>('pickContact');
      if (map == null) {
        return const ContactsPickResult(ContactsPickOutcome.cancelled);
      }
      final name = (map['name'] ?? '').toString().trim();
      final phone = (map['phone'] ?? '').toString().trim();
      if (phone.isEmpty) {
        return const ContactsPickResult(ContactsPickOutcome.cancelled);
      }
      return ContactsPickResult(
        ContactsPickOutcome.picked,
        PickedDeviceContact(
          name: name.isEmpty ? 'Saved Contact' : name,
          phone: phone,
        ),
      );
    } on MissingPluginException {
      return const ContactsPickResult(ContactsPickOutcome.unavailable);
    } on PlatformException {
      return const ContactsPickResult(ContactsPickOutcome.unavailable);
    }
  }

  /// Sample contacts shown only in Web/Desktop/test demo fallback picker when native
  /// Android contact picker channel is unavailable.
  static const List<PickedDeviceContact> demoFallbackContacts = [
    PickedDeviceContact(name: 'Sunita Devi (Wife)', phone: '+919811223344'),
    PickedDeviceContact(name: 'Vikram Singh (Fleet Owner)', phone: '+919822334455'),
    PickedDeviceContact(name: 'Harpreet Gill (Co-driver)', phone: '+919833445566'),
    PickedDeviceContact(name: 'Anil Sharma (Brother)', phone: '+919844556677'),
    PickedDeviceContact(name: 'Manoj Verma (Depot Manager)', phone: '+919855667788'),
  ];
}
