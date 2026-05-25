import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Fire IoT App'**
  String get appTitle;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Fire IoT Dashboard'**
  String get dashboardTitle;

  /// No description provided for @allDevices.
  ///
  /// In en, this message translates to:
  /// **'All Devices'**
  String get allDevices;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @liveSensorData.
  ///
  /// In en, this message translates to:
  /// **'Live Sensor Data'**
  String get liveSensorData;

  /// No description provided for @emergencyControls.
  ///
  /// In en, this message translates to:
  /// **'Emergency Controls'**
  String get emergencyControls;

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devices;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @gas.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get gas;

  /// No description provided for @smoke.
  ///
  /// In en, this message translates to:
  /// **'Smoke'**
  String get smoke;

  /// No description provided for @activeAlerts.
  ///
  /// In en, this message translates to:
  /// **'Active Alerts'**
  String get activeAlerts;

  /// No description provided for @ventilationFan.
  ///
  /// In en, this message translates to:
  /// **'Ventilation Fan'**
  String get ventilationFan;

  /// No description provided for @warningLight.
  ///
  /// In en, this message translates to:
  /// **'Warning Light'**
  String get warningLight;

  /// No description provided for @alarmSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Alarm Speaker'**
  String get alarmSpeaker;

  /// No description provided for @running.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get running;

  /// No description provided for @stopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get stopped;

  /// No description provided for @activated.
  ///
  /// In en, this message translates to:
  /// **'Activated'**
  String get activated;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @safe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get safe;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @danger.
  ///
  /// In en, this message translates to:
  /// **'Danger'**
  String get danger;

  /// No description provided for @systemSafeMessage.
  ///
  /// In en, this message translates to:
  /// **'All devices are operating normally.'**
  String get systemSafeMessage;

  /// No description provided for @systemWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'Abnormal readings detected. Monitor the system closely.'**
  String get systemWarningMessage;

  /// No description provided for @systemDangerMessage.
  ///
  /// In en, this message translates to:
  /// **'Critical condition detected. Check gas, smoke, and fire risk immediately.'**
  String get systemDangerMessage;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// No description provided for @currentValue.
  ///
  /// In en, this message translates to:
  /// **'Current Value'**
  String get currentValue;

  /// No description provided for @threshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold'**
  String get threshold;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @deviceMode.
  ///
  /// In en, this message translates to:
  /// **'Device Mode'**
  String get deviceMode;

  /// No description provided for @customThresholdLater.
  ///
  /// In en, this message translates to:
  /// **'Custom threshold will be added later'**
  String get customThresholdLater;

  /// No description provided for @chartLater.
  ///
  /// In en, this message translates to:
  /// **'Chart UI can be added in next step'**
  String get chartLater;

  /// No description provided for @activeOn.
  ///
  /// In en, this message translates to:
  /// **'Active / ON'**
  String get activeOn;

  /// No description provided for @standbyOff.
  ///
  /// In en, this message translates to:
  /// **'Standby / OFF'**
  String get standbyOff;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @vietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get vietnamese;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @highGasDetected.
  ///
  /// In en, this message translates to:
  /// **'High Gas Level Detected'**
  String get highGasDetected;

  /// No description provided for @smokeRising.
  ///
  /// In en, this message translates to:
  /// **'Smoke Rising'**
  String get smokeRising;

  /// No description provided for @gasExceeded.
  ///
  /// In en, this message translates to:
  /// **'Gas concentration exceeded safe threshold.'**
  String get gasExceeded;

  /// No description provided for @smokeAbnormal.
  ///
  /// In en, this message translates to:
  /// **'Smoke value is increasing abnormally.'**
  String get smokeAbnormal;

  /// No description provided for @tempSensor.
  ///
  /// In en, this message translates to:
  /// **'Temperature Sensor'**
  String get tempSensor;

  /// No description provided for @gasSensor.
  ///
  /// In en, this message translates to:
  /// **'Gas Sensor'**
  String get gasSensor;

  /// No description provided for @smokeSensor.
  ///
  /// In en, this message translates to:
  /// **'Smoke Sensor'**
  String get smokeSensor;

  /// No description provided for @fan.
  ///
  /// In en, this message translates to:
  /// **'Ventilation Fan'**
  String get fan;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Warning Light'**
  String get light;

  /// No description provided for @speaker.
  ///
  /// In en, this message translates to:
  /// **'Alarm Speaker'**
  String get speaker;

  /// No description provided for @factoryA.
  ///
  /// In en, this message translates to:
  /// **'Factory Zone A'**
  String get factoryA;

  /// No description provided for @storageRoom.
  ///
  /// In en, this message translates to:
  /// **'Storage Room'**
  String get storageRoom;

  /// No description provided for @hallwayB.
  ///
  /// In en, this message translates to:
  /// **'Hallway B'**
  String get hallwayB;

  /// No description provided for @ceilingArea.
  ///
  /// In en, this message translates to:
  /// **'Ceiling Area'**
  String get ceilingArea;

  /// No description provided for @mainGate.
  ///
  /// In en, this message translates to:
  /// **'Main Gate'**
  String get mainGate;

  /// No description provided for @controlRoom.
  ///
  /// In en, this message translates to:
  /// **'Control Room'**
  String get controlRoom;

  /// No description provided for @minAgo.
  ///
  /// In en, this message translates to:
  /// **'min ago'**
  String get minAgo;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get now;

  /// No description provided for @alertsControl.
  ///
  /// In en, this message translates to:
  /// **'Control'**
  String get alertsControl;

  /// No description provided for @chart.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get chart;

  /// No description provided for @manualControlMode.
  ///
  /// In en, this message translates to:
  /// **'Manual Control Mode'**
  String get manualControlMode;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @auto.
  ///
  /// In en, this message translates to:
  /// **'AUTO'**
  String get auto;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'MANUAL'**
  String get manual;

  /// No description provided for @mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get mode;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
