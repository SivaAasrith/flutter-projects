import 'package:flutter/material.dart';

class Address {
  final String id;
  final String title;
  final String fullAddress;
  final String city;
  final String pincode;
  final String phone;
  final bool isDefault;

  Address({
    required this.id,
    required this.title,
    required this.fullAddress,
    required this.city,
    required this.pincode,
    required this.phone,
    this.isDefault = false,
  });

  Address copyWith({
    String? id,
    String? title,
    String? fullAddress,
    String? city,
    String? pincode,
    String? phone,
    bool? isDefault,
  }) {
    return Address(
      id: id ?? this.id,
      title: title ?? this.title,
      fullAddress: fullAddress ?? this.fullAddress,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      phone: phone ?? this.phone,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

class AddressProvider extends ChangeNotifier {
  final List<Address> _addresses = [
    Address(
      id: 'addr_1',
      title: 'Home',
      fullAddress: '123 Main Street, Apartment 4B',
      city: 'Mumbai',
      pincode: '400001',
      phone: '+91 98765 43210',
      isDefault: true,
    ),
    Address(
      id: 'addr_2',
      title: 'Work',
      fullAddress: 'Tech Park, Building C, Floor 5',
      city: 'Bangalore',
      pincode: '560001',
      phone: '+91 98765 43210',
    ),
  ];

  List<Address> get addresses => List.unmodifiable(_addresses);

  Address? get defaultAddress {
    try {
      return _addresses.firstWhere((a) => a.isDefault);
    } catch (_) {
      return _addresses.isNotEmpty ? _addresses.first : null;
    }
  }

  void addAddress(Address address) {
    if (address.isDefault) {
      _clearDefaultFlag();
    }
    _addresses.add(address);
    notifyListeners();
  }

  void updateAddress(String id, Address updated) {
    final index = _addresses.indexWhere((a) => a.id == id);
    if (index != -1) {
      if (updated.isDefault) {
        _clearDefaultFlag();
      }
      _addresses[index] = updated;
      notifyListeners();
    }
  }

  void deleteAddress(String id) {
    _addresses.removeWhere((a) => a.id == id);
    if (_addresses.isNotEmpty && !_addresses.any((a) => a.isDefault)) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }
    notifyListeners();
  }

  void setDefaultAddress(String id) {
    _clearDefaultFlag();
    final index = _addresses.indexWhere((a) => a.id == id);
    if (index != -1) {
      _addresses[index] = _addresses[index].copyWith(isDefault: true);
      notifyListeners();
    }
  }

  void _clearDefaultFlag() {
    for (int i = 0; i < _addresses.length; i++) {
      if (_addresses[i].isDefault) {
        _addresses[i] = _addresses[i].copyWith(isDefault: false);
      }
    }
  }

  String generateId() => 'addr_${DateTime.now().millisecondsSinceEpoch}';
}
