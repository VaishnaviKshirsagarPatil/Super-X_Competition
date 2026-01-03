import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentScreen extends StatefulWidget {
  final double totalAmount; 

  const PaymentScreen({super.key, required this.totalAmount});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late Razorpay _razorpay;

  void openWebRazorpay() async {
    final url = Uri.parse("https://pages.razorpay.com/pl_XXXXXXXXXXXXXXX");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not open Razorpay link';
    }
  }

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void openCheckout(double amount) async {
    var options = {
      'key': 'rzp_test_1DP5mmOlF5G5ag',
      'amount': (amount * 100).toInt(),
      'name': 'Fort Booking App',
      'description': 'Payment for Fort Ticket Booking',
      'timeout': 300,
      'prefill': {
        'contact': '9999999999',
        'email': 'testuser@gmail.com',
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error while opening Razorpay",
        backgroundColor: Colors.red,
      );
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    Fluttertoast.showToast(
      msg: " Payment Successful!\nPayment ID: ${response.paymentId}",
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    Fluttertoast.showToast(
      msg: " Payment Failed!\nReason: ${response.message ?? 'Unknown error'}",
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    Fluttertoast.showToast(
      msg: "👜 External Wallet Selected: ${response.walletName}",
      backgroundColor: Colors.orange,
      textColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    final amount = widget.totalAmount; //  use passed total amount

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
          ),
          title: Text("Razorpay Payment",
              style:
                  GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 22)),
          backgroundColor: const Color.fromARGB(255, 243, 129, 94)),
       body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.payment, color: Color.fromARGB(255, 244, 149, 120), size: 100),
            const SizedBox(height: 20),
            const Text(
              "Amount to Pay",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 15),
            TextField(
              readOnly: true,
              controller:
                  TextEditingController(text: amount.toStringAsFixed(0)), // ✅ autofill
              keyboardType: TextInputType.number,
              cursorColor: const Color.fromARGB(255, 253, 154, 125),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Amount (in ₹)",
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                if (amount > 0) {
                  openCheckout(amount);
                } else {
                  Fluttertoast.showToast(
                    msg: "Invalid amount",
                    backgroundColor: Colors.orange,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 242, 120, 83),
                padding:
                    const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "Make Payment",
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            )
          ],
        ),
      ),
    );
  }
}
