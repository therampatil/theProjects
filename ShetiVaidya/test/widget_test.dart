import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sheti_vaidya/main.dart';
import 'package:sheti_vaidya/models/models.dart';
import 'package:sheti_vaidya/services/sheti_vaidya_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'Existing user flow: Welcome -> Phone + OTP -> Home -> Wallet Top-Up via Pay UPI -> Dynamic Duration Selection (min 5m, ₹15) -> Consultation -> Timeout -> History Details',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockShetiVaidyaRepository(
        authDelay: Duration.zero,
        matchDelay: const Duration(milliseconds: 250),
        replyDelay: const Duration(milliseconds: 400),
        pricing: const ConsultationPricing(
          feeInRupees: 15,
          duration: Duration(seconds: 3),
        ),
      );

      await tester.pumpWidget(ShetiVaidyaApp(repository: repo));

      // 1. Welcome Screen has no price tag, uses "तज्ज्ञांशी" (no "डॉक्टर")
      expect(find.text('शेतीवैद्य'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(find.textContaining('तज्ज्ञांशी'), findsOneWidget);
      expect(find.textContaining('डॉक्टर'), findsNothing);
      expect(find.textContaining('₹99'), findsNothing);
      expect(find.textContaining('₹15'), findsNothing);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      // 2. Existing phone (9876543210) + OTP goes straight to Home
      expect(find.text('मोबाईल क्रमांक टाका'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '9876543210');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).last, '1234');
      await tester.tap(find.text('Verify OTP'));
      await tester.pumpAndSettle();

      expect(find.text('तुमचे पीक निवडा'), findsOneWidget);
      expect(find.text('नमस्कार, राम पाटील'), findsOneWidget);
      expect(find.text('₹500'), findsOneWidget);

      // 3. Open Wallet & Payment page and add ₹100 via Pay UPI further pages
      await tester.tap(find.text('₹500'));
      await tester.pumpAndSettle();

      expect(find.text('वॉलेट व पेमेंट'), findsOneWidget);
      expect(find.text('उपलब्ध वॉलेट शिल्लक'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Add ₹100'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Add ₹100'), findsOneWidget);

      // Tap Add ₹100 -> routes to dedicated UpiPaymentScreen
      await tester.tap(find.text('Add ₹100'));
      await tester.pumpAndSettle();

      expect(find.text('UPI पेमेंट'), findsOneWidget);
      expect(find.text('Google Pay (GPay)'), findsOneWidget);
      expect(find.text('PhonePe'), findsOneWidget);
      expect(find.text('Pay ₹100 via Google Pay (GPay)'), findsOneWidget);

      // Proceed to Pay via UPI -> Processing Gateway screen
      await tester.tap(find.text('Pay ₹100 via Google Pay (GPay)'));
      await tester.pumpAndSettle();

      expect(find.text('UPI पेमेंट प्रक्रिया सुरू आहे'), findsOneWidget);
      expect(find.text('Simulate Instant Approval'), findsOneWidget);

      // Instant approval simulation -> Payment Success Receipt
      await tester.tap(find.text('Simulate Instant Approval'));
      await tester.pumpAndSettle();

      expect(find.text('पेमेंट यशस्वी झाले!'), findsOneWidget);
      expect(find.text('पेमेंट पावती'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Back on WalletScreen with balance ₹600
      await tester.scrollUntilVisible(
        find.text('₹600'),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('₹600'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('₹600'), findsOneWidget);

      // 4. Select Crop + attach pre-call photo -> Find Expert
      await tester.tap(find.text('कापूस'));
      await tester.pump();

      await tester.scrollUntilVisible(
        find.text('Add Photo'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Add Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('पिवळी पडलेली पाने'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Find Expert'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.textContaining('कापूस पिकासाठी तज्ज्ञ शोधत आहोत'),
        findsOneWidget,
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // Dynamic duration & fee tests on MatchExpertScreen:
      // Minimum 5 minutes default
      expect(find.text('5 मिनिटे'), findsWidgets);
      expect(find.text('किमान ५ मिनिटे आवश्यक'), findsOneWidget);
      expect(find.text('Pay ₹15 & Connect'), findsOneWidget);

      await tester.ensureVisible(find.byTooltip('५ मिनिटे वाढवा'));
      await tester.pumpAndSettle();

      // Tap + button to dynamically increase to 10 minutes (₹30)
      await tester.tap(find.byTooltip('५ मिनिटे वाढवा'));
      await tester.pumpAndSettle();
      expect(find.text('10 मिनिटे'), findsWidgets);
      expect(find.text('Pay ₹30 & Connect'), findsOneWidget);

      // Tap preset chip 15 min (₹45)
      await tester.ensureVisible(find.text('15 मि.'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15 मि.'));
      await tester.pumpAndSettle();
      expect(find.text('15 मिनिटे'), findsWidgets);
      expect(find.text('Pay ₹45 & Connect'), findsOneWidget);

      // Tap preset chip 5 min -> back to minimum 5 min (₹15)
      await tester.ensureVisible(find.text('5 मि.'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5 मि.'));
      await tester.pumpAndSettle();
      expect(find.text('5 मिनिटे'), findsWidgets);
      expect(find.text('Pay ₹15 & Connect'), findsOneWidget);

      // Decrement button is disabled when at 5 minutes
      await tester.ensureVisible(find.byTooltip('वेळ कमी करा (किमान ५ मि.)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('वेळ कमी करा (किमान ५ मि.)'));
      await tester.pumpAndSettle();
      expect(find.text('5 मिनिटे'), findsWidgets); // Still 5 minutes!

      await tester.tap(find.text('Pay ₹15 & Connect'));
      await tester.pumpAndSettle();

      // 5. Consultation auto-replies to photo + allows live chat
      expect(find.text('व्हिडिओ कॉल जोडलेले आहे'), findsOneWidget);
      expect(find.text('00:03'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pump(const Duration(milliseconds: 260));
      expect(
        find.textContaining('तुमचा "पिवळी पडलेली पाने" फोटो पाहिला'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Minimize Video'));
      await tester.pumpAndSettle();
      expect(find.text('कापूस: पिवळी पडलेली पाने'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField),
        'माझ्या पिकाची पाने पिवळी पडत आहेत',
      );
      await tester.tap(find.text('Send'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('माझ्या पिकाची पाने पिवळी पडत आहेत'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        find.textContaining('नत्र (युरिया) किंवा सूक्ष्म अन्नद्रव्यांची कमतरता'),
        findsOneWidget,
      );

      // 6. Time expires -> Summary -> Back to Home (600 - 15 = 585) + History tab
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('सल्ला वेळ मर्यादा पूर्ण झाली'), findsOneWidget);
      expect(find.text('तज्ज्ञांचा सल्ला व टिप'), findsOneWidget);

      await tester.tap(find.text('Back to Home'));
      await tester.pumpAndSettle();

      expect(find.text('₹585'), findsOneWidget);

      // 7. Check History and open full Consultation Detail Sheet
      await tester.tap(find.text('मागील सल्ले'));
      await tester.pumpAndSettle();
      expect(find.text('आज'), findsOneWidget);

      await tester.tap(find.text('तपशील पहा').first);
      await tester.pumpAndSettle();

      expect(find.text('तज्ज्ञांचा सल्ला व मार्गदर्शन'), findsOneWidget);
      expect(find.text('Share Advice'), findsOneWidget);
      await tester.tap(find.text('Share Advice'));
      await tester.pumpAndSettle();
      expect(find.text('सल्ला व माहिती कॉपी करण्यात आली!'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Dedicated Profile screen: View details, edit name & village, Kisan Helpline, and persist to Home',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockShetiVaidyaRepository(
        authDelay: Duration.zero,
        matchDelay: Duration.zero,
        replyDelay: Duration.zero,
      );
      await tester.pumpWidget(ShetiVaidyaApp(repository: repo));

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      // Login existing user
      await tester.enterText(find.byType(TextFormField).first, '9876543210');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).last, '1234');
      await tester.tap(find.text('Verify OTP'));
      await tester.pumpAndSettle();

      expect(find.text('नमस्कार, राम पाटील'), findsOneWidget);

      // Tap profile icon button in header
      await tester.tap(find.byTooltip('माझी प्रोफाइल'));
      await tester.pumpAndSettle();

      expect(find.text('माझी प्रोफाइल'), findsOneWidget);
      expect(find.text('+91 9876543210 • माळेगाव बुद्रुक, ता. बारामती'), findsOneWidget);
      expect(find.text('प्रमाणित शेतकरी खाते ✓'), findsOneWidget);

      // Check Kisan helpline bottom sheet
      await tester.ensureVisible(find.text('शेतकरी मदत केंद्र (Helpline)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('शेतकरी मदत केंद्र (Helpline)'));
      await tester.pumpAndSettle();

      expect(find.text('किसान कॉल सेंटर (Kisan Call Center)'), findsOneWidget);
      expect(find.text('टोल-फ्री: 1800-180-1551 (२४/७ कृषी सल्ला)'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Edit name in Profile
      await tester.ensureVisible(find.text('Save Profile'));
      await tester.pumpAndSettle();
      final nameField = find.widgetWithText(TextFormField, 'राम पाटील');
      await tester.enterText(nameField, 'रामराव पाटील');

      await tester.tap(find.text('Save Profile'));
      await tester.pumpAndSettle();

      expect(find.text('प्रोफाइल माहिती यशस्वीरित्या जतन केली!'), findsOneWidget);

      // Navigate back to Home and verify updated name
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('नमस्कार, रामराव पाटील'), findsOneWidget);
    },
  );

  testWidgets(
    'New user flow: Phone + OTP -> Profile Setup (Name, Address, Taluka) -> Busy Retry -> UPI Consultation Connect -> Extend +5m -> End Call',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockShetiVaidyaRepository(
        authDelay: Duration.zero,
        matchDelay: Duration.zero,
        replyDelay: Duration.zero,
        simulateFirstMatchBusy: true,
        pricing: const ConsultationPricing(
          feeInRupees: 15,
          duration: Duration(seconds: 90),
          extensionFeeInRupees: 15,
          extensionDuration: Duration(minutes: 5),
        ),
      );
      await tester.pumpWidget(ShetiVaidyaApp(repository: repo));

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      // New phone number -> OTP -> Profile Setup
      await tester.enterText(find.byType(TextFormField).first, '9123456789');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();

      // Resend OTP test
      expect(find.text('Resend OTP'), findsOneWidget);
      await tester.tap(find.text('Resend OTP'));
      await tester.pump();
      expect(find.text('ओटीपी पुन्हा पाठवला आहे: 1234'), findsOneWidget);
      ScaffoldMessenger.of(tester.element(find.text('Resend OTP'))).clearSnackBars();
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).last, '4321');
      await tester.tap(find.text('Verify OTP'));
      await tester.pumpAndSettle();

      expect(find.text('शेतकरी माहिती भरा'), findsOneWidget);
      final profileFields = find.byType(TextFormField);
      await tester.enterText(profileFields.at(0), 'सुरेश शिंदे');
      await tester.enterText(profileFields.at(1), 'पिंपळगाव बसवंत');
      await tester.enterText(profileFields.at(2), 'निफाड');
      await tester.tap(find.text('Save & Continue'));
      await tester.pumpAndSettle();

      expect(find.text('नमस्कार, सुरेश शिंदे'), findsOneWidget);
      expect(find.text('पिंपळगाव बसवंत, ता. निफाड'), findsOneWidget);

      await tester.tap(find.text('सोयाबीन'));
      await tester.pump();
      await tester.tap(find.text('Find Expert'));
      await tester.pumpAndSettle();

      // Busy expert -> Retry -> connects
      expect(find.text('सध्या सर्व कृषी तज्ज्ञ व्यस्त आहेत'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      // Select UPI Payment method
      await tester.scrollUntilVisible(
        find.text('UPI पेमेंट'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('UPI पेमेंट'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pay ₹15 & Connect'));
      await tester.pumpAndSettle();

      // UpiPaymentScreen opens for Consultation fee
      expect(find.text('UPI पेमेंट'), findsOneWidget);
      expect(find.text('₹15'), findsWidgets);
      await tester.tap(find.textContaining('Pay ₹15 via'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Simulate Instant Approval'));
      await tester.pumpAndSettle();

      expect(find.text('पेमेंट यशस्वी झाले!'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Consultation Screen launched
      expect(find.text('व्हिडिओ कॉल जोडलेले आहे'), findsOneWidget);

      // Extend +5m for ₹15
      expect(find.text('Extend +5m (₹15)'), findsOneWidget);
      await tester.tap(find.text('Extend +5m (₹15)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('06:2'), findsOneWidget);

      // Switch camera & toggle network preview
      await tester.tap(find.byTooltip('Switch Camera'));
      await tester.pump();
      expect(find.text('मागील कॅमेरा'), findsOneWidget);

      await tester.tap(find.text('व्हिडिओ कॉल जोडलेले आहे'));
      await tester.pump();
      expect(
        find.text('नेटवर्क कमकुवत — पुन्हा जोडत आहोत...'),
        findsOneWidget,
      );

      // Attach chat photo & zoom preview
      await tester.tap(find.byTooltip('Attach Crop Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('पानांवर काळे / तपकिरी डाग'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('पानांवर काळे / तपकिरी डाग'));
      await tester.pumpAndSettle();
      expect(find.text('झूम करण्यासाठी दोन बोटांनी मोठे करा.'), findsOneWidget);

      await tester.tap(find.byTooltip('Close Preview'));
      await tester.pumpAndSettle();

      // Manual End Call -> Summary -> Back to Home
      await tester.tap(find.byTooltip('End Call'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('End Call'));
      await tester.pumpAndSettle();

      expect(find.text('सल्लामसलत पूर्ण झाली'), findsOneWidget);
      expect(find.text('₹30'), findsOneWidget);

      await tester.tap(find.text('Back to Home'));
      await tester.pumpAndSettle();
      expect(find.text('नमस्कार, सुरेश शिंदे'), findsOneWidget);
    },
  );

  test('Dynamic pricing logic enforces ₹15 for 5 minutes and strict 5-minute minimum', () {
    // 1 to 5 minutes all evaluate to minimum base of ₹15
    expect(ConsultationPricing.calculateDynamicFee(1), 15);
    expect(ConsultationPricing.calculateDynamicFee(3), 15);
    expect(ConsultationPricing.calculateDynamicFee(5), 15);

    // 6 to 10 minutes evaluate to 2 blocks = ₹30
    expect(ConsultationPricing.calculateDynamicFee(6), 30);
    expect(ConsultationPricing.calculateDynamicFee(10), 30);

    // 11 to 15 minutes evaluate to 3 blocks = ₹45
    expect(ConsultationPricing.calculateDynamicFee(11), 45);
    expect(ConsultationPricing.calculateDynamicFee(15), 45);

    // 20 minutes = ₹60, 30 minutes = ₹90
    expect(ConsultationPricing.calculateDynamicFee(20), 60);
    expect(ConsultationPricing.calculateDynamicFee(30), 90);
  });
}
