import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/coupon_provider.dart';
import '../providers/address_provider.dart';
import '../providers/order_provider.dart';
import '../main.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _currentStep = 0;
  String _selectedPayment = 'UPI';
  String _selectedTimeSlot = 'Standard';
  bool _isProcessing = false;
  bool _saveCard = false;
  
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _upiController = TextEditingController();

  final List<Map<String, dynamic>> _paymentMethods = [
    {'id': 'UPI', 'title': 'UPI', 'subtitle': 'Google Pay, PhonePe, Paytm', 'icon': Icons.account_balance_wallet_outlined},
    {'id': 'Card', 'title': 'Credit / Debit Card', 'subtitle': 'Visa, Mastercard, RuPay', 'icon': Icons.credit_card_outlined},
    {'id': 'NetBanking', 'title': 'Net Banking', 'subtitle': 'All major banks supported', 'icon': Icons.account_balance_outlined},
    {'id': 'COD', 'title': 'Cash on Delivery', 'subtitle': 'Pay when delivered', 'icon': Icons.payments_outlined},
    {'id': 'EMI', 'title': 'EMI Options', 'subtitle': 'No cost EMI available', 'icon': Icons.calendar_month_outlined},
  ];

  final List<Map<String, dynamic>> _timeSlots = [
    {'id': 'Standard', 'title': 'Standard Delivery', 'days': '5-7 days', 'price': 'FREE'},
    {'id': 'Express', 'title': 'Express Delivery', 'days': '2-3 days', 'price': '₹49'},
    {'id': 'OneDay', 'title': 'One Day Delivery', 'days': 'Tomorrow', 'price': '₹99'},
  ];

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final coupon = context.watch<CouponProvider>();
    final discount = coupon.calculateDiscount(cart.totalPrice);
    final deliveryCharge = _selectedTimeSlot == 'Express' ? 49 : (_selectedTimeSlot == 'OneDay' ? 99 : 0);
    final finalTotal = cart.totalPrice - discount + deliveryCharge;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          'CHECKOUT',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: Colors.black,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.grey.shade200),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            
            // Step Indicator
            _buildStepIndicator(),
            
            const SizedBox(height: 16),
            
            // Order Summary (Collapsible)
            _buildOrderSummary(cart, coupon, discount),
            
            const SizedBox(height: 10),
            
            // Delivery Address
            _buildDeliveryAddress(),
            
            const SizedBox(height: 10),
            
            // Delivery Time Slots
            _buildDeliveryTimeSlots(),
            
            const SizedBox(height: 10),
            
            // Payment Methods
            _buildPaymentMethods(),
            
            // Payment Details Input (if Card selected)
            if (_selectedPayment == 'Card') _buildCardInput(),
            if (_selectedPayment == 'UPI') _buildUPIInput(),
            
            const SizedBox(height: 10),
            
            // Offers & Cashback
            _buildOffersSection(),
            
            const SizedBox(height: 10),
            
            // Price Breakdown
            _buildPriceBreakdown(cart, discount, deliveryCharge, finalTotal),
            
            const SizedBox(height: 120),
          ],
        ),
      ),

      bottomNavigationBar: _buildBottomBar(finalTotal, cart),
    );
  }

  Widget _buildStepIndicator() {
    final steps = ['Address', 'Delivery', 'Payment'];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: steps.asMap().entries.map((entry) {
          final isCompleted = entry.key < _currentStep;
          final isCurrent = entry.key == _currentStep;
          return Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _currentStep = entry.key),
                child: Column(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCompleted || isCurrent ? Colors.black : Colors.grey.shade300,
                      ),
                      child: Center(
                        child: isCompleted
                            ? const Icon(Icons.check, color: Colors.white, size: 18)
                            : Text(
                                '${entry.key + 1}',
                                style: GoogleFonts.poppins(
                                  color: isCurrent ? Colors.white : Colors.grey.shade600,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      entry.value,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: isCurrent ? Colors.black : Colors.grey.shade500,
                        fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              if (entry.key < steps.length - 1)
                Container(
                  width: 50,
                  height: 2,
                  margin: const EdgeInsets.only(bottom: 20),
                  color: isCompleted ? Colors.black : Colors.grey.shade300,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOrderSummary(CartProvider cart, CouponProvider coupon, int discount) {
    final items = cart.items.values.toList();
    return Container(
      color: Colors.white,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        title: Row(
          children: [
            Text(
              'ORDER SUMMARY',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${items.length}',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        children: [
          ...items.map((item) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.product.imageUrl,
                    width: 60,
                    height: 70,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product.brand ?? 'SHOPLY',
                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        item.product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Qty: ${item.quantity}  |  Size: ${item.selectedSize ?? 'M'}',
                        style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                Text(
                  '₹${item.product.price * item.quantity}',
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          )),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildDeliveryAddress() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.location_on_outlined, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Home',
                      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'DEFAULT',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '123 Main Street, Apartment 4B, City - 123456',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
                ),
                Text(
                  'Mobile: +91 98765 43210',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: Text(
              'CHANGE',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryTimeSlots() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DELIVERY OPTIONS',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          ...(_timeSlots.map((slot) => GestureDetector(
            onTap: () => setState(() => _selectedTimeSlot = slot['id']),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _selectedTimeSlot == slot['id'] ? Colors.black : Colors.grey.shade300,
                  width: _selectedTimeSlot == slot['id'] ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _selectedTimeSlot == slot['id'] ? Colors.black : Colors.grey.shade400,
                        width: 2,
                      ),
                      color: _selectedTimeSlot == slot['id'] ? Colors.black : Colors.transparent,
                    ),
                    child: _selectedTimeSlot == slot['id']
                        ? const Icon(Icons.check, size: 12, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          slot['title'],
                          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          'Delivery in ${slot['days']}',
                          style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    slot['price'],
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: slot['price'] == 'FREE' ? Colors.green.shade600 : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ))),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PAYMENT METHOD',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          ...(_paymentMethods.map((method) => GestureDetector(
            onTap: () => setState(() => _selectedPayment = method['id']),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _selectedPayment == method['id'] ? Colors.black : Colors.grey.shade300,
                  width: _selectedPayment == method['id'] ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _selectedPayment == method['id'] ? Colors.black : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      method['icon'],
                      size: 20,
                      color: _selectedPayment == method['id'] ? Colors.white : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          method['title'],
                          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          method['subtitle'],
                          style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _selectedPayment == method['id'] ? Colors.black : Colors.grey.shade400,
                        width: 2,
                      ),
                      color: _selectedPayment == method['id'] ? Colors.black : Colors.transparent,
                    ),
                    child: _selectedPayment == method['id']
                        ? const Icon(Icons.check, size: 12, color: Colors.white)
                        : null,
                  ),
                ],
              ),
            ),
          ))),
        ],
      ),
    );
  }

  Widget _buildCardInput() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CARD DETAILS',
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _cardNumberController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Card Number',
              hintStyle: GoogleFonts.poppins(color: Colors.grey),
              prefixIcon: const Icon(Icons.credit_card, size: 20),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _expiryController,
                  decoration: InputDecoration(
                    hintText: 'MM/YY',
                    hintStyle: GoogleFonts.poppins(color: Colors.grey),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _cvvController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'CVV',
                    hintStyle: GoogleFonts.poppins(color: Colors.grey),
                    suffixIcon: const Icon(Icons.help_outline, size: 18),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Checkbox(
                value: _saveCard,
                onChanged: (v) => setState(() => _saveCard = v ?? false),
                activeColor: Colors.black,
              ),
              Text(
                'Save card for future payments',
                style: GoogleFonts.poppins(fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUPIInput() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'UPI ID',
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _upiController,
            decoration: InputDecoration(
              hintText: 'yourname@upi',
              hintStyle: GoogleFonts.poppins(color: Colors.grey),
              prefixIcon: const Icon(Icons.alternate_email, size: 20),
              suffixIcon: TextButton(
                onPressed: () {},
                child: Text('VERIFY', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black)),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildUPIApp('GPay', Icons.g_mobiledata),
              _buildUPIApp('PhonePe', Icons.phone_android),
              _buildUPIApp('Paytm', Icons.payment),
              _buildUPIApp('BHIM', Icons.account_balance),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUPIApp(String name, IconData icon) {
    return GestureDetector(
      onTap: () => setState(() => _upiController.text = '$name@upi'),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 24),
          ),
          const SizedBox(height: 6),
          Text(name, style: GoogleFonts.poppins(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildOffersSection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_offer_outlined, size: 20),
              const SizedBox(width: 10),
              Text(
                'AVAILABLE OFFERS',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.green.shade200),
              borderRadius: BorderRadius.circular(8),
              color: Colors.green.shade50,
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green.shade600, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '10% Instant Discount on SBI Credit Card',
                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        'Max discount ₹200. Min order ₹999',
                        style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.percent, color: Colors.grey.shade600, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Get ₹50 cashback on orders above ₹499',
                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        'Valid on first UPI payment',
                        style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceBreakdown(CartProvider cart, int discount, int deliveryCharge, int finalTotal) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PRICE DETAILS',
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600, letterSpacing: 0.5),
          ),
          const SizedBox(height: 14),
          _priceRow('Bag Total', '₹${cart.totalPrice}'),
          if (discount > 0) _priceRow('Coupon Discount', '-₹$discount', isGreen: true),
          _priceRow('Delivery Charges', deliveryCharge == 0 ? 'FREE' : '₹$deliveryCharge', isGreen: deliveryCharge == 0),
          _priceRow('Platform Fee', '₹23'),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
              Text('₹${finalTotal + 23}', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool isGreen = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 13)),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isGreen ? Colors.green.shade600 : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(int finalTotal, CartProvider cart) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '₹${finalTotal + 23}',
                      style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: Text(
                        'View Details',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.black,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : () => _processPayment(cart),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            'PAY NOW',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _processPayment(CartProvider cart) async {
    setState(() => _isProcessing = true);
    
    // Get providers
    final coupon = context.read<CouponProvider>();
    final orderProvider = context.read<OrderProvider>();
    final addressProvider = context.read<AddressProvider>();
    
    // Calculate totals
    final discount = coupon.calculateDiscount(cart.totalPrice);
    final deliveryCharge = _selectedTimeSlot == 'Express' ? 49 : (_selectedTimeSlot == 'OneDay' ? 99 : 0);
    final total = cart.totalPrice - discount + deliveryCharge + 23; // +23 platform fee
    
    // Get delivery address
    final address = addressProvider.defaultAddress?.fullAddress ?? 
        '123 Main Street, Apartment 4B, City - 123456';
    
    // Place order (saves to Firestore)
    final orderId = await orderProvider.placeOrder(
      cartItems: cart.items.values.toList(),
      subtotal: cart.totalPrice,
      discount: discount,
      total: total,
      couponCode: coupon.appliedCoupon,
      address: address,
    );
    
    // Clear cart and coupon after successful order
    cart.clearCart();
    coupon.removeCoupon();
    
    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_circle, size: 56, color: Colors.green.shade500),
              ),
              const SizedBox(height: 20),
              Text(
                'Order Confirmed!',
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Your order has been placed successfully.\nThank you for shopping with Shoply!',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade600, height: 1.4),
              ),
              const SizedBox(height: 8),
              Text(
                'Order ID: #$orderId',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    MainNavigation.switchToHome();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(
                    'CONTINUE SHOPPING',
                    style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    
    setState(() => _isProcessing = false);
  }
}
