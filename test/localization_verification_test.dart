import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';

void main() {
  group('Localization Verification (EN vs BN)', () {
    testWidgets('English localizations provide expected strings', (tester) async {
      late AppLocalizations l10n;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      // Setup guide
      expect(l10n.setupGuideTitle, '5 Easy Steps to Launch Store');
      expect(l10n.setupGuideProgress('2'), '2 / 5 Steps Completed');
      expect(l10n.setupStep1Title, '1. Create Category');
      expect(l10n.setupStep1Subtitle, 'Create categories first to organize products');
      expect(l10n.setupStep2Title, '2. Add Brand');
      expect(l10n.setupStep3Title, '3. Add New Product');
      expect(l10n.setupStep4Title, '4. Buy Stock (Purchase)');
      expect(l10n.setupStep5Title, '5. Make First Sale in POS');
      expect(l10n.stepCompleted, 'Completed ✓');
      expect(l10n.completePreviousStepFirst, 'Complete previous step first');
      expect(l10n.startAction, 'Start');
      expect(l10n.dismiss, 'Dismiss');
      expect(l10n.dismissSetupGuideTitle, 'Dismiss Setup Guide?');
      expect(l10n.dismissSetupGuideMessage, 'Are you sure you want to dismiss the setup guide for this session?');
      expect(l10n.yesDismiss, 'Yes, Dismiss');
      expect(l10n.noKeep, 'No');

      // Quick actions
      expect(l10n.actionAddProduct, 'Add Product');
      expect(l10n.actionAddCategory, 'Add Category');
      expect(l10n.actionAddBrand, 'Add Brand');
      expect(l10n.actionAddPurchase, 'Add Purchase');
      expect(l10n.actionAddSale, 'Add Sale');
      expect(l10n.actionViewProduct, 'View Product');
      expect(l10n.actionViewCategory, 'View Category');
      expect(l10n.actionViewBrand, 'View Brand');
      expect(l10n.actionViewPurchase, 'View Purchase');
      expect(l10n.actionViewSale, 'View Sale');
      expect(l10n.showAllActions, 'Show All Actions');
      expect(l10n.showLess, 'Show Less');
      expect(l10n.quickActionsSubtitle, 'Most important daily actions');

      // Subscriptions & Footer
      expect(l10n.subscriptionProfessional, 'Subscription — Professional');
      expect(l10n.subscriptionFree, 'Subscription — Starter (Free)');
      expect(l10n.poweredBy, 'Powered by ');
      expect(l10n.allRightsReserved, '© 2026 All Rights Reserved');

      // Create buttons & empty states
      expect(l10n.createCategory, 'Create Category');
      expect(l10n.createBrand, 'Create Brand');
      expect(l10n.createProduct, 'Create Product');
      expect(l10n.createPurchase, 'Create Purchase');
      expect(l10n.createSale, 'Create Sale');
      expect(l10n.noProductCategoriesFound, 'No Product Categories Found');
      expect(l10n.noProductsFound, 'No Products Found');
      expect(l10n.noPurchasesFound, 'No Purchases Found');
      expect(l10n.noSalesFound, 'No Sales Found');
    });

    testWidgets('Bengali localizations provide expected strings', (tester) async {
      late AppLocalizations l10n;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('bn'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      // Setup guide
      expect(l10n.setupGuideTitle, 'দোকান চালুর ৫টি সহজ ধাপ');
      expect(l10n.setupGuideProgress('২'), '২ / ৫ ধাপ সম্পন্ন');
      expect(l10n.setupStep1Title, '১. ক্যাটাগরি তৈরি করুন');
      expect(l10n.setupStep1Subtitle, 'পণ্য সাজানোর জন্য প্রথমে ক্যাটাগরি বানান');
      expect(l10n.setupStep2Title, '২. ব্র্যান্ড যুক্ত করুন');
      expect(l10n.setupStep3Title, '৩. নতুন পণ্য যোগ করুন');
      expect(l10n.setupStep4Title, '৪. স্টক কিনুন (পারচেজ)');
      expect(l10n.setupStep5Title, '৫. পিওএস-এ প্রথম বিক্রি করুন');
      expect(l10n.stepCompleted, 'সম্পন্ন হয়েছে ✓');
      expect(l10n.completePreviousStepFirst, 'আগের ধাপটি সম্পন্ন করুন');
      expect(l10n.startAction, 'করুন');
      expect(l10n.dismiss, 'বাদ দিন');
      expect(l10n.dismissSetupGuideTitle, 'সেটআপ গাইড বন্ধ করবেন?');
      expect(l10n.dismissSetupGuideMessage, 'আপনি কি নিশ্চিত যে সেটআপ গাইডটি এই সেশনের জন্য বন্ধ করতে চান?');
      expect(l10n.yesDismiss, 'হ্যাঁ, বন্ধ করুন');
      expect(l10n.noKeep, 'না');

      // Quick actions
      expect(l10n.actionAddProduct, 'পণ্য যোগ');
      expect(l10n.actionAddCategory, 'ক্যাটাগরি যোগ');
      expect(l10n.actionAddBrand, 'ব্র্যান্ড যোগ');
      expect(l10n.actionAddPurchase, 'ক্রয় যোগ');
      expect(l10n.actionAddSale, 'বিক্রয় যোগ');
      expect(l10n.actionViewProduct, 'পণ্য দেখুন');
      expect(l10n.actionViewCategory, 'ক্যাটাগরি দেখুন');
      expect(l10n.actionViewBrand, 'ব্র্যান্ড দেখুন');
      expect(l10n.actionViewPurchase, 'ক্রয় দেখুন');
      expect(l10n.actionViewSale, 'বিক্রয় দেখুন');
      expect(l10n.showAllActions, 'সব অ্যাকশন দেখুন');
      expect(l10n.showLess, 'কম দেখান');
      expect(l10n.quickActionsSubtitle, 'প্রয়োজনীয় কাজগুলো দ্রুত সম্পন্ন করুন');

      // Subscriptions & Footer
      expect(l10n.subscriptionProfessional, 'সাবস্ক্রিপশন — প্রফেশনাল');
      expect(l10n.subscriptionFree, 'সাবস্ক্রিপশন — প্রাথমিক (বিনামূল্যে)');
      expect(l10n.poweredBy, 'সহযোগিতায় ');
      expect(l10n.allRightsReserved, '© ২০২৬ সর্বস্বত্ব সংরক্ষিত');

      // Create buttons & empty states
      expect(l10n.createCategory, 'ক্যাটেগরি তৈরি করুন');
      expect(l10n.createBrand, 'ব্র্যান্ড তৈরি করুন');
      expect(l10n.createProduct, 'পণ্য তৈরি করুন');
      expect(l10n.createPurchase, 'ক্রয় তৈরি করুন');
      expect(l10n.createSale, 'বিক্রয় তৈরি করুন');
      expect(l10n.noProductCategoriesFound, 'কোনো পণ্যের ক্যাটেগরি পাওয়া যায়নি');
      expect(l10n.noProductsFound, 'কোনো পণ্য পাওয়া যায়নি');
      expect(l10n.noPurchasesFound, 'কোনো ক্রয় পাওয়া যায়নি');
      expect(l10n.noSalesFound, 'কোনো বিক্রয় পাওয়া যায়নি');
    });
  });
}
