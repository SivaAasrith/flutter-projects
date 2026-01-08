import 'package:flutter/material.dart';

/* ===================== COUPON PROVIDER ===================== */
class CouponProvider extends ChangeNotifier {
  /* ===================== VALID COUPONS ===================== */
  static const Map<String, CouponData> validCoupons = {
    'SAVE10': CouponData(discount: 10, type: DiscountType.percent, description: '10% off'),
    'SAVE20': CouponData(discount: 20, type: DiscountType.percent, description: '20% off'),
    'FLAT50': CouponData(discount: 50, type: DiscountType.flat, description: '₹50 off'),
    'FLAT100': CouponData(discount: 100, type: DiscountType.flat, description: '₹100 off'),
    'FIRST25': CouponData(discount: 25, type: DiscountType.percent, description: '25% off first order'),
    'WELCOME': CouponData(discount: 15, type: DiscountType.percent, description: '15% welcome discount'),
  };

  String? _appliedCoupon;
  String? _errorMessage;

  String? get appliedCoupon => _appliedCoupon;
  String? get errorMessage => _errorMessage;

  /* ===================== GET COUPON DATA ===================== */
  CouponData? get appliedCouponData {
    if (_appliedCoupon == null) return null;
    return validCoupons[_appliedCoupon!.toUpperCase()];
  }

  /* ===================== APPLY COUPON ===================== */
  bool applyCoupon(String code) {
    final upperCode = code.toUpperCase().trim();
    
    if (upperCode.isEmpty) {
      _errorMessage = 'Please enter a coupon code';
      notifyListeners();
      return false;
    }

    if (validCoupons.containsKey(upperCode)) {
      _appliedCoupon = upperCode;
      _errorMessage = null;
      notifyListeners();
      return true;
    } else {
      _errorMessage = 'Invalid coupon code';
      _appliedCoupon = null;
      notifyListeners();
      return false;
    }
  }

  /* ===================== REMOVE COUPON ===================== */
  void removeCoupon() {
    _appliedCoupon = null;
    _errorMessage = null;
    notifyListeners();
  }

  /* ===================== CALCULATE DISCOUNT ===================== */
  int calculateDiscount(int totalPrice) {
    if (_appliedCoupon == null) return 0;
    
    final couponData = validCoupons[_appliedCoupon!];
    if (couponData == null) return 0;

    if (couponData.type == DiscountType.percent) {
      return (totalPrice * couponData.discount / 100).round();
    } else {
      return couponData.discount > totalPrice ? totalPrice : couponData.discount;
    }
  }

  /* ===================== CLEAR ERROR ===================== */
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

/* ===================== COUPON DATA MODEL ===================== */
class CouponData {
  final int discount;
  final DiscountType type;
  final String description;

  const CouponData({
    required this.discount,
    required this.type,
    required this.description,
  });
}

/* ===================== DISCOUNT TYPE ===================== */
enum DiscountType { percent, flat }
