import 'package:deep_manage_app/Bloc/Subscription/SubscriptionCubit.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Model/Subscription/SubscriptionStatusModel.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _kBkashNumber = '01554316358'; // TODO: replace with your actual bKash number
const _kAmountPerMonth = 299.0;

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _senderController = TextEditingController();
  final _refController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _senderController.dispose();
    _refController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<SubscriptionCubit>().submitRequest(
            bkashSenderNumber: _senderController.text.trim(),
            bkashTransactionRef: _refController.text.trim().isEmpty
                ? null
                : _refController.text.trim(),
            amount: _kAmountPerMonth,
            months: 1,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'আবেদন সফলভাবে জমা দেওয়া হয়েছে! যাচাই সম্পন্ন হলে আপনার প্রফেশনাল প্ল্যান চালু হবে।'),
            backgroundColor: color.successColor,
            duration: Duration(seconds: 4),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: 'সাবস্ক্রিপশন',
      body: BlocBuilder<SubscriptionCubit, SubscriptionStatusModel>(
        builder: (context, sub) {
          if (sub.status == SubscriptionStatus.pending) {
            return _buildPendingView();
          }
          return _buildRequestForm(sub);
        },
      ),
    );
  }

  // ── Pending state view ─────────────────────────────────────────────────────

  Widget _buildPendingView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: color.primaryColor.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.hourglass_top_rounded,
                size: 48, color: color.primaryColor),
          ),
          const SizedBox(height: 24),
          const Text(
           'অনুরোধ পর্যালোচনাধীন',
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, color: color.textPrimaryColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'আপনার পেমেন্ট যাচাইয়ের অনুরোধ আমাদের কাছে পৌঁছেছে। সাধারণত ২৪ ঘণ্টার মধ্যে যাচাই সম্পন্ন হয়। অনুমোদন হলে আপনার প্রফেশনাল ফিচার স্বয়ংক্রিয়ভাবে সক্রিয় হবে।',
            style: TextStyle(
                fontSize: 14, color: Colors.grey.shade700, height: 1.6),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.primaryColor.withOpacity(0.07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.primaryColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: color.infoColor),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'যাচাইয়ের জন্য আমাদের সাথে যোগাযোগ করুন: support@aloqbd.com',
                    style:
                        TextStyle(color: color.infoColor, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Request form ───────────────────────────────────────────────────────────

  Widget _buildRequestForm(SubscriptionStatusModel sub) {
    final canSubmit = !sub.isInCooldown;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Plan comparison card
            _buildPlanCard(sub),
            const SizedBox(height: 20),

            // Step 1: Payment instructions
            _buildSectionHeader('ধাপ ১: বিকাশে পেমেন্ট করুন'),
            const SizedBox(height: 12),
            _buildPaymentInstructions(),
            const SizedBox(height: 24),

            // Cooldown warning
            if (sub.isInCooldown) ...[
              _buildCooldownWarning(sub),
              const SizedBox(height: 20),
            ],

            // Status info if rejected
            if (sub.status == SubscriptionStatus.rejected && !sub.isInCooldown) ...[
              _buildRejectedInfo(),
              const SizedBox(height: 20),
            ],

            // Step 2: Fill the form
            _buildSectionHeader('ধাপ ২: পেমেন্টের তথ্য জমা দিন'),
            const SizedBox(height: 12),

            // Warning
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: color.warningColor.withOpacity(0.07),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.warningColor.withOpacity(0.35)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: color.warningColor, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'সতর্কতা: পেমেন্ট না করে এই ফর্ম পূরণ করলে আপনার আবেদন বাতিল হবে এবং ৫ দিনের জন্য আবেদন করতে পারবেন না।',
                      style: TextStyle(fontSize: 12.5, color: color.warningColor),
                    ),
                  ),
                ],
              ),
            ),

            // bKash sender number
            TextFormField(
              controller: _senderController,
              enabled: canSubmit,
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration(
                label: 'আপনার বিকাশ নম্বর (যেটি থেকে পেমেন্ট করেছেন)',
                hint: '01XXXXXXXXX',
                prefix: const Icon(Icons.phone_android_rounded, size: 20),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'বিকাশ নম্বর প্রয়োজন';
                }
                if (!RegExp(r'^01[3-9]\d{8}$').hasMatch(v.trim())) {
                  return 'সঠিক বাংলাদেশি মোবাইল নম্বর দিন';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Transaction reference
            TextFormField(
              controller: _refController,
              enabled: canSubmit,
              decoration: _inputDecoration(
                label: 'ট্রানজেকশন রেফারেন্স (ঐচ্ছিক)',
                hint: 'bKash এর SMS থেকে নম্বরটি দিন',
                prefix:
                    const Icon(Icons.receipt_long_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),

            // Amount (readonly)
            // TextFormField(
            //   initialValue: '৳$_kAmountPerMonth',
            //   enabled: false,
            //   decoration: _inputDecoration(
            //     label: 'পেমেন্টের পরিমাণ',
            //     hint: '',
            //     prefix: const Icon(Icons.currency_exchange_rounded, size: 20),
            //   ),
            // ),

            // const SizedBox(height: 24),

            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(_error!,
                    style: TextStyle(
                        color: Colors.red.shade800, fontSize: 13)),
              ),
              const SizedBox(height: 16),
            ],

            // Submit button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (canSubmit && !_loading) ? _submit : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color.primaryColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 4,
                ),
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child:
                            CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.workspace_premium_rounded, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'আবেদন জমা দিন',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(SubscriptionStatusModel sub) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.primaryColor, color.primaryColor.withOpacity(0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.primaryColor.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'প্রফেশনাল প্ল্যান',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900),
                  ),
                  Text(
                    'Professional Plan',
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '৳${sub.pricePerMonth}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'প্রতি মাস / ৩০ দিন',
                    style: TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'সকল রিপোর্ট',
              'ব্যবহারকারী ব্যবস্থাপনা',
              'মাল্টি আউটলেট',
              'স্টক ট্রান্সফার',
              'কম স্টক নোটিফিকেশন',
              'অডিট লগ',
              'কুপন ব্যবস্থাপনা',
            ].map((f) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Text(f,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 11)),
                )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentInstructions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.primaryColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.primaryColor.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'বিকাশ "সেন্ড মানি" করুন',
            style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: color.primaryColor),
          ),
          const SizedBox(height: 10),
          _instructionRow('১.', 'বিকাশ অ্যাপ বা *247# ডায়াল করুন'),
          _instructionRow('২.', '"Send Money" / "সেন্ড মানি" নির্বাচন করুন'),
          _instructionRow('৩.', 'নিচের নম্বরে ৳$_kAmountPerMonth পাঠান:'),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              Clipboard.setData(const ClipboardData(text: _kBkashNumber));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('নম্বর কপি করা হয়েছে'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE31E7A)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _kBkashNumber,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: Color(0xFFE31E7A),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Row(
                    children: [
                      Icon(Icons.copy_rounded,
                          size: 16, color: Color(0xFFE31E7A)),
                      SizedBox(width: 4),
                      Text('কপি করুন',
                          style: TextStyle(
                              color: Color(0xFFE31E7A), fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _instructionRow('৪.', 'পেমেন্ট রেফারেন্স নম্বরটি সংরক্ষণ করুন'),
          _instructionRow('৫.', 'নিচের ফর্ম পূরণ করে আবেদন জমা দিন'),
        ],
      ),
    );
  }

  Widget _instructionRow(String step, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(step,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: color.primaryColor,
                  fontSize: 13)),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style: TextStyle(
                      color: color.textPrimaryColor, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildCooldownWarning(SubscriptionStatusModel sub) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.warningColor.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.warningColor.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.block_rounded, color: color.warningColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'আপনি ${sub.cooldownDaysLeft} দিন পরে আবার আবেদন করতে পারবেন।',
              style: const TextStyle(
                  color: color.warningColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRejectedInfo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.neutralColor.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.neutralColor.withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: color.infoColor, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'আপনার আগের আবেদন বাতিল করা হয়েছিল। নতুন পেমেন্ট করে আবার আবেদন করতে পারবেন।',
              style: TextStyle(
                  color: color.textPrimaryColor, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: color.textPrimaryColor),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    Widget? prefix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefix,
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: color.primaryColor, width: 2),
      ),
    );
  }
}
