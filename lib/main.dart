
import 'Merchant/Reports/PaymentCalendarScreen.dart';
import 'Merchant/Reports/ReportsScreen.dart';
import 'core/app_lock.dart';
import 'Merchant/More/more_screens.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:percelo_merchant/core/secure_store.dart';
import 'package:percelo_merchant/Merchant/Auth/ForgetPassword.dart';
import 'package:percelo_merchant/Merchant/Auth/Login.dart';
import 'package:percelo_merchant/Merchant/Auth/OTPVerification.dart';
import 'package:percelo_merchant/Merchant/Auth/PasswordVerify.dart';
import 'package:percelo_merchant/Merchant/Auth/Registration.dart';
import 'package:percelo_merchant/Merchant/Dashboard/Dashboard.dart';
import 'package:percelo_merchant/Merchant/Shell/MerchantShell.dart';
import 'package:percelo_merchant/Merchant/Stores/StoresScreen.dart';
import 'package:percelo_merchant/Merchant/Mission/MissionScreen.dart';
import 'package:percelo_merchant/Merchant/Orders/CreateOrderScreen.dart';
import 'package:percelo_merchant/Merchant/Parcel/EditParcel.dart';
import 'package:percelo_merchant/Merchant/Parcel/ParcelDetailScreen.dart';
import 'package:percelo_merchant/Merchant/Parcel/AllParcelsScreen.dart';
import 'package:percelo_merchant/Merchant/Dashboard/pricing/pricingPage.dart';
import 'package:percelo_merchant/Merchant/Dashboard/coverages/coveragesPage.dart';
import 'package:percelo_merchant/Merchant/Profile/ProfileScreen.dart';
import 'package:percelo_merchant/Merchant/Parcel/TrackParcel.dart';
import 'package:percelo_merchant/Merchant/Invoices/InvoicesScreen.dart';
import 'package:percelo_merchant/Merchant/Pickup/PickupRequest.dart';
import 'package:percelo_merchant/Merchant/Pickup/Pickups.dart';
import 'package:percelo_merchant/Merchant/Support/Support.dart';
import 'package:percelo_merchant/SplashScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await SecureStore.init();
  // Never print request/response bodies (tokens, phone numbers) in release.
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }
 /* await LocalizationService.init();*/
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  HttpOverrides.global =  MyHttpOverrides();

  runApp(GetMaterialApp(
    debugShowCheckedModeBanner: false,
    initialRoute: '/',
    // home: QuicktechIT_MerchantOTPVerification(),
    defaultTransition: Transition.fade,
    builder: (context, child) => LockGate(child: child ?? const SizedBox.shrink()),

    /*translations: LocalizationService(),
    locale: LocalizationService.fallbackLocale,
    fallbackLocale: LocalizationService.fallbackLocale,
    supportedLocales: LocalizationService.supportedLocales,*/
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    getPages: [
      GetPage(
        name: '/',
        page: () => QuickTechIT_SplashScreen(),
      ),
      GetPage(
        name: '/merchant/login',
        page: () => QuickTechItMerchantLogin(),
        transition: Transition.zoom,
      ),
      GetPage(
        name: '/merchant/otp/:phoneNumber',
        page: () => QuicktechItMerchantOtpVerification(),
      ),
      GetPage(
        name: '/merchant/reg',
        page: () => QuickTechIT_MerchantRegistration(),
      ),
      GetPage(
        name: '/merchant/password/reset',
        page: () => QuickTechIT_MerchantForgetPassword(),
      ),
      GetPage(
        name: '/merchant/password/verify/:id',
        page: () => QuickTechItMerchantPasswordVerify(),
      ),
      GetPage(
        name: '/merchant/home',
        page: () => const MerchantShell(),
        transition: Transition.zoom,
      ),
      // Old dashboard kept as a fallback.
      GetPage(
        name: '/merchant/home-classic',
        page: () => QuickTechIT_Dashboard(),
      ),
      GetPage(
        name: '/merchant/stores',
        page: () => const StoresScreen(),
      ),
      GetPage(
        name: '/merchant/mission',
        page: () => const MissionScreen(),
      ),
      GetPage(
        name: '/merchant/shell',
        page: () => const MerchantShell(),
      ),
      GetPage(
        name: '/merchant/order/new',
        page: () => const CreateOrderScreen(),
      ),
      GetPage(
        name: '/merchant/parcel/new',
        page: () => const CreateOrderScreen(),
      ),
      GetPage(
        name: '/merchant/parcel/list',
        page: () => const AllParcelsScreen(),
      ),
      GetPage(
        name: '/merchant/pricing',
        page: () => PricingPage(),
      ),
      GetPage(
        name: '/merchant/coverage',
        page: () => const CoveragesPage(),
      ),
      GetPage(
        name: '/merchant/parcel/track',
        page: () => QuickTechIT_TrackParcel(),
      ),
      GetPage(
        name: '/merchant/parcel/track/:trackId',
        page: () => const ParcelDetailScreen(),
      ),
      GetPage(
        name: '/merchant/parcel/details/:id',
        page: () => const ParcelDetailScreen(),
      ),
      GetPage(
        name: '/merchant/parcel/edit/:id',
        page: () => QuickTechIT_EditParcel(),
      ),
      GetPage(
        name: '/merchant/pickup/request/:type',
        page: () => QuickTechIT_PickupRequest(),
      ),
      GetPage(
        name: '/merchant/pickup/list',
        page: () => QuickTechIT_Pickups(),
      ),
      GetPage(
        name: '/merchant/payments',
        page: () => const InvoicesScreen(),
      ),
      GetPage(
        name: '/merchant/settings',
        page: () => const ProfileScreen(initialTab: 1),
      ),
      GetPage(
        name: '/merchant/payment-info',
        page: () => const ProfileScreen(paymentOnly: true),
      ),
      GetPage(
        name: '/merchant/profile',
        page: () => const ProfileScreen(),
      ),
      GetPage(name: '/merchant/operators', page: () => const OperatorsScreen()),
      GetPage(name: '/merchant/reports', page: () => const ReportsScreen()),
      GetPage(name: '/merchant/payment-calendar', page: () => const PaymentCalendarScreen()),
      GetPage(name: '/merchant/developer-api', page: () => const DeveloperApiScreen()),
      GetPage(
        name: '/merchant/support',
        page: () => QuickTechIT_Support(),
      ),
    ],
  ));
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          // Certificate checks are ON in release builds. Only debug builds may
          // skip them, and only for our own server (e.g. a staging cert).
          (X509Certificate cert, String host, int port) =>
              kDebugMode && host == 'parcelobd.com';
  }
}
