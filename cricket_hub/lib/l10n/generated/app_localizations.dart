import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('hi'),
    Locale('ta')
  ];

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @quickCreateTeam.
  ///
  /// In en, this message translates to:
  /// **'Create a team'**
  String get quickCreateTeam;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMyCricket.
  ///
  /// In en, this message translates to:
  /// **'My Cricket'**
  String get navMyCricket;

  /// No description provided for @navTours.
  ///
  /// In en, this message translates to:
  /// **'Tours'**
  String get navTours;

  /// No description provided for @navInternational.
  ///
  /// In en, this message translates to:
  /// **'Intl'**
  String get navInternational;

  /// No description provided for @navMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @menuProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get menuProfileTitle;

  /// No description provided for @menuSeason.
  ///
  /// In en, this message translates to:
  /// **'Your season'**
  String get menuSeason;

  /// No description provided for @menuCareerStats.
  ///
  /// In en, this message translates to:
  /// **'Career stats'**
  String get menuCareerStats;

  /// No description provided for @menuRuns.
  ///
  /// In en, this message translates to:
  /// **'RUNS'**
  String get menuRuns;

  /// No description provided for @menuWickets.
  ///
  /// In en, this message translates to:
  /// **'WICKETS'**
  String get menuWickets;

  /// No description provided for @menuAverage.
  ///
  /// In en, this message translates to:
  /// **'AVERAGE'**
  String get menuAverage;

  /// No description provided for @menuCareerBody.
  ///
  /// In en, this message translates to:
  /// **'Updated automatically after every completed match.'**
  String get menuCareerBody;

  /// No description provided for @menuExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get menuExplore;

  /// No description provided for @menuGroundBooking.
  ///
  /// In en, this message translates to:
  /// **'Ground booking'**
  String get menuGroundBooking;

  /// No description provided for @menuGroundBookingSub.
  ///
  /// In en, this message translates to:
  /// **'Find a place for your next game'**
  String get menuGroundBookingSub;

  /// No description provided for @menuUmpireBooking.
  ///
  /// In en, this message translates to:
  /// **'Umpire booking'**
  String get menuUmpireBooking;

  /// No description provided for @menuUmpireBookingSub.
  ///
  /// In en, this message translates to:
  /// **'Bring an official to match day'**
  String get menuUmpireBookingSub;

  /// No description provided for @menuMyBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get menuMyBookings;

  /// No description provided for @menuMyBookingsSub.
  ///
  /// In en, this message translates to:
  /// **'Your slots and QR codes'**
  String get menuMyBookingsSub;

  /// No description provided for @menuInternational.
  ///
  /// In en, this message translates to:
  /// **'International scores'**
  String get menuInternational;

  /// No description provided for @menuInternationalSub.
  ///
  /// In en, this message translates to:
  /// **'Follow the wider cricket world'**
  String get menuInternationalSub;

  /// No description provided for @menuForOwners.
  ///
  /// In en, this message translates to:
  /// **'For ground owners & umpires'**
  String get menuForOwners;

  /// No description provided for @menuOwnerPanel.
  ///
  /// In en, this message translates to:
  /// **'Ground owner panel'**
  String get menuOwnerPanel;

  /// No description provided for @menuOwnerPanelSub.
  ///
  /// In en, this message translates to:
  /// **'Own a ground? List it and manage bookings'**
  String get menuOwnerPanelSub;

  /// No description provided for @menuUmpireDashboard.
  ///
  /// In en, this message translates to:
  /// **'Umpire dashboard'**
  String get menuUmpireDashboard;

  /// No description provided for @menuUmpireDashboardSub.
  ///
  /// In en, this message translates to:
  /// **'Are you an umpire? Set up your listing and rates'**
  String get menuUmpireDashboardSub;

  /// No description provided for @menuLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get menuLanguage;

  /// No description provided for @menuLanguageSub.
  ///
  /// In en, this message translates to:
  /// **'English, हिन्दी, தமிழ்'**
  String get menuLanguageSub;

  /// No description provided for @menuLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get menuLogout;

  /// No description provided for @menuLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get menuLogoutTitle;

  /// No description provided for @menuLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'You can sign back in anytime to return to your teams.'**
  String get menuLogoutBody;

  /// No description provided for @menuTagline.
  ///
  /// In en, this message translates to:
  /// **'CricketHub · Local cricket. Pro level.'**
  String get menuTagline;

  /// No description provided for @menuStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get menuStaff;

  /// No description provided for @menuVerificationQueue.
  ///
  /// In en, this message translates to:
  /// **'Verification queue'**
  String get menuVerificationQueue;

  /// No description provided for @menuVerificationQueueSub.
  ///
  /// In en, this message translates to:
  /// **'Approve grounds and umpires'**
  String get menuVerificationQueueSub;

  /// No description provided for @menuPlayer.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get menuPlayer;

  /// No description provided for @intlTitle.
  ///
  /// In en, this message translates to:
  /// **'International'**
  String get intlTitle;

  /// No description provided for @intlTabLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get intlTabLive;

  /// No description provided for @intlTabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get intlTabUpcoming;

  /// No description provided for @intlTabRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get intlTabRecent;

  /// No description provided for @intlLiveNow.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get intlLiveNow;

  /// No description provided for @intlCompleted.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get intlCompleted;

  /// No description provided for @intlUpcomingLabel.
  ///
  /// In en, this message translates to:
  /// **'UPCOMING'**
  String get intlUpcomingLabel;

  /// No description provided for @intlEmptyLive.
  ///
  /// In en, this message translates to:
  /// **'No matches are live right now.'**
  String get intlEmptyLive;

  /// No description provided for @intlEmptyUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming matches listed.'**
  String get intlEmptyUpcoming;

  /// No description provided for @intlEmptyRecent.
  ///
  /// In en, this message translates to:
  /// **'No recent results yet.'**
  String get intlEmptyRecent;

  /// No description provided for @intlDemoBanner.
  ///
  /// In en, this message translates to:
  /// **'Demo data — these are sample matches, not live scores.'**
  String get intlDemoBanner;

  /// No description provided for @intlNoKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'International scores are coming soon'**
  String get intlNoKeyTitle;

  /// No description provided for @intlNoKeyBody.
  ///
  /// In en, this message translates to:
  /// **'Live international scores are not switched on in this version yet. Until then you can look around with demo matches.'**
  String get intlNoKeyBody;

  /// No description provided for @intlLoadDemo.
  ///
  /// In en, this message translates to:
  /// **'Show demo matches'**
  String get intlLoadDemo;

  /// No description provided for @intlErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach CricAPI. Check your connection.'**
  String get intlErrNetwork;

  /// No description provided for @intlErrInvalidKey.
  ///
  /// In en, this message translates to:
  /// **'CricAPI rejected the key. Check CRICAPI_KEY.'**
  String get intlErrInvalidKey;

  /// No description provided for @intlErrRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Daily CricAPI limit reached. Try again tomorrow.'**
  String get intlErrRateLimited;

  /// No description provided for @intlErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading scores.'**
  String get intlErrGeneric;

  /// No description provided for @intlScorecard.
  ///
  /// In en, this message translates to:
  /// **'Scorecard'**
  String get intlScorecard;

  /// No description provided for @intlBatting.
  ///
  /// In en, this message translates to:
  /// **'Batting'**
  String get intlBatting;

  /// No description provided for @intlBowling.
  ///
  /// In en, this message translates to:
  /// **'Bowling'**
  String get intlBowling;

  /// No description provided for @intlBatter.
  ///
  /// In en, this message translates to:
  /// **'Batter'**
  String get intlBatter;

  /// No description provided for @intlBowler.
  ///
  /// In en, this message translates to:
  /// **'Bowler'**
  String get intlBowler;

  /// No description provided for @intlRunsShort.
  ///
  /// In en, this message translates to:
  /// **'R'**
  String get intlRunsShort;

  /// No description provided for @intlBallsShort.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get intlBallsShort;

  /// No description provided for @intlFours.
  ///
  /// In en, this message translates to:
  /// **'4s'**
  String get intlFours;

  /// No description provided for @intlSixes.
  ///
  /// In en, this message translates to:
  /// **'6s'**
  String get intlSixes;

  /// No description provided for @intlStrikeRate.
  ///
  /// In en, this message translates to:
  /// **'SR'**
  String get intlStrikeRate;

  /// No description provided for @intlOversShort.
  ///
  /// In en, this message translates to:
  /// **'O'**
  String get intlOversShort;

  /// No description provided for @intlMaidensShort.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get intlMaidensShort;

  /// No description provided for @intlEconomy.
  ///
  /// In en, this message translates to:
  /// **'Econ'**
  String get intlEconomy;

  /// No description provided for @intlWicketsShort.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get intlWicketsShort;

  /// No description provided for @intlVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get intlVenue;

  /// No description provided for @intlNoScorecard.
  ///
  /// In en, this message translates to:
  /// **'The scorecard is not published for this match yet.'**
  String get intlNoScorecard;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the language for the app.'**
  String get languageSubtitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageHindi;

  /// No description provided for @languageTamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get languageTamil;

  /// No description provided for @notificationActionOpen.
  ///
  /// In en, this message translates to:
  /// **'OPEN'**
  String get notificationActionOpen;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Local cricket. Pro level.'**
  String get splashTagline;

  /// No description provided for @commonPleaseSignIn.
  ///
  /// In en, this message translates to:
  /// **'Please sign in.'**
  String get commonPleaseSignIn;

  /// No description provided for @myBookingsErrLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load bookings'**
  String get myBookingsErrLoad;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @umpiresTitle.
  ///
  /// In en, this message translates to:
  /// **'Umpires'**
  String get umpiresTitle;

  /// No description provided for @perHour.
  ///
  /// In en, this message translates to:
  /// **'per hour'**
  String get perHour;

  /// No description provided for @followLive.
  ///
  /// In en, this message translates to:
  /// **'Follow live'**
  String get followLive;

  /// No description provided for @liveNowBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE NOW'**
  String get liveNowBadge;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmBooking;

  /// No description provided for @availabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get availabilityTitle;

  /// No description provided for @noUmpireSelected.
  ///
  /// In en, this message translates to:
  /// **'No umpire selected.'**
  String get noUmpireSelected;

  /// No description provided for @myAvailability.
  ///
  /// In en, this message translates to:
  /// **'My availability'**
  String get myAvailability;

  /// No description provided for @chooseASlot.
  ///
  /// In en, this message translates to:
  /// **'Choose a slot'**
  String get chooseASlot;

  /// No description provided for @noGroundSelected.
  ///
  /// In en, this message translates to:
  /// **'No ground selected.'**
  String get noGroundSelected;

  /// No description provided for @closedOnThisDate.
  ///
  /// In en, this message translates to:
  /// **'Closed on this date'**
  String get closedOnThisDate;

  /// No description provided for @noSlotsConfigured.
  ///
  /// In en, this message translates to:
  /// **'No slots configured'**
  String get noSlotsConfigured;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @tournamentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tournaments'**
  String get tournamentsTitle;

  /// No description provided for @createTournament.
  ///
  /// In en, this message translates to:
  /// **'Create tournament'**
  String get createTournament;

  /// No description provided for @tournamentsErrLoad.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load tournaments'**
  String get tournamentsErrLoad;

  /// No description provided for @checkConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get checkConnection;

  /// No description provided for @tournamentsTagline.
  ///
  /// In en, this message translates to:
  /// **'Local cups, sorted.'**
  String get tournamentsTagline;

  /// No description provided for @tournamentsTaglineSub.
  ///
  /// In en, this message translates to:
  /// **'Follow fixtures, points and player leaders from one place.'**
  String get tournamentsTaglineSub;

  /// No description provided for @notificationFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'CricketHub update'**
  String get notificationFallbackTitle;

  /// No description provided for @notificationFallbackBody.
  ///
  /// In en, this message translates to:
  /// **'There is new match activity.'**
  String get notificationFallbackBody;

  /// No description provided for @homeAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You’re all caught up.'**
  String get homeAllCaughtUp;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bring your cricket community together.'**
  String get homeHeroSubtitle;

  /// No description provided for @homeLiveOnPitch.
  ///
  /// In en, this message translates to:
  /// **'Live on the pitch'**
  String get homeLiveOnPitch;

  /// No description provided for @homeErrMatches.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load matches'**
  String get homeErrMatches;

  /// No description provided for @homeNoLive.
  ///
  /// In en, this message translates to:
  /// **'No live matches right now'**
  String get homeNoLive;

  /// No description provided for @homeNoLiveSub.
  ///
  /// In en, this message translates to:
  /// **'The next great innings could be yours.'**
  String get homeNoLiveSub;

  /// No description provided for @homeYourFixtures.
  ///
  /// In en, this message translates to:
  /// **'Your fixtures'**
  String get homeYourFixtures;

  /// No description provided for @homeNoFixtures.
  ///
  /// In en, this message translates to:
  /// **'No fixtures yet'**
  String get homeNoFixtures;

  /// No description provided for @homeNoFixturesSub.
  ///
  /// In en, this message translates to:
  /// **'Set up two teams and schedule your first game.'**
  String get homeNoFixturesSub;

  /// No description provided for @notificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTooltip;

  /// No description provided for @matchStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get matchStatusCompleted;

  /// No description provided for @matchStatusAbandoned.
  ///
  /// In en, this message translates to:
  /// **'Abandoned'**
  String get matchStatusAbandoned;

  /// No description provided for @matchStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get matchStatusScheduled;

  /// No description provided for @myCricketErrLoad.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your teams. Please try again.'**
  String get myCricketErrLoad;

  /// No description provided for @myCricketYourSquads.
  ///
  /// In en, this message translates to:
  /// **'Your squads'**
  String get myCricketYourSquads;

  /// No description provided for @myCricketSquadsSub.
  ///
  /// In en, this message translates to:
  /// **'Manage your teams and keep your playing group together.'**
  String get myCricketSquadsSub;

  /// No description provided for @myCricketEmptySquad.
  ///
  /// In en, this message translates to:
  /// **'Your squad is ready for its first player.'**
  String get myCricketEmptySquad;

  /// No description provided for @removePlayer.
  ///
  /// In en, this message translates to:
  /// **'Remove player'**
  String get removePlayer;

  /// No description provided for @myCricketStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with your first team'**
  String get myCricketStartTitle;

  /// No description provided for @myCricketStartSub.
  ///
  /// In en, this message translates to:
  /// **'Add a team name and city, then invite your squad onto the field.'**
  String get myCricketStartSub;

  /// No description provided for @myCricketCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'Create your first team'**
  String get myCricketCreateFirst;

  /// No description provided for @addPlayerHint.
  ///
  /// In en, this message translates to:
  /// **'Add a player'**
  String get addPlayerHint;

  /// No description provided for @addPlayerTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add player'**
  String get addPlayerTooltip;

  /// No description provided for @loginEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Welcome to CricketHub'**
  String get loginEyebrow;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Your team. Your ground. Your moment.'**
  String get loginTagline;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to play'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your email and password.'**
  String get loginSubtitle;

  /// No description provided for @loginCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get loginCreateTitle;

  /// No description provided for @loginCreateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign up with your email and a password.'**
  String get loginCreateSubtitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get loginEmailHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get loginConfirmPasswordLabel;

  /// No description provided for @loginPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get loginPasswordHelp;

  /// No description provided for @loginShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get loginHidePassword;

  /// No description provided for @loginErrEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get loginErrEmail;

  /// No description provided for @loginErrPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get loginErrPasswordEmpty;

  /// No description provided for @loginErrPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get loginErrPasswordShort;

  /// No description provided for @loginErrPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two passwords do not match.'**
  String get loginErrPasswordMismatch;

  /// No description provided for @loginSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSignIn;

  /// No description provided for @loginSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get loginSigningIn;

  /// No description provided for @loginCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get loginCreateAccount;

  /// No description provided for @loginCreatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating account…'**
  String get loginCreatingAccount;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginNewHere.
  ///
  /// In en, this message translates to:
  /// **'New to CricketHub?'**
  String get loginNewHere;

  /// No description provided for @loginHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get loginHaveAccount;

  /// No description provided for @loginResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get loginResetTitle;

  /// No description provided for @loginResetSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, a link to reset the password is on its way. Check your inbox and the spam folder.'**
  String loginResetSent(String email);

  /// No description provided for @loginOr.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get loginOr;

  /// No description provided for @loginGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get loginGoogle;

  /// No description provided for @loginTerms.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our Terms of Service and Privacy Policy.'**
  String get loginTerms;

  /// No description provided for @profileErrName.
  ///
  /// In en, this message translates to:
  /// **'Add your name to continue.'**
  String get profileErrName;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Player profile'**
  String get profileTitle;

  /// No description provided for @profileHeadline.
  ///
  /// In en, this message translates to:
  /// **'Introduce yourself'**
  String get profileHeadline;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a few details so your teammates know who’s at the crease.'**
  String get profileSubtitle;

  /// No description provided for @profileDetails.
  ///
  /// In en, this message translates to:
  /// **'Player details'**
  String get profileDetails;

  /// No description provided for @profileDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get profileDisplayName;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rahul Sharma'**
  String get profileNameHint;

  /// No description provided for @profileBattingStyle.
  ///
  /// In en, this message translates to:
  /// **'Batting style'**
  String get profileBattingStyle;

  /// No description provided for @profileBowlingStyle.
  ///
  /// In en, this message translates to:
  /// **'Bowling style'**
  String get profileBowlingStyle;

  /// No description provided for @oversCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 over} other{{count} overs}}'**
  String oversCount(int count);

  /// No description provided for @homeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Your ground.\nYour game.'**
  String get homeHeroTitle;

  /// No description provided for @loginHeadline.
  ///
  /// In en, this message translates to:
  /// **'Every match\nstarts here.'**
  String get loginHeadline;

  /// No description provided for @k_0_full_day_booking_not_offered.
  ///
  /// In en, this message translates to:
  /// **'0 = full-day booking not offered'**
  String get k_0_full_day_booking_not_offered;

  /// No description provided for @k_5_wicket_hauls.
  ///
  /// In en, this message translates to:
  /// **'5-WICKET HAULS'**
  String get k_5_wicket_hauls;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @about_you.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get about_you;

  /// No description provided for @add_at_least_two_teams_before.
  ///
  /// In en, this message translates to:
  /// **'Add at least two teams before generating the schedule.'**
  String get add_at_least_two_teams_before;

  /// No description provided for @add_both_a_team_name_and.
  ///
  /// In en, this message translates to:
  /// **'Add both a team name and a city.'**
  String get add_both_a_team_name_and;

  /// No description provided for @add_ground.
  ///
  /// In en, this message translates to:
  /// **'Add ground'**
  String get add_ground;

  /// No description provided for @add_photo.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get add_photo;

  /// No description provided for @change_photo.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get change_photo;

  /// No description provided for @enter_a_phone_number.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number'**
  String get enter_a_phone_number;

  /// No description provided for @enter_your_name.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enter_your_name;

  /// No description provided for @profile_submitted.
  ///
  /// In en, this message translates to:
  /// **'Profile submitted — an admin will verify it.'**
  String get profile_submitted;

  /// No description provided for @profile_submitted_photo_failed.
  ///
  /// In en, this message translates to:
  /// **'Profile submitted, but the photo could not be uploaded.'**
  String get profile_submitted_photo_failed;

  /// No description provided for @submit_for_verification.
  ///
  /// In en, this message translates to:
  /// **'Submit for verification'**
  String get submit_for_verification;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get submitting;

  /// No description provided for @continue_to_toss.
  ///
  /// In en, this message translates to:
  /// **'Continue to toss'**
  String get continue_to_toss;

  /// No description provided for @no_teams_available.
  ///
  /// In en, this message translates to:
  /// **'No teams available'**
  String get no_teams_available;

  /// No description provided for @preparing_match.
  ///
  /// In en, this message translates to:
  /// **'Preparing match…'**
  String get preparing_match;

  /// No description provided for @select_a_team.
  ///
  /// In en, this message translates to:
  /// **'Select a team'**
  String get select_a_team;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @admins_only.
  ///
  /// In en, this message translates to:
  /// **'Admins only'**
  String get admins_only;

  /// No description provided for @afternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoon;

  /// No description provided for @ahmedabad.
  ///
  /// In en, this message translates to:
  /// **'Ahmedabad'**
  String get ahmedabad;

  /// No description provided for @amenities.
  ///
  /// In en, this message translates to:
  /// **'Amenities'**
  String get amenities;

  /// No description provided for @ask_the_organizer_to_regenerate_the.
  ///
  /// In en, this message translates to:
  /// **'Ask the organizer to regenerate the tournament schedule.'**
  String get ask_the_organizer_to_regenerate_the;

  /// No description provided for @batting_average.
  ///
  /// In en, this message translates to:
  /// **'BATTING AVERAGE'**
  String get batting_average;

  /// No description provided for @best_bowling.
  ///
  /// In en, this message translates to:
  /// **'BEST BOWLING'**
  String get best_bowling;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @back_to_home.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get back_to_home;

  /// No description provided for @bat_first.
  ///
  /// In en, this message translates to:
  /// **'Bat first'**
  String get bat_first;

  /// No description provided for @batting_side_a.
  ///
  /// In en, this message translates to:
  /// **'Batting side A'**
  String get batting_side_a;

  /// No description provided for @become_an_umpire.
  ///
  /// In en, this message translates to:
  /// **'Become an umpire'**
  String get become_an_umpire;

  /// No description provided for @bengaluru.
  ///
  /// In en, this message translates to:
  /// **'Bengaluru'**
  String get bengaluru;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// No description provided for @block_date.
  ///
  /// In en, this message translates to:
  /// **'Block date'**
  String get block_date;

  /// No description provided for @block_dates_you_cannot_officiate.
  ///
  /// In en, this message translates to:
  /// **'Block dates you cannot officiate'**
  String get block_dates_you_cannot_officiate;

  /// No description provided for @block_this_date.
  ///
  /// In en, this message translates to:
  /// **'Block this date?'**
  String get block_this_date;

  /// No description provided for @book_this_ground.
  ///
  /// In en, this message translates to:
  /// **'Book this ground'**
  String get book_this_ground;

  /// No description provided for @book_umpire.
  ///
  /// In en, this message translates to:
  /// **'Book umpire'**
  String get book_umpire;

  /// No description provided for @booking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get booking;

  /// No description provided for @booking_confirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking Confirmed'**
  String get booking_confirmed;

  /// No description provided for @booking_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled.'**
  String get booking_cancelled;

  /// No description provided for @booking_details.
  ///
  /// In en, this message translates to:
  /// **'Booking details'**
  String get booking_details;

  /// No description provided for @booking_is_processing.
  ///
  /// In en, this message translates to:
  /// **'Booking is processing'**
  String get booking_is_processing;

  /// No description provided for @booking_requests.
  ///
  /// In en, this message translates to:
  /// **'Booking requests'**
  String get booking_requests;

  /// No description provided for @booking_verified.
  ///
  /// In en, this message translates to:
  /// **'Booking verified'**
  String get booking_verified;

  /// No description provided for @bowl_first.
  ///
  /// In en, this message translates to:
  /// **'Bowl first'**
  String get bowl_first;

  /// No description provided for @bowling_side_b.
  ///
  /// In en, this message translates to:
  /// **'Bowling side B'**
  String get bowling_side_b;

  /// No description provided for @bring_every_fixture_together.
  ///
  /// In en, this message translates to:
  /// **'Bring every fixture together'**
  String get bring_every_fixture_together;

  /// No description provided for @build_your_squad.
  ///
  /// In en, this message translates to:
  /// **'Build your squad'**
  String get build_your_squad;

  /// No description provided for @camera_scanning_runs_in_the_android.
  ///
  /// In en, this message translates to:
  /// **'Camera scanning runs in the Android and iOS app.'**
  String get camera_scanning_runs_in_the_android;

  /// No description provided for @cancel_booking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancel_booking;

  /// No description provided for @cancel_this_booking.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get cancel_this_booking;

  /// No description provided for @cash_received_booking_confirmed.
  ///
  /// In en, this message translates to:
  /// **'Cash received — booking confirmed.'**
  String get cash_received_booking_confirmed;

  /// No description provided for @certifications.
  ///
  /// In en, this message translates to:
  /// **'Certifications'**
  String get certifications;

  /// No description provided for @choose_the_advancing_team.
  ///
  /// In en, this message translates to:
  /// **'Choose the advancing team'**
  String get choose_the_advancing_team;

  /// No description provided for @choose_the_sides.
  ///
  /// In en, this message translates to:
  /// **'Choose the sides'**
  String get choose_the_sides;

  /// No description provided for @choose_tournament_teams.
  ///
  /// In en, this message translates to:
  /// **'Choose tournament teams'**
  String get choose_tournament_teams;

  /// No description provided for @choose_your_teams_and_playing_format.
  ///
  /// In en, this message translates to:
  /// **'Choose your teams and playing format.'**
  String get choose_your_teams_and_playing_format;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @city_or_ground.
  ///
  /// In en, this message translates to:
  /// **'City or ground'**
  String get city_or_ground;

  /// No description provided for @clear_date.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clear_date;

  /// No description provided for @clear_search.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clear_search;

  /// No description provided for @closes.
  ///
  /// In en, this message translates to:
  /// **'Closes'**
  String get closes;

  /// No description provided for @competition_format.
  ///
  /// In en, this message translates to:
  /// **'Competition format'**
  String get competition_format;

  /// No description provided for @confirm_cash_you_received_from_organizers.
  ///
  /// In en, this message translates to:
  /// **'Confirm cash you received from organizers'**
  String get confirm_cash_you_received_from_organizers;

  /// No description provided for @confirm_the_toss_then_the_first.
  ///
  /// In en, this message translates to:
  /// **'Confirm the toss, then the first ball is yours.'**
  String get confirm_the_toss_then_the_first;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// No description provided for @could_not_load_the_queue.
  ///
  /// In en, this message translates to:
  /// **'Could not load the queue'**
  String get could_not_load_the_queue;

  /// No description provided for @couldn_t_load_fixtures.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load fixtures'**
  String get couldn_t_load_fixtures;

  /// No description provided for @couldn_t_load_teams.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load teams.'**
  String get couldn_t_load_teams;

  /// No description provided for @couldn_t_load_teams_please_try.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load teams. Please try again.'**
  String get couldn_t_load_teams_please_try;

  /// No description provided for @couldn_t_load_the_match.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the match.'**
  String get couldn_t_load_the_match;

  /// No description provided for @couldn_t_load_this_tournament.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this tournament'**
  String get couldn_t_load_this_tournament;

  /// No description provided for @create_a_profile_and_get_verified.
  ///
  /// In en, this message translates to:
  /// **'Create a profile and get verified to start taking matches.'**
  String get create_a_profile_and_get_verified;

  /// No description provided for @create_a_team_before_building_your.
  ///
  /// In en, this message translates to:
  /// **'Create a team before building your tournament.'**
  String get create_a_team_before_building_your;

  /// No description provided for @create_at_least_two_teams_before.
  ///
  /// In en, this message translates to:
  /// **'Create at least two teams before scheduling a match.'**
  String get create_at_least_two_teams_before;

  /// No description provided for @create_team.
  ///
  /// In en, this message translates to:
  /// **'Create team'**
  String get create_team;

  /// No description provided for @create_your_first_ground.
  ///
  /// In en, this message translates to:
  /// **'Create your first ground'**
  String get create_your_first_ground;

  /// No description provided for @customize_the_default_awards_nrr_breaks.
  ///
  /// In en, this message translates to:
  /// **'Customize the default awards. NRR breaks points ties.'**
  String get customize_the_default_awards_nrr_breaks;

  /// No description provided for @day_rate.
  ///
  /// In en, this message translates to:
  /// **'Day rate (₹)'**
  String get day_rate;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day ₹'**
  String get day;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @decline_this_request.
  ///
  /// In en, this message translates to:
  /// **'Decline this request?'**
  String get decline_this_request;

  /// No description provided for @distance_city_centre.
  ///
  /// In en, this message translates to:
  /// **'Distance (city centre)'**
  String get distance_city_centre;

  /// No description provided for @economy.
  ///
  /// In en, this message translates to:
  /// **'ECONOMY'**
  String get economy;

  /// No description provided for @earnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earnings;

  /// No description provided for @edit_ground.
  ///
  /// In en, this message translates to:
  /// **'Edit ground'**
  String get edit_ground;

  /// No description provided for @edit_profile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get edit_profile;

  /// No description provided for @end_date_must_be_after_the.
  ///
  /// In en, this message translates to:
  /// **'End date must be after the start date.'**
  String get end_date_must_be_after_the;

  /// No description provided for @ends_optional.
  ///
  /// In en, this message translates to:
  /// **'Ends (optional)'**
  String get ends_optional;

  /// No description provided for @equal_points_are_ranked_by_net.
  ///
  /// In en, this message translates to:
  /// **'Equal points are ranked by net run rate, then wins.'**
  String get equal_points_are_ranked_by_net;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @experience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experience;

  /// No description provided for @experience_years.
  ///
  /// In en, this message translates to:
  /// **'Experience (years)'**
  String get experience_years;

  /// No description provided for @extras.
  ///
  /// In en, this message translates to:
  /// **'Extras'**
  String get extras;

  /// No description provided for @fixtures.
  ///
  /// In en, this message translates to:
  /// **'FIXTURES'**
  String get fixtures;

  /// No description provided for @fall_of_wickets.
  ///
  /// In en, this message translates to:
  /// **'Fall of wickets'**
  String get fall_of_wickets;

  /// No description provided for @find_a_ground.
  ///
  /// In en, this message translates to:
  /// **'Find a Ground'**
  String get find_a_ground;

  /// No description provided for @fixtures_aren_t_ready_yet.
  ///
  /// In en, this message translates to:
  /// **'Fixtures aren’t ready yet'**
  String get fixtures_aren_t_ready_yet;

  /// No description provided for @follow_this_match_from_the_bell.
  ///
  /// In en, this message translates to:
  /// **'Follow this match from the bell above to get a push alert when play starts or a wicket falls.'**
  String get follow_this_match_from_the_bell;

  /// No description provided for @full_day.
  ///
  /// In en, this message translates to:
  /// **'Full day'**
  String get full_day;

  /// No description provided for @full_name.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get full_name;

  /// No description provided for @full_day_rate.
  ///
  /// In en, this message translates to:
  /// **'Full-day rate'**
  String get full_day_rate;

  /// No description provided for @full_day_rate_0_not_offered.
  ///
  /// In en, this message translates to:
  /// **'Full-day rate ₹ (0 = not offered)'**
  String get full_day_rate_0_not_offered;

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generate;

  /// No description provided for @generate_fixture_schedule.
  ///
  /// In en, this message translates to:
  /// **'Generate fixture schedule?'**
  String get generate_fixture_schedule;

  /// No description provided for @give_your_side_a_name_and.
  ///
  /// In en, this message translates to:
  /// **'Give your side a name and a home city. Add players afterwards from My Cricket → Teams.'**
  String get give_your_side_a_name_and;

  /// No description provided for @got_it.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get got_it;

  /// No description provided for @ground_name.
  ///
  /// In en, this message translates to:
  /// **'Ground name'**
  String get ground_name;

  /// No description provided for @ground_owner.
  ///
  /// In en, this message translates to:
  /// **'Ground owner'**
  String get ground_owner;

  /// No description provided for @high_score.
  ///
  /// In en, this message translates to:
  /// **'HIGH SCORE'**
  String get high_score;

  /// No description provided for @home_city.
  ///
  /// In en, this message translates to:
  /// **'Home city'**
  String get home_city;

  /// No description provided for @hourly_rate.
  ///
  /// In en, this message translates to:
  /// **'Hourly rate (₹)'**
  String get hourly_rate;

  /// No description provided for @hourly.
  ///
  /// In en, this message translates to:
  /// **'Hourly ₹'**
  String get hourly;

  /// No description provided for @how_long_will_you_play.
  ///
  /// In en, this message translates to:
  /// **'How long will you play?'**
  String get how_long_will_you_play;

  /// No description provided for @how_was_the_batter_out.
  ///
  /// In en, this message translates to:
  /// **'How was the batter out?'**
  String get how_was_the_batter_out;

  /// No description provided for @hyderabad.
  ///
  /// In en, this message translates to:
  /// **'Hyderabad'**
  String get hyderabad;

  /// No description provided for @innings_1.
  ///
  /// In en, this message translates to:
  /// **'INNINGS 1'**
  String get innings_1;

  /// No description provided for @innings_summary.
  ///
  /// In en, this message translates to:
  /// **'Innings summary'**
  String get innings_summary;

  /// No description provided for @it_may_have_been_removed_by.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed by its organizer.'**
  String get it_may_have_been_removed_by;

  /// No description provided for @keep_it.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keep_it;

  /// No description provided for @knockout_2.
  ///
  /// In en, this message translates to:
  /// **'Knockout'**
  String get knockout_2;

  /// No description provided for @knockout_bracket.
  ///
  /// In en, this message translates to:
  /// **'Knockout bracket'**
  String get knockout_bracket;

  /// No description provided for @league_standings.
  ///
  /// In en, this message translates to:
  /// **'League standings'**
  String get league_standings;

  /// No description provided for @leagues_officiated_playing_background.
  ///
  /// In en, this message translates to:
  /// **'Leagues officiated, playing background…'**
  String get leagues_officiated_playing_background;

  /// No description provided for @leave_a_review.
  ///
  /// In en, this message translates to:
  /// **'Leave a review'**
  String get leave_a_review;

  /// No description provided for @list_your_ground.
  ///
  /// In en, this message translates to:
  /// **'List your ground'**
  String get list_your_ground;

  /// No description provided for @list_your_ground_and_start_taking.
  ///
  /// In en, this message translates to:
  /// **'List your ground and start taking bookings.'**
  String get list_your_ground_and_start_taking;

  /// No description provided for @list_yourself_so_organizers_can_book.
  ///
  /// In en, this message translates to:
  /// **'List yourself so organizers can book you for matches.'**
  String get list_yourself_so_organizers_can_book;

  /// No description provided for @live_totals_from_completed_fixtures.
  ///
  /// In en, this message translates to:
  /// **'Live totals from completed fixtures.'**
  String get live_totals_from_completed_fixtures;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @loss.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get loss;

  /// No description provided for @matches.
  ///
  /// In en, this message translates to:
  /// **'MATCHES'**
  String get matches;

  /// No description provided for @my_grounds.
  ///
  /// In en, this message translates to:
  /// **'MY GROUNDS'**
  String get my_grounds;

  /// No description provided for @maintenance_private_tournament.
  ///
  /// In en, this message translates to:
  /// **'Maintenance, private tournament…'**
  String get maintenance_private_tournament;

  /// No description provided for @match_center.
  ///
  /// In en, this message translates to:
  /// **'Match Center'**
  String get match_center;

  /// No description provided for @match_setup.
  ///
  /// In en, this message translates to:
  /// **'Match Setup'**
  String get match_setup;

  /// No description provided for @match_closed_the_player_can_rate.
  ///
  /// In en, this message translates to:
  /// **'Match closed. The player can rate you now.'**
  String get match_closed_the_player_can_rate;

  /// No description provided for @match_day_starts_here.
  ///
  /// In en, this message translates to:
  /// **'Match day starts here'**
  String get match_day_starts_here;

  /// No description provided for @match_format.
  ///
  /// In en, this message translates to:
  /// **'Match format'**
  String get match_format;

  /// No description provided for @match_not_found.
  ///
  /// In en, this message translates to:
  /// **'Match not found'**
  String get match_not_found;

  /// No description provided for @money.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get money;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @most_tournament_runs.
  ///
  /// In en, this message translates to:
  /// **'Most tournament runs'**
  String get most_tournament_runs;

  /// No description provided for @most_tournament_wickets.
  ///
  /// In en, this message translates to:
  /// **'Most tournament wickets'**
  String get most_tournament_wickets;

  /// No description provided for @mumbai.
  ///
  /// In en, this message translates to:
  /// **'Mumbai'**
  String get mumbai;

  /// No description provided for @nrr_uses_cumulative_runs_scored_and.
  ///
  /// In en, this message translates to:
  /// **'NRR uses cumulative runs scored and conceded divided by legal balls. A completed all-out innings counts the full overs quota.'**
  String get nrr_uses_cumulative_runs_scored_and;

  /// No description provided for @name_bio_experience_and_rates.
  ///
  /// In en, this message translates to:
  /// **'Name, bio, experience and rates'**
  String get name_bio_experience_and_rates;

  /// No description provided for @new_batter_name.
  ///
  /// In en, this message translates to:
  /// **'New batter name'**
  String get new_batter_name;

  /// No description provided for @no_amenities_listed.
  ///
  /// In en, this message translates to:
  /// **'No amenities listed'**
  String get no_amenities_listed;

  /// No description provided for @no_balls_recorded_yet.
  ///
  /// In en, this message translates to:
  /// **'No balls recorded yet.'**
  String get no_balls_recorded_yet;

  /// No description provided for @no_balls_yet_waiting_for_the.
  ///
  /// In en, this message translates to:
  /// **'No balls yet — waiting for the first over!'**
  String get no_balls_yet_waiting_for_the;

  /// No description provided for @no_booking_requests_yet.
  ///
  /// In en, this message translates to:
  /// **'No booking requests yet'**
  String get no_booking_requests_yet;

  /// No description provided for @no_booking_selected.
  ///
  /// In en, this message translates to:
  /// **'No booking selected.'**
  String get no_booking_selected;

  /// No description provided for @no_fixtures_found.
  ///
  /// In en, this message translates to:
  /// **'No fixtures found'**
  String get no_fixtures_found;

  /// No description provided for @no_grounds_match_your_filters.
  ///
  /// In en, this message translates to:
  /// **'No grounds match your filters'**
  String get no_grounds_match_your_filters;

  /// No description provided for @no_grounds_waiting.
  ///
  /// In en, this message translates to:
  /// **'No grounds waiting'**
  String get no_grounds_waiting;

  /// No description provided for @no_grounds_yet.
  ///
  /// In en, this message translates to:
  /// **'No grounds yet'**
  String get no_grounds_yet;

  /// No description provided for @no_player_stats_yet.
  ///
  /// In en, this message translates to:
  /// **'No player stats yet.'**
  String get no_player_stats_yet;

  /// No description provided for @no_result.
  ///
  /// In en, this message translates to:
  /// **'No result'**
  String get no_result;

  /// No description provided for @no_reviews_yet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get no_reviews_yet;

  /// No description provided for @no_reviews_yet_2.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get no_reviews_yet_2;

  /// No description provided for @no_teams_added_yet_choose_teams.
  ///
  /// In en, this message translates to:
  /// **'No teams added yet. Choose teams from your CricketHub team list to continue.'**
  String get no_teams_added_yet_choose_teams;

  /// No description provided for @no_umpire_profile_loaded.
  ///
  /// In en, this message translates to:
  /// **'No umpire profile loaded.'**
  String get no_umpire_profile_loaded;

  /// No description provided for @no_umpires_waiting.
  ///
  /// In en, this message translates to:
  /// **'No umpires waiting'**
  String get no_umpires_waiting;

  /// No description provided for @non_striker_name.
  ///
  /// In en, this message translates to:
  /// **'Non-striker name'**
  String get non_striker_name;

  /// No description provided for @none_listed_yet.
  ///
  /// In en, this message translates to:
  /// **'None listed yet.'**
  String get none_listed_yet;

  /// No description provided for @not_valid.
  ///
  /// In en, this message translates to:
  /// **'Not valid'**
  String get not_valid;

  /// No description provided for @not_yet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get not_yet;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @orange_cap.
  ///
  /// In en, this message translates to:
  /// **'ORANGE CAP'**
  String get orange_cap;

  /// No description provided for @overs.
  ///
  /// In en, this message translates to:
  /// **'OVERS'**
  String get overs;

  /// No description provided for @one_last_call.
  ///
  /// In en, this message translates to:
  /// **'One last call'**
  String get one_last_call;

  /// No description provided for @open_crickethub_on_a_phone_to.
  ///
  /// In en, this message translates to:
  /// **'Open CricketHub on a phone to verify a booking QR.'**
  String get open_crickethub_on_a_phone_to;

  /// No description provided for @open_calendar.
  ///
  /// In en, this message translates to:
  /// **'Open calendar'**
  String get open_calendar;

  /// No description provided for @opening_bowler.
  ///
  /// In en, this message translates to:
  /// **'Opening bowler'**
  String get opening_bowler;

  /// No description provided for @opens.
  ///
  /// In en, this message translates to:
  /// **'Opens'**
  String get opens;

  /// No description provided for @or_type_a_new_bowler.
  ///
  /// In en, this message translates to:
  /// **'Or type a new bowler'**
  String get or_type_a_new_bowler;

  /// No description provided for @over_complete_next_bowler.
  ///
  /// In en, this message translates to:
  /// **'Over complete! Next bowler'**
  String get over_complete_next_bowler;

  /// No description provided for @overNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'OVER {number}'**
  String overNumberLabel(int number);

  /// No description provided for @overs_per_match.
  ///
  /// In en, this message translates to:
  /// **'Overs per match'**
  String get overs_per_match;

  /// No description provided for @pick_a_date.
  ///
  /// In en, this message translates to:
  /// **'PICK A DATE'**
  String get pick_a_date;

  /// No description provided for @pick_a_window.
  ///
  /// In en, this message translates to:
  /// **'PICK A WINDOW'**
  String get pick_a_window;

  /// No description provided for @price_breakdown.
  ///
  /// In en, this message translates to:
  /// **'PRICE BREAKDOWN'**
  String get price_breakdown;

  /// No description provided for @pts.
  ///
  /// In en, this message translates to:
  /// **'PTS'**
  String get pts;

  /// No description provided for @purple_cap.
  ///
  /// In en, this message translates to:
  /// **'PURPLE CAP'**
  String get purple_cap;

  /// No description provided for @participating_teams.
  ///
  /// In en, this message translates to:
  /// **'Participating teams'**
  String get participating_teams;

  /// No description provided for @payout_earned.
  ///
  /// In en, this message translates to:
  /// **'Payout earned'**
  String get payout_earned;

  /// No description provided for @pending_settlement.
  ///
  /// In en, this message translates to:
  /// **'Pending settlement'**
  String get pending_settlement;

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// No description provided for @phone_number.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phone_number;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @pick_a_rating_from_1_to.
  ///
  /// In en, this message translates to:
  /// **'Pick a rating from 1 to 5 first.'**
  String get pick_a_rating_from_1_to;

  /// No description provided for @pick_your_slot.
  ///
  /// In en, this message translates to:
  /// **'Pick your slot'**
  String get pick_your_slot;

  /// No description provided for @pitch_quality_lights_changing_rooms_staff.
  ///
  /// In en, this message translates to:
  /// **'Pitch quality, lights, changing rooms, staff…'**
  String get pitch_quality_lights_changing_rooms_staff;

  /// No description provided for @pitch_type.
  ///
  /// In en, this message translates to:
  /// **'Pitch type'**
  String get pitch_type;

  /// No description provided for @player_leaders_appear_here.
  ///
  /// In en, this message translates to:
  /// **'Player leaders appear here'**
  String get player_leaders_appear_here;

  /// No description provided for @point_at_the_organizer_s_qr.
  ///
  /// In en, this message translates to:
  /// **'Point at the organizer’s QR'**
  String get point_at_the_organizer_s_qr;

  /// No description provided for @points_and_nrr_are_calculated_automatically.
  ///
  /// In en, this message translates to:
  /// **'Points and NRR are calculated automatically after each completed fixture.'**
  String get points_and_nrr_are_calculated_automatically;

  /// No description provided for @points_configuration.
  ///
  /// In en, this message translates to:
  /// **'Points configuration'**
  String get points_configuration;

  /// No description provided for @points_system.
  ///
  /// In en, this message translates to:
  /// **'Points system'**
  String get points_system;

  /// No description provided for @price_low_high.
  ///
  /// In en, this message translates to:
  /// **'Price: Low → High'**
  String get price_low_high;

  /// No description provided for @pricing.
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get pricing;

  /// No description provided for @profile_photo.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profile_photo;

  /// No description provided for @profile_updated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get profile_updated;

  /// No description provided for @pune.
  ///
  /// In en, this message translates to:
  /// **'Pune'**
  String get pune;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'REVIEWS'**
  String get reviews;

  /// No description provided for @rating_high_low.
  ///
  /// In en, this message translates to:
  /// **'Rating: High → Low'**
  String get rating_high_low;

  /// No description provided for @ready_to_bowl.
  ///
  /// In en, this message translates to:
  /// **'Ready to bowl'**
  String get ready_to_bowl;

  /// No description provided for @reason_optional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get reason_optional;

  /// No description provided for @recent_balls.
  ///
  /// In en, this message translates to:
  /// **'Recent balls'**
  String get recent_balls;

  /// No description provided for @recent_form.
  ///
  /// In en, this message translates to:
  /// **'Recent form'**
  String get recent_form;

  /// No description provided for @refund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refund;

  /// No description provided for @request_declined.
  ///
  /// In en, this message translates to:
  /// **'Request declined.'**
  String get request_declined;

  /// No description provided for @resolve_tie.
  ///
  /// In en, this message translates to:
  /// **'Resolve tie'**
  String get resolve_tie;

  /// No description provided for @reviews_come_from_a_completed_booking.
  ///
  /// In en, this message translates to:
  /// **'Reviews come from a completed booking.'**
  String get reviews_come_from_a_completed_booking;

  /// No description provided for @round_robin_2.
  ///
  /// In en, this message translates to:
  /// **'Round robin'**
  String get round_robin_2;

  /// No description provided for @show_this_at_the_ground.
  ///
  /// In en, this message translates to:
  /// **'SHOW THIS AT THE GROUND'**
  String get show_this_at_the_ground;

  /// No description provided for @side_a.
  ///
  /// In en, this message translates to:
  /// **'SIDE A'**
  String get side_a;

  /// No description provided for @side_b.
  ///
  /// In en, this message translates to:
  /// **'SIDE B'**
  String get side_b;

  /// No description provided for @strike_rate.
  ///
  /// In en, this message translates to:
  /// **'STRIKE RATE'**
  String get strike_rate;

  /// No description provided for @save_selected_teams.
  ///
  /// In en, this message translates to:
  /// **'Save selected teams'**
  String get save_selected_teams;

  /// No description provided for @scan_qr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scan_qr;

  /// No description provided for @scan_a_booking_qr.
  ///
  /// In en, this message translates to:
  /// **'Scan a booking QR'**
  String get scan_a_booking_qr;

  /// No description provided for @scan_again.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get scan_again;

  /// No description provided for @scan_booking_qr.
  ///
  /// In en, this message translates to:
  /// **'Scan booking QR'**
  String get scan_booking_qr;

  /// No description provided for @scan_next.
  ///
  /// In en, this message translates to:
  /// **'Scan next'**
  String get scan_next;

  /// No description provided for @search_grounds_city_pitch.
  ///
  /// In en, this message translates to:
  /// **'Search grounds, city, pitch...'**
  String get search_grounds_city_pitch;

  /// No description provided for @send_back.
  ///
  /// In en, this message translates to:
  /// **'Send back'**
  String get send_back;

  /// No description provided for @send_in.
  ///
  /// In en, this message translates to:
  /// **'Send in'**
  String get send_in;

  /// No description provided for @set_the_competition_rules_first_you.
  ///
  /// In en, this message translates to:
  /// **'Set the competition rules first. You can choose app teams and generate the schedule next.'**
  String get set_the_competition_rules_first_you;

  /// No description provided for @set_up_a_match.
  ///
  /// In en, this message translates to:
  /// **'Set up a match'**
  String get set_up_a_match;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @slot_length.
  ///
  /// In en, this message translates to:
  /// **'Slot length'**
  String get slot_length;

  /// No description provided for @starts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get starts;

  /// No description provided for @striker_name.
  ///
  /// In en, this message translates to:
  /// **'Striker name'**
  String get striker_name;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @submitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted.'**
  String get submitted;

  /// No description provided for @t_nr.
  ///
  /// In en, this message translates to:
  /// **'T/NR'**
  String get t_nr;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'TARGET'**
  String get target;

  /// No description provided for @team.
  ///
  /// In en, this message translates to:
  /// **'TEAM'**
  String get team;

  /// No description provided for @teams.
  ///
  /// In en, this message translates to:
  /// **'TEAMS'**
  String get teams;

  /// No description provided for @this_over_number.
  ///
  /// In en, this message translates to:
  /// **'THIS OVER ({number})'**
  String this_over_number(int number);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get today;

  /// No description provided for @total_net_payout.
  ///
  /// In en, this message translates to:
  /// **'TOTAL NET PAYOUT'**
  String get total_net_payout;

  /// No description provided for @total_runs.
  ///
  /// In en, this message translates to:
  /// **'TOTAL RUNS'**
  String get total_runs;

  /// No description provided for @team_details.
  ///
  /// In en, this message translates to:
  /// **'Team details'**
  String get team_details;

  /// No description provided for @team_name.
  ///
  /// In en, this message translates to:
  /// **'Team name'**
  String get team_name;

  /// No description provided for @tennis_ball_by_default_toss_comes.
  ///
  /// In en, this message translates to:
  /// **'Tennis ball by default · toss comes next'**
  String get tennis_ball_by_default_toss_comes;

  /// No description provided for @thanks_for_the_review.
  ///
  /// In en, this message translates to:
  /// **'Thanks for the review!'**
  String get thanks_for_the_review;

  /// No description provided for @the_orange_cap_and_purple_cap.
  ///
  /// In en, this message translates to:
  /// **'The Orange Cap and Purple Cap lists update from completed tournament scorecards.'**
  String get the_orange_cap_and_purple_cap;

  /// No description provided for @the_ground_owner_scans_this_to.
  ///
  /// In en, this message translates to:
  /// **'The ground owner scans this to verify your booking.'**
  String get the_ground_owner_scans_this_to;

  /// No description provided for @the_organizer_can_add_teams_and.
  ///
  /// In en, this message translates to:
  /// **'The organizer can add teams and generate the schedule from Overview.'**
  String get the_organizer_can_add_teams_and;

  /// No description provided for @the_organizer_is_still_preparing_the.
  ///
  /// In en, this message translates to:
  /// **'The organizer is still preparing the team list and fixtures.'**
  String get the_organizer_is_still_preparing_the;

  /// No description provided for @the_scorecard_will_fill_in_as.
  ///
  /// In en, this message translates to:
  /// **'The scorecard will fill in as innings are completed.'**
  String get the_scorecard_will_fill_in_as;

  /// No description provided for @the_table_is_ready_for_play.
  ///
  /// In en, this message translates to:
  /// **'The table is ready for play'**
  String get the_table_is_ready_for_play;

  /// No description provided for @the_toss.
  ///
  /// In en, this message translates to:
  /// **'The toss'**
  String get the_toss;

  /// No description provided for @there_is_no_league_points_table.
  ///
  /// In en, this message translates to:
  /// **'There is no league points table for elimination matches. Follow each round in the Fixtures tab.'**
  String get there_is_no_league_points_table;

  /// No description provided for @tie.
  ///
  /// In en, this message translates to:
  /// **'Tie'**
  String get tie;

  /// No description provided for @tied_fixture_organizer_decision_required.
  ///
  /// In en, this message translates to:
  /// **'Tied fixture · organizer decision required'**
  String get tied_fixture_organizer_decision_required;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @tournament_details.
  ///
  /// In en, this message translates to:
  /// **'Tournament details'**
  String get tournament_details;

  /// No description provided for @tournament_leaders.
  ///
  /// In en, this message translates to:
  /// **'Tournament leaders'**
  String get tournament_leaders;

  /// No description provided for @tournament_name.
  ///
  /// In en, this message translates to:
  /// **'Tournament name'**
  String get tournament_name;

  /// No description provided for @tournament_not_found.
  ///
  /// In en, this message translates to:
  /// **'Tournament not found'**
  String get tournament_not_found;

  /// No description provided for @try_removing_a_filter_or_switch.
  ///
  /// In en, this message translates to:
  /// **'Try removing a filter or switch city.'**
  String get try_removing_a_filter_or_switch;

  /// No description provided for @umpire.
  ///
  /// In en, this message translates to:
  /// **'Umpire'**
  String get umpire;

  /// No description provided for @umpire_requested.
  ///
  /// In en, this message translates to:
  /// **'Umpire requested'**
  String get umpire_requested;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @up_to_5_photos_5mb_each.
  ///
  /// In en, this message translates to:
  /// **'Up to 5 photos, 5MB each. The first one becomes the cover image.'**
  String get up_to_5_photos_5mb_each;

  /// No description provided for @vs.
  ///
  /// In en, this message translates to:
  /// **'VS'**
  String get vs;

  /// No description provided for @weekly_settlements.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY SETTLEMENTS'**
  String get weekly_settlements;

  /// No description provided for @wicket.
  ///
  /// In en, this message translates to:
  /// **'WICKET'**
  String get wicket;

  /// No description provided for @wicket_next_batter.
  ///
  /// In en, this message translates to:
  /// **'WICKET! Next batter'**
  String get wicket_next_batter;

  /// No description provided for @weekday_rate_per_hour.
  ///
  /// In en, this message translates to:
  /// **'Weekday rate per hour'**
  String get weekday_rate_per_hour;

  /// No description provided for @weekday_hr.
  ///
  /// In en, this message translates to:
  /// **'Weekday ₹/hr'**
  String get weekday_hr;

  /// No description provided for @weekend_rate_per_hour.
  ///
  /// In en, this message translates to:
  /// **'Weekend rate per hour'**
  String get weekend_rate_per_hour;

  /// No description provided for @weekend_hr.
  ///
  /// In en, this message translates to:
  /// **'Weekend ₹/hr'**
  String get weekend_hr;

  /// No description provided for @weeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get weeks;

  /// No description provided for @what_did_they_choose.
  ///
  /// In en, this message translates to:
  /// **'What did they choose?'**
  String get what_did_they_choose;

  /// No description provided for @when_where.
  ///
  /// In en, this message translates to:
  /// **'When & where'**
  String get when_where;

  /// No description provided for @who_won_the_toss.
  ///
  /// In en, this message translates to:
  /// **'Who won the toss?'**
  String get who_won_the_toss;

  /// No description provided for @win.
  ///
  /// In en, this message translates to:
  /// **'Win'**
  String get win;

  /// No description provided for @winners_advance_automatically_fixtures_marked_tbd.
  ///
  /// In en, this message translates to:
  /// **'Winners advance automatically. Fixtures marked TBD unlock when the previous round is complete.'**
  String get winners_advance_automatically_fixtures_marked_tbd;

  /// No description provided for @years_of_experience.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get years_of_experience;

  /// No description provided for @you_are_not_listed_as_an.
  ///
  /// In en, this message translates to:
  /// **'You are not listed as an umpire'**
  String get you_are_not_listed_as_an;

  /// No description provided for @you_are_offline_scoring_continues_syncs.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Scoring continues — syncs automatically.'**
  String get you_are_offline_scoring_continues_syncs;

  /// No description provided for @you_can_rate_an_umpire_after.
  ///
  /// In en, this message translates to:
  /// **'You can rate an umpire after a completed booking.'**
  String get you_can_rate_an_umpire_after;

  /// No description provided for @you_can_undo_scoring_actions_during.
  ///
  /// In en, this message translates to:
  /// **'You can undo scoring actions during the match.'**
  String get you_can_undo_scoring_actions_during;

  /// No description provided for @your_rating_helps_other_organizers_pick.
  ///
  /// In en, this message translates to:
  /// **'Your rating helps other organizers pick a good ground.'**
  String get your_rating_helps_other_organizers_pick;

  /// No description provided for @e_g_ahmedabad.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ahmedabad'**
  String get e_g_ahmedabad;

  /// No description provided for @e_g_ahmedabad_monsoon_cup.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ahmedabad Monsoon Cup'**
  String get e_g_ahmedabad_monsoon_cup;

  /// No description provided for @e_g_ahmedabad_strikers.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ahmedabad Strikers'**
  String get e_g_ahmedabad_strikers;

  /// No description provided for @unverified.
  ///
  /// In en, this message translates to:
  /// **'unverified'**
  String get unverified;

  /// No description provided for @errFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {error}'**
  String errFailed(String error);

  /// No description provided for @errCouldNotConfirm.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm: {error}'**
  String errCouldNotConfirm(String error);

  /// No description provided for @errCouldNotCloseBooking.
  ///
  /// In en, this message translates to:
  /// **'Could not close the booking: {error}'**
  String errCouldNotCloseBooking(String error);

  /// No description provided for @errCouldNotPostReview.
  ///
  /// In en, this message translates to:
  /// **'Could not post review: {error}'**
  String errCouldNotPostReview(String error);

  /// No description provided for @errCouldNotCreateMatch.
  ///
  /// In en, this message translates to:
  /// **'Could not create match: {error}'**
  String errCouldNotCreateMatch(String error);

  /// No description provided for @errCouldNotStartMatch.
  ///
  /// In en, this message translates to:
  /// **'Could not start match: {error}'**
  String errCouldNotStartMatch(String error);

  /// No description provided for @errCouldNotUpdateAlerts.
  ///
  /// In en, this message translates to:
  /// **'Could not update match alerts: {error}'**
  String errCouldNotUpdateAlerts(String error);

  /// No description provided for @errCouldNotSaveInnings.
  ///
  /// In en, this message translates to:
  /// **'Could not save innings: {error}'**
  String errCouldNotSaveInnings(String error);

  /// No description provided for @errCouldNotUpdate.
  ///
  /// In en, this message translates to:
  /// **'Could not update: {error}'**
  String errCouldNotUpdate(String error);

  /// No description provided for @errCouldNotCreateTeam.
  ///
  /// In en, this message translates to:
  /// **'Could not create team: {error}'**
  String errCouldNotCreateTeam(String error);

  /// No description provided for @errCouldNotCreateTournament.
  ///
  /// In en, this message translates to:
  /// **'Could not create tournament: {error}'**
  String errCouldNotCreateTournament(String error);

  /// No description provided for @errCouldNotSaveTeams.
  ///
  /// In en, this message translates to:
  /// **'Could not save teams: {error}'**
  String errCouldNotSaveTeams(String error);

  /// No description provided for @errCouldNotGenerateFixtures.
  ///
  /// In en, this message translates to:
  /// **'Could not generate fixtures: {error}'**
  String errCouldNotGenerateFixtures(String error);

  /// No description provided for @errCouldNotResolveTie.
  ///
  /// In en, this message translates to:
  /// **'Could not resolve the tie: {error}'**
  String errCouldNotResolveTie(String error);

  /// No description provided for @errCouldNotLoadBookings.
  ///
  /// In en, this message translates to:
  /// **'Could not load bookings: {error}'**
  String errCouldNotLoadBookings(String error);

  /// No description provided for @errCouldNotDecline.
  ///
  /// In en, this message translates to:
  /// **'Could not decline: {error}'**
  String errCouldNotDecline(String error);

  /// No description provided for @errCouldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save: {error}'**
  String errCouldNotSave(String error);

  /// No description provided for @errCouldNotOpenGallery.
  ///
  /// In en, this message translates to:
  /// **'Could not open the gallery: {error}'**
  String errCouldNotOpenGallery(String error);

  /// No description provided for @adminQueueHelp.
  ///
  /// In en, this message translates to:
  /// **'This queue is for CricketHub staff. Ask an existing admin to add you under /admins in the Firebase Console.'**
  String get adminQueueHelp;

  /// No description provided for @cancellationPolicyConsent.
  ///
  /// In en, this message translates to:
  /// **'By confirming this booking you agree to the cancellation policy: full refund up to 24 hours before the slot, 50% up to 12 hours before, no refund after that. Refunds apply only to money paid online.'**
  String get cancellationPolicyConsent;

  /// No description provided for @ownerCashConfirmHelp.
  ///
  /// In en, this message translates to:
  /// **'The player pays you in cash at the ground. Confirm here so their QR becomes valid for check-in.'**
  String get ownerCashConfirmHelp;

  /// No description provided for @pickSlotHelp.
  ///
  /// In en, this message translates to:
  /// **'Use the calendar to pick a date and slots, or tap \"Book this ground\" below.'**
  String get pickSlotHelp;

  /// No description provided for @batterAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'A batter who is already out (or already at the crease) cannot come in again.'**
  String get batterAlreadyUsed;

  /// No description provided for @groundVerificationHelp.
  ///
  /// In en, this message translates to:
  /// **'Your ground goes to an admin for verification. You can take bookings once it is approved.'**
  String get groundVerificationHelp;

  /// No description provided for @managedByCricketHub.
  ///
  /// In en, this message translates to:
  /// **'Verification status and ratings are managed by CricketHub — they are not editable here.'**
  String get managedByCricketHub;

  /// No description provided for @managedByCricketHubUmpire.
  ///
  /// In en, this message translates to:
  /// **'Verified status, ratings and match counts are managed by CricketHub — they are not editable here.'**
  String get managedByCricketHubUmpire;

  /// No description provided for @noPendingRequestsHelp.
  ///
  /// In en, this message translates to:
  /// **'No pending requests. New bookings will show up here.'**
  String get noPendingRequestsHelp;

  /// No description provided for @umpireRequestHelp.
  ///
  /// In en, this message translates to:
  /// **'When an organizer books you, the request lands here. Confirm it once you have the cash.'**
  String get umpireRequestHelp;

  /// No description provided for @declineRequestHelp.
  ///
  /// In en, this message translates to:
  /// **'The organizer will be told you cannot officiate. Their slot is freed for someone else.'**
  String get declineRequestHelp;

  /// No description provided for @draftProfileHelp.
  ///
  /// In en, this message translates to:
  /// **'Your profile is a draft. Submit it for verification so organizers can find you.'**
  String get draftProfileHelp;

  /// No description provided for @umpireCashHelp.
  ///
  /// In en, this message translates to:
  /// **'Cash on ground: nothing is charged online. The umpire confirms the cash in the app, then this booking is locked in.'**
  String get umpireCashHelp;

  /// No description provided for @payCashHelp.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} in cash to {name} on the day. They will confirm the booking in the app once they receive it.'**
  String payCashHelp(String amount, String name);

  /// No description provided for @umpireReceives.
  ///
  /// In en, this message translates to:
  /// **'Umpire receives ₹{amount} after the platform fee.'**
  String umpireReceives(int amount);

  /// No description provided for @howWasName.
  ///
  /// In en, this message translates to:
  /// **'How was {name}?'**
  String howWasName(String name);

  /// No description provided for @teamReadyForMatchDay.
  ///
  /// In en, this message translates to:
  /// **'{name} is ready for match day.'**
  String teamReadyForMatchDay(String name);

  /// No description provided for @bookingStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String bookingStatusLabel(String status);

  /// No description provided for @teamsSelectedOf.
  ///
  /// In en, this message translates to:
  /// **'{selected}/{max} selected · at least 2 required'**
  String teamsSelectedOf(int selected, int max);

  /// No description provided for @teamsSavedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 team saved.} other{{count} teams saved.}}'**
  String teamsSavedCount(int count);

  /// No description provided for @scheduleReadyCount.
  ///
  /// In en, this message translates to:
  /// **'Schedule ready · {count, plural, =1{1 fixture} other{{count} fixtures}} created.'**
  String scheduleReadyCount(int count);

  /// No description provided for @locationAndDate.
  ///
  /// In en, this message translates to:
  /// **'{location} · {date}'**
  String locationAndDate(String location, String date);

  /// No description provided for @cityAndPlayers.
  ///
  /// In en, this message translates to:
  /// **'{city} · {count, plural, =0{no players} =1{1 player} other{{count} players}}'**
  String cityAndPlayers(String city, int count);

  /// No description provided for @cityAndRate.
  ///
  /// In en, this message translates to:
  /// **'{city} · ₹{rate}/hr'**
  String cityAndRate(String city, int rate);

  /// No description provided for @weekdayAndPitch.
  ///
  /// In en, this message translates to:
  /// **'Weekday • {pitch}'**
  String weekdayAndPitch(String pitch);

  /// No description provided for @groundAvailabilityHeader.
  ///
  /// In en, this message translates to:
  /// **'{name} · availability'**
  String groundAvailabilityHeader(String name);

  /// No description provided for @weekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String weekOf(String date);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @pointsShort.
  ///
  /// In en, this message translates to:
  /// **'{label} · {points} pts'**
  String pointsShort(String label, int points);

  /// No description provided for @roundLabel.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String roundLabel(String round);

  /// No description provided for @byeAdvances.
  ///
  /// In en, this message translates to:
  /// **'{round} · BYE — advances automatically'**
  String byeAdvances(String round);

  /// No description provided for @waitingForResult.
  ///
  /// In en, this message translates to:
  /// **'{round} · Waiting for previous result'**
  String waitingForResult(String round);

  /// No description provided for @loadingFixture.
  ///
  /// In en, this message translates to:
  /// **'{round} · Loading fixture'**
  String loadingFixture(String round);

  /// No description provided for @teamVsTeam.
  ///
  /// In en, this message translates to:
  /// **'{a} vs {b}'**
  String teamVsTeam(String a, String b);

  /// No description provided for @bookUmpireName.
  ///
  /// In en, this message translates to:
  /// **'Book {name}'**
  String bookUmpireName(String name);

  /// No description provided for @windowLabel.
  ///
  /// In en, this message translates to:
  /// **'{start}–{end} · {hours}h'**
  String windowLabel(String start, String end, int hours);

  /// No description provided for @battingTeamLabel.
  ///
  /// In en, this message translates to:
  /// **'{team} batting'**
  String battingTeamLabel(String team);

  /// No description provided for @bowlingLabel.
  ///
  /// In en, this message translates to:
  /// **'Bowling: {bowler}'**
  String bowlingLabel(String bowler);

  /// No description provided for @needRuns.
  ///
  /// In en, this message translates to:
  /// **'Need {runs}'**
  String needRuns(int runs);

  /// No description provided for @lastNForm.
  ///
  /// In en, this message translates to:
  /// **'LAST {count}'**
  String lastNForm(int count);

  /// No description provided for @umpireExpMatches.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{1 yr} other{{years} yrs}} · {matches, plural, =1{1 match} other{{matches} matches}}'**
  String umpireExpMatches(int years, int matches);

  /// No description provided for @umpireListLine.
  ///
  /// In en, this message translates to:
  /// **'{city} · {years} yrs · ₹{rate}/hr'**
  String umpireListLine(String city, int years, int rate);

  /// No description provided for @countLive.
  ///
  /// In en, this message translates to:
  /// **'{count} live'**
  String countLive(int count);

  /// No description provided for @countMatches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String countMatches(int count);

  /// No description provided for @hourlyRate.
  ///
  /// In en, this message translates to:
  /// **'₹{rate}/hr'**
  String hourlyRate(int rate);

  /// No description provided for @oversShort.
  ///
  /// In en, this message translates to:
  /// **'{value} ov'**
  String oversShort(String value);

  /// No description provided for @teamsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No teams} =1{1 team} other{{count} teams}}'**
  String teamsCount(int count);

  /// No description provided for @bookingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 booking} other{{count} bookings}}'**
  String bookingsCount(int count);

  /// No description provided for @errCouldNotLoadGrounds.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load grounds. Pull to refresh.'**
  String get errCouldNotLoadGrounds;

  /// No description provided for @letsPlay.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Play'**
  String get letsPlay;

  /// No description provided for @inningsHeader.
  ///
  /// In en, this message translates to:
  /// **'Innings {number} · {team}'**
  String inningsHeader(String number, String team);

  /// No description provided for @ballDetail.
  ///
  /// In en, this message translates to:
  /// **'Inn {innings} · {over} · {bowler} to {striker}'**
  String ballDetail(String innings, String over, String bowler, String striker);

  /// No description provided for @slotsSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No slot selected} =1{1 slot} other{{count} slots}}'**
  String slotsSelected(int count);

  /// No description provided for @runsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 run} other{{count} runs}}'**
  String runsCount(int count);

  /// No description provided for @runsExclaimed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 run!} other{{count} runs!}}'**
  String runsExclaimed(int count);

  /// No description provided for @extraWide.
  ///
  /// In en, this message translates to:
  /// **'Wide ball'**
  String get extraWide;

  /// No description provided for @extraNoBall.
  ///
  /// In en, this message translates to:
  /// **'No-ball'**
  String get extraNoBall;

  /// No description provided for @wicketEvent.
  ///
  /// In en, this message translates to:
  /// **'WICKET! {player} ({type})'**
  String wicketEvent(String player, String type);

  /// No description provided for @quickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do?'**
  String get quickActionsTitle;

  /// No description provided for @quickActionsBody.
  ///
  /// In en, this message translates to:
  /// **'Start a match, build a team, or find a ground.'**
  String get quickActionsBody;

  /// No description provided for @quickStartMatch.
  ///
  /// In en, this message translates to:
  /// **'Start a match'**
  String get quickStartMatch;

  /// No description provided for @quickStartMatchSub.
  ///
  /// In en, this message translates to:
  /// **'Set up teams, toss and live scoring'**
  String get quickStartMatchSub;

  /// No description provided for @quickCreateTeamSub.
  ///
  /// In en, this message translates to:
  /// **'Add players and start a squad'**
  String get quickCreateTeamSub;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @scoringLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave scoring?'**
  String get scoringLeaveTitle;

  /// No description provided for @scoringLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Every ball so far is saved on this phone. Pause to come back and continue later, or abandon the match if it will not be finished.'**
  String get scoringLeaveBody;

  /// No description provided for @scoringAbandon.
  ///
  /// In en, this message translates to:
  /// **'Abandon match'**
  String get scoringAbandon;

  /// No description provided for @scoringPauseLeave.
  ///
  /// In en, this message translates to:
  /// **'Pause & leave'**
  String get scoringPauseLeave;

  /// No description provided for @scoringKeepScoring.
  ///
  /// In en, this message translates to:
  /// **'Keep scoring'**
  String get scoringKeepScoring;

  /// No description provided for @scoringAbandonConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Abandon this match?'**
  String get scoringAbandonConfirmTitle;

  /// No description provided for @scoringAbandonConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The match will be closed with no result. This cannot be undone.'**
  String get scoringAbandonConfirmBody;

  /// No description provided for @matchAbandonedSnack.
  ///
  /// In en, this message translates to:
  /// **'Match abandoned.'**
  String get matchAbandonedSnack;

  /// No description provided for @errCouldNotAbandon.
  ///
  /// In en, this message translates to:
  /// **'Could not abandon the match: {error}'**
  String errCouldNotAbandon(String error);

  /// No description provided for @scoringEnterBatterName.
  ///
  /// In en, this message translates to:
  /// **'Enter the batter\'s name'**
  String get scoringEnterBatterName;

  /// No description provided for @scoringBatterDuplicate.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is already batting or already out'**
  String scoringBatterDuplicate(String name);

  /// No description provided for @scoringBowlerConsecutive.
  ///
  /// In en, this message translates to:
  /// **'{name} bowled the last over. Pick a different bowler.'**
  String scoringBowlerConsecutive(String name);

  /// No description provided for @scoringEnterBowlerName.
  ///
  /// In en, this message translates to:
  /// **'Enter the bowler\'s name'**
  String get scoringEnterBowlerName;

  /// No description provided for @scoringOpenersSame.
  ///
  /// In en, this message translates to:
  /// **'The two openers must be different players'**
  String get scoringOpenersSame;

  /// No description provided for @scoringFirstInningsComplete.
  ///
  /// In en, this message translates to:
  /// **'First innings complete'**
  String get scoringFirstInningsComplete;

  /// No description provided for @scoringMatchComplete.
  ///
  /// In en, this message translates to:
  /// **'Match complete'**
  String get scoringMatchComplete;

  /// No description provided for @scoringInningsLine.
  ///
  /// In en, this message translates to:
  /// **'{team}: {runs}/{wickets} in {overs} overs.'**
  String scoringInningsLine(String team, int runs, int wickets, String overs);

  /// No description provided for @scoringSetTargetBody.
  ///
  /// In en, this message translates to:
  /// **'Start the second innings. Target: {target}.'**
  String scoringSetTargetBody(int target);

  /// No description provided for @scoringPublishResultBody.
  ///
  /// In en, this message translates to:
  /// **'Save the final scorecard and publish the result.'**
  String get scoringPublishResultBody;

  /// No description provided for @scoringStartSecondInnings.
  ///
  /// In en, this message translates to:
  /// **'Start second innings'**
  String get scoringStartSecondInnings;

  /// No description provided for @scoringSaveFinish.
  ///
  /// In en, this message translates to:
  /// **'Save & finish'**
  String get scoringSaveFinish;

  /// No description provided for @scoringWideTitle.
  ///
  /// In en, this message translates to:
  /// **'Wide - extra runs taken?'**
  String get scoringWideTitle;

  /// No description provided for @scoringNoBallTitle.
  ///
  /// In en, this message translates to:
  /// **'No-ball - runs off the bat?'**
  String get scoringNoBallTitle;

  /// No description provided for @scoringByeTitle.
  ///
  /// In en, this message translates to:
  /// **'Byes - how many runs?'**
  String get scoringByeTitle;

  /// No description provided for @scoringLegByeTitle.
  ///
  /// In en, this message translates to:
  /// **'Leg byes - how many runs?'**
  String get scoringLegByeTitle;

  /// No description provided for @wicketBowled.
  ///
  /// In en, this message translates to:
  /// **'Bowled'**
  String get wicketBowled;

  /// No description provided for @wicketCaught.
  ///
  /// In en, this message translates to:
  /// **'Caught'**
  String get wicketCaught;

  /// No description provided for @wicketLbw.
  ///
  /// In en, this message translates to:
  /// **'LBW'**
  String get wicketLbw;

  /// No description provided for @wicketRunOut.
  ///
  /// In en, this message translates to:
  /// **'Run out'**
  String get wicketRunOut;

  /// No description provided for @wicketStumped.
  ///
  /// In en, this message translates to:
  /// **'Stumped'**
  String get wicketStumped;

  /// No description provided for @wicketHitWicket.
  ///
  /// In en, this message translates to:
  /// **'Hit wicket'**
  String get wicketHitWicket;

  /// No description provided for @scoringWhoIsOut.
  ///
  /// In en, this message translates to:
  /// **'Who is run out?'**
  String get scoringWhoIsOut;

  /// No description provided for @scoringStrikerLabel.
  ///
  /// In en, this message translates to:
  /// **'Striker'**
  String get scoringStrikerLabel;

  /// No description provided for @scoringNonStrikerLabel.
  ///
  /// In en, this message translates to:
  /// **'Non-striker'**
  String get scoringNonStrikerLabel;

  /// No description provided for @scoringOversCrr.
  ///
  /// In en, this message translates to:
  /// **'{overs} overs · CRR {crr}'**
  String scoringOversCrr(String overs, String crr);

  /// No description provided for @scoringBowlerFigures.
  ///
  /// In en, this message translates to:
  /// **'{overs} ov · {runs, plural, =1{1 run} other{{runs} runs}} · {wickets, plural, =1{1 wkt} other{{wickets} wkts}}'**
  String scoringBowlerFigures(String overs, int runs, int wickets);

  /// No description provided for @tabSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get tabSummary;

  /// No description provided for @tabScorecard.
  ///
  /// In en, this message translates to:
  /// **'Scorecard'**
  String get tabScorecard;

  /// No description provided for @tabCommentary.
  ///
  /// In en, this message translates to:
  /// **'Commentary'**
  String get tabCommentary;

  /// No description provided for @badgeLive.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get badgeLive;

  /// No description provided for @badgeFinal.
  ///
  /// In en, this message translates to:
  /// **'FINAL'**
  String get badgeFinal;

  /// No description provided for @badgeAbandoned.
  ///
  /// In en, this message translates to:
  /// **'ABANDONED'**
  String get badgeAbandoned;

  /// No description provided for @badgeUpcoming.
  ///
  /// In en, this message translates to:
  /// **'UPCOMING'**
  String get badgeUpcoming;

  /// No description provided for @matchAlertsOffTooltip.
  ///
  /// In en, this message translates to:
  /// **'Turn off match alerts'**
  String get matchAlertsOffTooltip;

  /// No description provided for @matchAlertsOnTooltip.
  ///
  /// In en, this message translates to:
  /// **'Follow match alerts'**
  String get matchAlertsOnTooltip;

  /// No description provided for @matchAlertsOffSnack.
  ///
  /// In en, this message translates to:
  /// **'Match alerts turned off.'**
  String get matchAlertsOffSnack;

  /// No description provided for @matchAlertsOnSnack.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified when this match starts or a wicket falls.'**
  String get matchAlertsOnSnack;

  /// No description provided for @updatingLive.
  ///
  /// In en, this message translates to:
  /// **'Updating live'**
  String get updatingLive;

  /// No description provided for @followForAlerts.
  ///
  /// In en, this message translates to:
  /// **'Follow for match alerts'**
  String get followForAlerts;

  /// No description provided for @oversMatchLabel.
  ///
  /// In en, this message translates to:
  /// **'{count}-over match'**
  String oversMatchLabel(int count);

  /// No description provided for @oversOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{overs} / {total} ov'**
  String oversOfTotal(String overs, int total);

  /// No description provided for @oversLong.
  ///
  /// In en, this message translates to:
  /// **'{overs} overs'**
  String oversLong(String overs);

  /// No description provided for @resultAbandoned.
  ///
  /// In en, this message translates to:
  /// **'Match abandoned - no result'**
  String get resultAbandoned;

  /// No description provided for @noBattingFigures.
  ///
  /// In en, this message translates to:
  /// **'No batting figures'**
  String get noBattingFigures;

  /// No description provided for @scorerBarTitle.
  ///
  /// In en, this message translates to:
  /// **'You are the scorer of this match'**
  String get scorerBarTitle;

  /// No description provided for @scorerBarResumeBody.
  ///
  /// In en, this message translates to:
  /// **'The scorecard is saved on this phone. Continue from the last ball.'**
  String get scorerBarResumeBody;

  /// No description provided for @scorerBarNoSnapshotBody.
  ///
  /// In en, this message translates to:
  /// **'The saved scorecard is not on this phone. Continue on the phone that was used for scoring, or abandon the match so it stops showing as live.'**
  String get scorerBarNoSnapshotBody;

  /// No description provided for @scoringResume.
  ///
  /// In en, this message translates to:
  /// **'Resume scoring'**
  String get scoringResume;

  /// No description provided for @teamFallback.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamFallback;

  /// No description provided for @batterFallback.
  ///
  /// In en, this message translates to:
  /// **'Batter'**
  String get batterFallback;

  /// No description provided for @bowlerFallback.
  ///
  /// In en, this message translates to:
  /// **'Bowler'**
  String get bowlerFallback;

  /// No description provided for @authErrProfileLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Please try again.'**
  String get authErrProfileLoad;

  /// No description provided for @authErrSession.
  ///
  /// In en, this message translates to:
  /// **'Could not restore your sign-in session.'**
  String get authErrSession;

  /// No description provided for @authErrGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Check your connection and try again.'**
  String get authErrGoogle;

  /// No description provided for @authErrWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is not correct.'**
  String get authErrWrongCredentials;

  /// No description provided for @authErrEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Sign in instead.'**
  String get authErrEmailInUse;

  /// No description provided for @authErrWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is too weak. Choose a longer one.'**
  String get authErrWeakPassword;

  /// No description provided for @authErrInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email address is not valid.'**
  String get authErrInvalidEmail;

  /// No description provided for @authErrAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authErrAccountDisabled;

  /// No description provided for @authErrEmailDisabled.
  ///
  /// In en, this message translates to:
  /// **'Email sign-in is not switched on for this app yet.'**
  String get authErrEmailDisabled;

  /// No description provided for @authErrEmailSignIn.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Please try again.'**
  String get authErrEmailSignIn;

  /// No description provided for @authErrSignUp.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account. Please try again.'**
  String get authErrSignUp;

  /// No description provided for @authErrPasswordReset.
  ///
  /// In en, this message translates to:
  /// **'Could not send the reset email. Please try again.'**
  String get authErrPasswordReset;

  /// No description provided for @authErrProfileSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile. Please try again.'**
  String get authErrProfileSave;

  /// No description provided for @routeFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'This page can\'t be opened on its own'**
  String get routeFallbackTitle;

  /// No description provided for @routeFallbackBody.
  ///
  /// In en, this message translates to:
  /// **'It was probably refreshed. Go back to home and open it again from there.'**
  String get routeFallbackBody;

  /// No description provided for @bkSlotTimeOver.
  ///
  /// In en, this message translates to:
  /// **'Time over'**
  String get bkSlotTimeOver;

  /// No description provided for @bkSlotAlreadyBooked.
  ///
  /// In en, this message translates to:
  /// **'Already booked'**
  String get bkSlotAlreadyBooked;

  /// No description provided for @bkRatePerHour.
  ///
  /// In en, this message translates to:
  /// **'₹{rate} / hour'**
  String bkRatePerHour(int rate);

  /// No description provided for @bkGroundBlockedDate.
  ///
  /// In en, this message translates to:
  /// **'The ground owner has blocked this date.'**
  String get bkGroundBlockedDate;

  /// No description provided for @bkGroundNoHours.
  ///
  /// In en, this message translates to:
  /// **'This ground has no opening hours set up yet.'**
  String get bkGroundNoHours;

  /// No description provided for @bkSlotsMustBeAdjacent.
  ///
  /// In en, this message translates to:
  /// **'Slots must be back-to-back, so your selection now starts from this slot.'**
  String get bkSlotsMustBeAdjacent;

  /// No description provided for @bkOrderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get bkOrderSummary;

  /// No description provided for @bkPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get bkPaymentMethod;

  /// No description provided for @bkPayOnline.
  ///
  /// In en, this message translates to:
  /// **'Online (UPI / Card / NetBanking)'**
  String get bkPayOnline;

  /// No description provided for @bkPayOnlineSub.
  ///
  /// In en, this message translates to:
  /// **'Razorpay secure checkout'**
  String get bkPayOnlineSub;

  /// No description provided for @bkPayCash.
  ///
  /// In en, this message translates to:
  /// **'Cash on ground'**
  String get bkPayCash;

  /// No description provided for @bkPayCashSub.
  ///
  /// In en, this message translates to:
  /// **'Pay at the venue. The slot stays reserved for you until the owner confirms the cash.'**
  String get bkPayCashSub;

  /// No description provided for @bkOnlineAppOnly.
  ///
  /// In en, this message translates to:
  /// **'Available in the Android / iOS app only'**
  String get bkOnlineAppOnly;

  /// No description provided for @bkAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get bkAddNote;

  /// No description provided for @bkNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. \"Tournament semi-final, expect 25 players\"'**
  String get bkNoteHint;

  /// No description provided for @bkDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get bkDate;

  /// No description provided for @bkTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get bkTime;

  /// No description provided for @bkDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get bkDuration;

  /// No description provided for @bkHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String bkHours(int count);

  /// No description provided for @bkHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String bkHoursMinutes(int hours, int minutes);

  /// No description provided for @bkTotalToPay.
  ///
  /// In en, this message translates to:
  /// **'Total to pay'**
  String get bkTotalToPay;

  /// No description provided for @bkGroundCharges.
  ///
  /// In en, this message translates to:
  /// **'{hours} × ₹{rate}/hr'**
  String bkGroundCharges(String hours, int rate);

  /// No description provided for @bkFeeIncluded.
  ///
  /// In en, this message translates to:
  /// **'This price already includes the {pct}% platform fee ({fee}). Nothing extra is added.'**
  String bkFeeIncluded(int pct, String fee);

  /// No description provided for @bkConfirmCash.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking · pay cash at ground'**
  String get bkConfirmCash;

  /// No description provided for @bkPayAndBook.
  ///
  /// In en, this message translates to:
  /// **'Pay & book · {amount}'**
  String bkPayAndBook(String amount);

  /// No description provided for @bkSignInToBook.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to book.'**
  String get bkSignInToBook;

  /// No description provided for @bkPaymentNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'The payment was not completed. Please try again.'**
  String get bkPaymentNotCompleted;

  /// No description provided for @bkErrSlotTaken.
  ///
  /// In en, this message translates to:
  /// **'Someone else just took that time. Please pick another slot.'**
  String get bkErrSlotTaken;

  /// No description provided for @bkErrSlotChanged.
  ///
  /// In en, this message translates to:
  /// **'This can no longer be booked as shown — the time has passed, the date is closed or the price changed. Go back and pick it again.'**
  String get bkErrSlotChanged;

  /// No description provided for @bkErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'This listing is no longer available.'**
  String get bkErrNotFound;

  /// No description provided for @bkErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the booking. Check your connection and try again.'**
  String get bkErrGeneric;

  /// No description provided for @bkRazorpayDescription.
  ///
  /// In en, this message translates to:
  /// **'Ground booking at {name}'**
  String bkRazorpayDescription(String name);

  /// No description provided for @bkGround.
  ///
  /// In en, this message translates to:
  /// **'Ground'**
  String get bkGround;

  /// No description provided for @bkAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get bkAmountDue;

  /// No description provided for @bkTotalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get bkTotalPaid;

  /// No description provided for @bkPlatformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform fee'**
  String get bkPlatformFee;

  /// No description provided for @bkOwnerPayout.
  ///
  /// In en, this message translates to:
  /// **'Owner payout'**
  String get bkOwnerPayout;

  /// No description provided for @bkUmpirePayout.
  ///
  /// In en, this message translates to:
  /// **'Umpire payout'**
  String get bkUmpirePayout;

  /// No description provided for @bkMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get bkMethod;

  /// No description provided for @bkMethodCashUmpire.
  ///
  /// In en, this message translates to:
  /// **'Cash to umpire'**
  String get bkMethodCashUmpire;

  /// No description provided for @bkMethodOnline.
  ///
  /// In en, this message translates to:
  /// **'Online (Razorpay)'**
  String get bkMethodOnline;

  /// No description provided for @bkPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get bkPayment;

  /// No description provided for @bkOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get bkOrganizer;

  /// No description provided for @bkNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get bkNote;

  /// No description provided for @bkAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get bkAmount;

  /// No description provided for @bkStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get bkStatus;

  /// No description provided for @bkStatusHeld.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment'**
  String get bkStatusHeld;

  /// No description provided for @bkStatusPendingPayment.
  ///
  /// In en, this message translates to:
  /// **'Cash payment pending'**
  String get bkStatusPendingPayment;

  /// No description provided for @bkStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get bkStatusCancelled;

  /// No description provided for @bkStatusNoShow.
  ///
  /// In en, this message translates to:
  /// **'No-show'**
  String get bkStatusNoShow;

  /// No description provided for @bkStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get bkStatusDeclined;

  /// No description provided for @bkPayNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid yet'**
  String get bkPayNotPaid;

  /// No description provided for @bkPayPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get bkPayPaid;

  /// No description provided for @bkPayFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get bkPayFailed;

  /// No description provided for @bkPayRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get bkPayRefunded;

  /// No description provided for @bkRefundNone.
  ///
  /// In en, this message translates to:
  /// **'No refund'**
  String get bkRefundNone;

  /// No description provided for @bkRefundRequested.
  ///
  /// In en, this message translates to:
  /// **'Refund in progress'**
  String get bkRefundRequested;

  /// No description provided for @bkRefundFailed.
  ///
  /// In en, this message translates to:
  /// **'Refund failed — contact support'**
  String get bkRefundFailed;

  /// No description provided for @bkCancelRefundFull.
  ///
  /// In en, this message translates to:
  /// **'You paid {amount} online. You will get the full amount back.'**
  String bkCancelRefundFull(String amount);

  /// No description provided for @bkCancelRefundPartial.
  ///
  /// In en, this message translates to:
  /// **'The slot starts in less than 24 hours, so you will get {amount} back (50%).'**
  String bkCancelRefundPartial(String amount);

  /// No description provided for @bkCancelRefundNone.
  ///
  /// In en, this message translates to:
  /// **'The slot starts in less than 12 hours, so the amount you paid will not be refunded.'**
  String get bkCancelRefundNone;

  /// No description provided for @bkCancelNothingPaid.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been paid for this booking, so there is nothing to refund. The slot will be released.'**
  String get bkCancelNothingPaid;

  /// No description provided for @bkRateUmpire.
  ///
  /// In en, this message translates to:
  /// **'Rate this umpire'**
  String get bkRateUmpire;

  /// No description provided for @bkRateGround.
  ///
  /// In en, this message translates to:
  /// **'Rate this ground'**
  String get bkRateGround;

  /// No description provided for @bkConfirming.
  ///
  /// In en, this message translates to:
  /// **'Confirming…'**
  String get bkConfirming;

  /// No description provided for @bkCashReceivedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cash received — confirm booking'**
  String get bkCashReceivedConfirm;

  /// No description provided for @bkClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing…'**
  String get bkClosing;

  /// No description provided for @bkMatchPlayedClose.
  ///
  /// In en, this message translates to:
  /// **'Match played — close booking'**
  String get bkMatchPlayedClose;

  /// No description provided for @bkCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get bkCancelling;

  /// No description provided for @bkSlotReserved.
  ///
  /// In en, this message translates to:
  /// **'Slot reserved'**
  String get bkSlotReserved;

  /// No description provided for @bkSuccessCash.
  ///
  /// In en, this message translates to:
  /// **'Your slot is reserved. Pay cash at the venue.'**
  String get bkSuccessCash;

  /// No description provided for @bkSuccessQr.
  ///
  /// In en, this message translates to:
  /// **'Show this QR code at the venue.'**
  String get bkSuccessQr;

  /// No description provided for @bkViewBooking.
  ///
  /// In en, this message translates to:
  /// **'View booking'**
  String get bkViewBooking;

  /// No description provided for @bkCopyDetails.
  ///
  /// In en, this message translates to:
  /// **'Copy details'**
  String get bkCopyDetails;

  /// No description provided for @bkDetailsCopied.
  ///
  /// In en, this message translates to:
  /// **'Details copied.'**
  String get bkDetailsCopied;

  /// No description provided for @bkTabMine.
  ///
  /// In en, this message translates to:
  /// **'Booked by me'**
  String get bkTabMine;

  /// No description provided for @bkTabIncoming.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get bkTabIncoming;

  /// No description provided for @bkEmptyMineTitle.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet'**
  String get bkEmptyMineTitle;

  /// No description provided for @bkEmptyMineBody.
  ///
  /// In en, this message translates to:
  /// **'Browse grounds from the menu and book your first slot.'**
  String get bkEmptyMineBody;

  /// No description provided for @bkEmptyIncomingTitle.
  ///
  /// In en, this message translates to:
  /// **'No incoming bookings'**
  String get bkEmptyIncomingTitle;

  /// No description provided for @bkEmptyIncomingBody.
  ///
  /// In en, this message translates to:
  /// **'Bookings made on your grounds, or for you as an umpire, show up here.'**
  String get bkEmptyIncomingBody;

  /// No description provided for @bkUmpireNoRate.
  ///
  /// In en, this message translates to:
  /// **'This umpire has no rate set for this window.'**
  String get bkUmpireNoRate;

  /// No description provided for @bkPayInCash.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash'**
  String get bkPayInCash;

  /// No description provided for @bkBookingBusy.
  ///
  /// In en, this message translates to:
  /// **'Booking…'**
  String get bkBookingBusy;

  /// No description provided for @bkBookForCash.
  ///
  /// In en, this message translates to:
  /// **'Book for {amount} · pay cash'**
  String bkBookForCash(String amount);

  /// No description provided for @bkWindowPassed.
  ///
  /// In en, this message translates to:
  /// **'Already started today'**
  String get bkWindowPassed;

  /// No description provided for @bkWindowHourly.
  ///
  /// In en, this message translates to:
  /// **'{label} ({hours}h × ₹{rate})'**
  String bkWindowHourly(String label, int hours, int rate);

  /// No description provided for @bkWindowDayRate.
  ///
  /// In en, this message translates to:
  /// **'{label} (day rate)'**
  String bkWindowDayRate(String label);

  /// No description provided for @bkCouldNotLoadGround.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this ground. Check your connection and try again.'**
  String get bkCouldNotLoadGround;

  /// No description provided for @bkTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get bkTabOverview;

  /// No description provided for @bkTabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get bkTabCalendar;

  /// No description provided for @bkTabReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get bkTabReviews;

  /// No description provided for @bkReviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{(1 review)} other{({count} reviews)}}'**
  String bkReviewCount(int count);

  /// No description provided for @bkRatingsNoText.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rating recorded without a written review.} other{{count} ratings recorded without written reviews.}}'**
  String bkRatingsNoText(int count);

  /// No description provided for @bkReviewsAfterBooking.
  ///
  /// In en, this message translates to:
  /// **'Reviews appear here after a booking is completed.'**
  String get bkReviewsAfterBooking;

  /// No description provided for @bkCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get bkCopyAddress;

  /// No description provided for @bkAddressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied. Paste it into your maps app.'**
  String get bkAddressCopied;

  /// No description provided for @bkGroundDetailsCopied.
  ///
  /// In en, this message translates to:
  /// **'Ground details copied. Paste them into any chat to share.'**
  String get bkGroundDetailsCopied;

  /// No description provided for @bkPayCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get bkPayCashReceived;

  /// No description provided for @bkPayCashDue.
  ///
  /// In en, this message translates to:
  /// **'Cash due at the venue'**
  String get bkPayCashDue;

  /// No description provided for @bkPayNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay'**
  String get bkPayNotNeeded;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeHeroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'The local game, elevated'**
  String get homeHeroEyebrow;

  /// No description provided for @homeCreateMatch.
  ///
  /// In en, this message translates to:
  /// **'Create match'**
  String get homeCreateMatch;

  /// No description provided for @myCricketTabTeams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get myCricketTabTeams;

  /// No description provided for @myCricketTabCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get myCricketTabCareer;

  /// No description provided for @careerYourCareer.
  ///
  /// In en, this message translates to:
  /// **'Your career'**
  String get careerYourCareer;

  /// No description provided for @careerAppearances.
  ///
  /// In en, this message translates to:
  /// **'Career appearances'**
  String get careerAppearances;

  /// No description provided for @careerEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your career card updates by itself after a completed match that has you in the scorecard.'**
  String get careerEmptyBody;

  /// No description provided for @careerNoRecent.
  ///
  /// In en, this message translates to:
  /// **'No recent match details yet.'**
  String get careerNoRecent;

  /// No description provided for @careerRecentLine.
  ///
  /// In en, this message translates to:
  /// **'{runs, plural, =1{1 run} other{{runs} runs}} · {wickets, plural, =1{1 wicket} other{{wickets} wickets}} · {result}'**
  String careerRecentLine(int runs, int wickets, String result);

  /// No description provided for @careerMatchFallback.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get careerMatchFallback;

  /// No description provided for @careerVsTeam.
  ///
  /// In en, this message translates to:
  /// **'vs {team}'**
  String careerVsTeam(String team);

  /// No description provided for @careerResultWon.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get careerResultWon;

  /// No description provided for @careerResultLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get careerResultLost;

  /// No description provided for @careerResultTied.
  ///
  /// In en, this message translates to:
  /// **'Tied'**
  String get careerResultTied;

  /// No description provided for @careerResultPlayed.
  ///
  /// In en, this message translates to:
  /// **'Played'**
  String get careerResultPlayed;

  /// No description provided for @styleRightHandBat.
  ///
  /// In en, this message translates to:
  /// **'Right-hand bat'**
  String get styleRightHandBat;

  /// No description provided for @styleLeftHandBat.
  ///
  /// In en, this message translates to:
  /// **'Left-hand bat'**
  String get styleLeftHandBat;

  /// No description provided for @styleBowlNone.
  ///
  /// In en, this message translates to:
  /// **'I don’t bowl'**
  String get styleBowlNone;

  /// No description provided for @styleRightArmFast.
  ///
  /// In en, this message translates to:
  /// **'Right-arm fast'**
  String get styleRightArmFast;

  /// No description provided for @styleRightArmMedium.
  ///
  /// In en, this message translates to:
  /// **'Right-arm medium'**
  String get styleRightArmMedium;

  /// No description provided for @styleRightArmOffSpin.
  ///
  /// In en, this message translates to:
  /// **'Right-arm off-spin'**
  String get styleRightArmOffSpin;

  /// No description provided for @styleLeftArmFast.
  ///
  /// In en, this message translates to:
  /// **'Left-arm fast'**
  String get styleLeftArmFast;

  /// No description provided for @styleLeftArmMedium.
  ///
  /// In en, this message translates to:
  /// **'Left-arm medium'**
  String get styleLeftArmMedium;

  /// No description provided for @styleLeftArmOrthodox.
  ///
  /// In en, this message translates to:
  /// **'Left-arm orthodox'**
  String get styleLeftArmOrthodox;

  /// No description provided for @styleLeftArmChinaman.
  ///
  /// In en, this message translates to:
  /// **'Left-arm wrist-spin'**
  String get styleLeftArmChinaman;

  /// No description provided for @profileSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving profile…'**
  String get profileSaving;

  /// No description provided for @profileStartPlaying.
  ///
  /// In en, this message translates to:
  /// **'Start playing'**
  String get profileStartPlaying;

  /// No description provided for @squadErrEmptyName.
  ///
  /// In en, this message translates to:
  /// **'Type a player name first.'**
  String get squadErrEmptyName;

  /// No description provided for @squadErrDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in this squad.'**
  String squadErrDuplicate(String name);

  /// No description provided for @squadRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from the squad.'**
  String squadRemoved(String name);

  /// No description provided for @teamCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating team…'**
  String get teamCreating;

  /// No description provided for @reviewThisGround.
  ///
  /// In en, this message translates to:
  /// **'this ground'**
  String get reviewThisGround;

  /// No description provided for @reviewThisUmpire.
  ///
  /// In en, this message translates to:
  /// **'this umpire'**
  String get reviewThisUmpire;

  /// No description provided for @reviewTapStar.
  ///
  /// In en, this message translates to:
  /// **'Tap a star'**
  String get reviewTapStar;

  /// No description provided for @reviewPosting.
  ///
  /// In en, this message translates to:
  /// **'Posting…'**
  String get reviewPosting;

  /// No description provided for @reviewPost.
  ///
  /// In en, this message translates to:
  /// **'Post review'**
  String get reviewPost;

  /// No description provided for @reviewPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get reviewPoor;

  /// No description provided for @reviewBelowAverage.
  ///
  /// In en, this message translates to:
  /// **'Below average'**
  String get reviewBelowAverage;

  /// No description provided for @reviewDecent.
  ///
  /// In en, this message translates to:
  /// **'Decent'**
  String get reviewDecent;

  /// No description provided for @reviewGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get reviewGood;

  /// No description provided for @reviewExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get reviewExcellent;

  /// No description provided for @glSortRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get glSortRating;

  /// No description provided for @glSortPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get glSortPrice;

  /// No description provided for @glSortDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get glSortDistance;

  /// No description provided for @glMaxPriceChip.
  ///
  /// In en, this message translates to:
  /// **'≤ ₹{price}/hr'**
  String glMaxPriceChip(int price);

  /// No description provided for @glFromRate.
  ///
  /// In en, this message translates to:
  /// **'From ₹{rate}/hr'**
  String glFromRate(int rate);

  /// No description provided for @glFilterMaxPrice.
  ///
  /// In en, this message translates to:
  /// **'Max price (₹/hour)'**
  String get glFilterMaxPrice;

  /// No description provided for @pitchTurf.
  ///
  /// In en, this message translates to:
  /// **'Turf'**
  String get pitchTurf;

  /// No description provided for @pitchMatting.
  ///
  /// In en, this message translates to:
  /// **'Matting'**
  String get pitchMatting;

  /// No description provided for @pitchConcrete.
  ///
  /// In en, this message translates to:
  /// **'Concrete'**
  String get pitchConcrete;

  /// No description provided for @amenityFloodlights.
  ///
  /// In en, this message translates to:
  /// **'Floodlights'**
  String get amenityFloodlights;

  /// No description provided for @amenityPavilion.
  ///
  /// In en, this message translates to:
  /// **'Pavilion'**
  String get amenityPavilion;

  /// No description provided for @amenityParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get amenityParking;

  /// No description provided for @amenityChangeRoom.
  ///
  /// In en, this message translates to:
  /// **'Change room'**
  String get amenityChangeRoom;

  /// No description provided for @amenityCafeteria.
  ///
  /// In en, this message translates to:
  /// **'Cafeteria'**
  String get amenityCafeteria;

  /// No description provided for @amenityDrinkingWater.
  ///
  /// In en, this message translates to:
  /// **'Drinking water'**
  String get amenityDrinkingWater;

  /// No description provided for @tossStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting innings…'**
  String get tossStarting;

  /// No description provided for @tossStartScoring.
  ///
  /// In en, this message translates to:
  /// **'Start scoring'**
  String get tossStartScoring;

  /// No description provided for @scNotOut.
  ///
  /// In en, this message translates to:
  /// **'not out'**
  String get scNotOut;

  /// No description provided for @scOut.
  ///
  /// In en, this message translates to:
  /// **'out'**
  String get scOut;

  /// No description provided for @scBatterHeading.
  ///
  /// In en, this message translates to:
  /// **'BATTER'**
  String get scBatterHeading;

  /// No description provided for @scBowlerHeading.
  ///
  /// In en, this message translates to:
  /// **'BOWLER'**
  String get scBowlerHeading;

  /// No description provided for @scEconHeading.
  ///
  /// In en, this message translates to:
  /// **'ECON'**
  String get scEconHeading;

  /// No description provided for @trnFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get trnFilterAll;

  /// No description provided for @trnFilterLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get trnFilterLive;

  /// No description provided for @trnFilterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get trnFilterUpcoming;

  /// No description provided for @trnFilterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get trnFilterCompleted;

  /// No description provided for @trnEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a local tournament'**
  String get trnEmptyTitle;

  /// No description provided for @trnEmptyFilteredTitle.
  ///
  /// In en, this message translates to:
  /// **'No tournaments in this filter'**
  String get trnEmptyFilteredTitle;

  /// No description provided for @trnEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create your competition, add teams and let CricketHub build the schedule.'**
  String get trnEmptyBody;

  /// No description provided for @trnEmptyFilteredBody.
  ///
  /// In en, this message translates to:
  /// **'Try another filter, or create a new competition.'**
  String get trnEmptyFilteredBody;

  /// No description provided for @trnDateTbc.
  ///
  /// In en, this message translates to:
  /// **'Date to be confirmed'**
  String get trnDateTbc;

  /// No description provided for @trnStatusDone.
  ///
  /// In en, this message translates to:
  /// **'DONE'**
  String get trnStatusDone;

  /// No description provided for @trnStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'OPEN'**
  String get trnStatusOpen;

  /// No description provided for @trnStatusSetup.
  ///
  /// In en, this message translates to:
  /// **'SETUP'**
  String get trnStatusSetup;

  /// No description provided for @trnPickStart.
  ///
  /// In en, this message translates to:
  /// **'Tournament start date'**
  String get trnPickStart;

  /// No description provided for @trnPickEnd.
  ///
  /// In en, this message translates to:
  /// **'Tournament end date'**
  String get trnPickEnd;

  /// No description provided for @trnErrName.
  ///
  /// In en, this message translates to:
  /// **'Enter a tournament name.'**
  String get trnErrName;

  /// No description provided for @trnErrLocation.
  ///
  /// In en, this message translates to:
  /// **'Add a location.'**
  String get trnErrLocation;

  /// No description provided for @trnAddEndDate.
  ///
  /// In en, this message translates to:
  /// **'Add an end date'**
  String get trnAddEndDate;

  /// No description provided for @trnRoundRobinHelp.
  ///
  /// In en, this message translates to:
  /// **'Every team plays every other team once. Points and NRR decide the table.'**
  String get trnRoundRobinHelp;

  /// No description provided for @trnKnockoutHelp.
  ///
  /// In en, this message translates to:
  /// **'Lose once and you are out. If the team count is not 4, 8, 16… the top seeds get a bye.'**
  String get trnKnockoutHelp;

  /// No description provided for @trnCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get trnCreating;

  /// No description provided for @trnPointsRange.
  ///
  /// In en, this message translates to:
  /// **'0–20 only'**
  String get trnPointsRange;

  /// No description provided for @trnFixErrors.
  ///
  /// In en, this message translates to:
  /// **'Please fix the fields marked in red.'**
  String get trnFixErrors;

  /// No description provided for @trnFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Tournament'**
  String get trnFallbackName;

  /// No description provided for @trnTabFixtures.
  ///
  /// In en, this message translates to:
  /// **'Fixtures'**
  String get trnTabFixtures;

  /// No description provided for @trnTabPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get trnTabPoints;

  /// No description provided for @trnTabLeaders.
  ///
  /// In en, this message translates to:
  /// **'Leaders'**
  String get trnTabLeaders;

  /// No description provided for @trnAddTeams.
  ///
  /// In en, this message translates to:
  /// **'Add teams'**
  String get trnAddTeams;

  /// No description provided for @trnEditTeams.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get trnEditTeams;

  /// No description provided for @trnBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building schedule…'**
  String get trnBuilding;

  /// No description provided for @trnGenerateFixtures.
  ///
  /// In en, this message translates to:
  /// **'Generate fixtures'**
  String get trnGenerateFixtures;

  /// No description provided for @trnRoundRobinRules.
  ///
  /// In en, this message translates to:
  /// **'The table is worked out on the server from completed scorecards. Net Run Rate uses total runs and legal balls; an all-out innings counts as the full overs.'**
  String get trnRoundRobinRules;

  /// No description provided for @trnKnockoutRules.
  ///
  /// In en, this message translates to:
  /// **'Winners move on automatically. If a knockout match is tied, the organizer picks who goes through.'**
  String get trnKnockoutRules;

  /// No description provided for @trnGenerateKnockoutBody.
  ///
  /// In en, this message translates to:
  /// **'CricketHub will build a knockout bracket for {count} teams, with byes where needed. It cannot be edited afterwards.'**
  String trnGenerateKnockoutBody(int count);

  /// No description provided for @trnGenerateRoundRobinBody.
  ///
  /// In en, this message translates to:
  /// **'CricketHub will create a round-robin schedule for {count} teams. It cannot be edited afterwards.'**
  String trnGenerateRoundRobinBody(int count);

  /// No description provided for @trnTbd.
  ///
  /// In en, this message translates to:
  /// **'TBD'**
  String get trnTbd;

  /// No description provided for @trnTeamA.
  ///
  /// In en, this message translates to:
  /// **'Team A'**
  String get trnTeamA;

  /// No description provided for @trnTeamB.
  ///
  /// In en, this message translates to:
  /// **'Team B'**
  String get trnTeamB;

  /// No description provided for @trnFixtureLive.
  ///
  /// In en, this message translates to:
  /// **'{score} · {overs} overs · LIVE'**
  String trnFixtureLive(String score, String overs);

  /// No description provided for @trnStartMatch.
  ///
  /// In en, this message translates to:
  /// **'Start match'**
  String get trnStartMatch;

  /// No description provided for @trnLiveScore.
  ///
  /// In en, this message translates to:
  /// **'Live score'**
  String get trnLiveScore;

  /// No description provided for @trnDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get trnDetails;

  /// No description provided for @trnDatesTba.
  ///
  /// In en, this message translates to:
  /// **'Dates TBA'**
  String get trnDatesTba;

  /// No description provided for @umpYearsUmpiring.
  ///
  /// In en, this message translates to:
  /// **'Years umpiring'**
  String get umpYearsUmpiring;

  /// No description provided for @umpMatchesOfficiated.
  ///
  /// In en, this message translates to:
  /// **'Matches officiated'**
  String get umpMatchesOfficiated;

  /// No description provided for @umpBookThis.
  ///
  /// In en, this message translates to:
  /// **'Book this umpire'**
  String get umpBookThis;

  /// No description provided for @umpNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available for booking'**
  String get umpNotAvailable;

  /// No description provided for @umpPerHour.
  ///
  /// In en, this message translates to:
  /// **'per hour'**
  String get umpPerHour;

  /// No description provided for @umpPerDay.
  ///
  /// In en, this message translates to:
  /// **'per day'**
  String get umpPerDay;

  /// No description provided for @umpLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load umpires'**
  String get umpLoadError;

  /// No description provided for @umpEmptyCity.
  ///
  /// In en, this message translates to:
  /// **'No umpires in {city} yet'**
  String umpEmptyCity(String city);

  /// No description provided for @umpEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Verified umpires appear here once they finish onboarding.'**
  String get umpEmptyBody;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @dayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dayTomorrow;

  /// No description provided for @commonSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get commonSaving;

  /// No description provided for @commonSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get commonSaveChanges;

  /// No description provided for @commonWorking.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get commonWorking;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get commonCouldNotLoad;

  /// No description provided for @extraBye.
  ///
  /// In en, this message translates to:
  /// **'Bye'**
  String get extraBye;

  /// No description provided for @extraLegBye.
  ///
  /// In en, this message translates to:
  /// **'Leg bye'**
  String get extraLegBye;

  /// No description provided for @lstStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get lstStatusDraft;

  /// No description provided for @lstStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get lstStatusPending;

  /// No description provided for @lstStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get lstStatusActive;

  /// No description provided for @lstStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get lstStatusPaused;

  /// No description provided for @lstStatusBanned.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get lstStatusBanned;

  /// No description provided for @umpAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get umpAvailable;

  /// No description provided for @umpUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get umpUnavailable;

  /// No description provided for @umpAwaitingCash.
  ///
  /// In en, this message translates to:
  /// **'AWAITING CASH'**
  String get umpAwaitingCash;

  /// No description provided for @umpConfirmedSection.
  ///
  /// In en, this message translates to:
  /// **'CONFIRMED'**
  String get umpConfirmedSection;

  /// No description provided for @umpMatchesLabel.
  ///
  /// In en, this message translates to:
  /// **'matches'**
  String get umpMatchesLabel;

  /// No description provided for @frmNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get frmNameRequired;

  /// No description provided for @frmUnder60.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 60 characters.'**
  String get frmUnder60;

  /// No description provided for @frmUnder80.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 80 characters.'**
  String get frmUnder80;

  /// No description provided for @frmUnder200.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 200 characters.'**
  String get frmUnder200;

  /// No description provided for @frmWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number.'**
  String get frmWholeNumber;

  /// No description provided for @frmYearsRange.
  ///
  /// In en, this message translates to:
  /// **'Between 0 and 60 years.'**
  String get frmYearsRange;

  /// No description provided for @frmHourlyPositive.
  ///
  /// In en, this message translates to:
  /// **'Hourly rate must be more than 0.'**
  String get frmHourlyPositive;

  /// No description provided for @frmTooHigh.
  ///
  /// In en, this message translates to:
  /// **'That looks too high.'**
  String get frmTooHigh;

  /// No description provided for @frmNotNegative.
  ///
  /// In en, this message translates to:
  /// **'Cannot be negative.'**
  String get frmNotNegative;

  /// No description provided for @frmGroundNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Ground name is required.'**
  String get frmGroundNameRequired;

  /// No description provided for @frmMin3.
  ///
  /// In en, this message translates to:
  /// **'At least 3 characters.'**
  String get frmMin3;

  /// No description provided for @frmAddressRequired.
  ///
  /// In en, this message translates to:
  /// **'Address is required.'**
  String get frmAddressRequired;

  /// No description provided for @frmWholeRupees.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of rupees.'**
  String get frmWholeRupees;

  /// No description provided for @frmMoreThanZero.
  ///
  /// In en, this message translates to:
  /// **'Must be more than 0.'**
  String get frmMoreThanZero;

  /// No description provided for @frmCloseAfterOpen.
  ///
  /// In en, this message translates to:
  /// **'Closing time must be after opening.'**
  String get frmCloseAfterOpen;

  /// No description provided for @frmRoomForSlot.
  ///
  /// In en, this message translates to:
  /// **'Leave room for at least one {minutes}-minute slot.'**
  String frmRoomForSlot(int minutes);

  /// No description provided for @frmPhotoTooBig.
  ///
  /// In en, this message translates to:
  /// **'Photo is {mb}MB — the limit is 5MB.'**
  String frmPhotoTooBig(String mb);

  /// No description provided for @frmOnlyImages.
  ///
  /// In en, this message translates to:
  /// **'Only images can be uploaded.'**
  String get frmOnlyImages;

  /// No description provided for @owDateReopened.
  ///
  /// In en, this message translates to:
  /// **'Date re-opened.'**
  String get owDateReopened;

  /// No description provided for @owDateBlocked.
  ///
  /// In en, this message translates to:
  /// **'Date blocked.'**
  String get owDateBlocked;

  /// No description provided for @owBlockedByOwner.
  ///
  /// In en, this message translates to:
  /// **'Blocked by owner'**
  String get owBlockedByOwner;

  /// No description provided for @owBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get owBlocked;

  /// No description provided for @owOpenNoBookings.
  ///
  /// In en, this message translates to:
  /// **'Open · no bookings yet'**
  String get owOpenNoBookings;

  /// No description provided for @owOpenBooked.
  ///
  /// In en, this message translates to:
  /// **'Open · {count} booked'**
  String owOpenBooked(int count);

  /// No description provided for @owErrHours.
  ///
  /// In en, this message translates to:
  /// **'Closing time must be after opening, with room for one slot.'**
  String get owErrHours;

  /// No description provided for @owErrRates.
  ///
  /// In en, this message translates to:
  /// **'Hourly rates must be greater than zero.'**
  String get owErrRates;

  /// No description provided for @owSubmittedNoPhotos.
  ///
  /// In en, this message translates to:
  /// **'Ground submitted, but the photos could not be uploaded. Add them from Edit ground.'**
  String get owSubmittedNoPhotos;

  /// No description provided for @owSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Ground submitted — an admin will verify it shortly.'**
  String get owSubmitted;

  /// No description provided for @owCouldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check your connection and try again.'**
  String get owCouldNotSave;

  /// No description provided for @owSubmitForVerification.
  ///
  /// In en, this message translates to:
  /// **'Submit for verification'**
  String get owSubmitForVerification;

  /// No description provided for @owMaxPhotos.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {count} photos.'**
  String owMaxPhotos(int count);

  /// No description provided for @owGalleryError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the gallery.'**
  String get owGalleryError;

  /// No description provided for @owStepBasics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get owStepBasics;

  /// No description provided for @owCityRequired.
  ///
  /// In en, this message translates to:
  /// **'City is required'**
  String get owCityRequired;

  /// No description provided for @owFullAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter the full address'**
  String get owFullAddress;

  /// No description provided for @owStepPricing.
  ///
  /// In en, this message translates to:
  /// **'Pricing & hours'**
  String get owStepPricing;

  /// No description provided for @owStepPitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch & amenities'**
  String get owStepPitch;

  /// No description provided for @owStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review & submit'**
  String get owStepReview;

  /// No description provided for @owName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get owName;

  /// No description provided for @owWeekday.
  ///
  /// In en, this message translates to:
  /// **'Weekday'**
  String get owWeekday;

  /// No description provided for @owWeekend.
  ///
  /// In en, this message translates to:
  /// **'Weekend'**
  String get owWeekend;

  /// No description provided for @owHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get owHours;

  /// No description provided for @owPitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get owPitch;

  /// No description provided for @owNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get owNone;

  /// No description provided for @owNoPayouts.
  ///
  /// In en, this message translates to:
  /// **'No payouts yet'**
  String get owNoPayouts;

  /// No description provided for @owNoPayoutsBody.
  ///
  /// In en, this message translates to:
  /// **'Your weekly settlement appears here every Monday once you have confirmed bookings.'**
  String get owNoPayoutsBody;

  /// No description provided for @owPaid.
  ///
  /// In en, this message translates to:
  /// **'PAID'**
  String get owPaid;

  /// No description provided for @owPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get owPending;

  /// No description provided for @owBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get owBookings;

  /// No description provided for @owGross.
  ///
  /// In en, this message translates to:
  /// **'Gross'**
  String get owGross;

  /// No description provided for @owFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get owFee;

  /// No description provided for @owNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get owNet;

  /// No description provided for @owSavedNoCover.
  ///
  /// In en, this message translates to:
  /// **'Saved, but the new cover photo could not be uploaded.'**
  String get owSavedNoCover;

  /// No description provided for @owGroundUpdated.
  ///
  /// In en, this message translates to:
  /// **'Ground updated.'**
  String get owGroundUpdated;

  /// No description provided for @owCoverPhoto.
  ///
  /// In en, this message translates to:
  /// **'COVER PHOTO'**
  String get owCoverPhoto;

  /// No description provided for @owChangeCover.
  ///
  /// In en, this message translates to:
  /// **'Change cover'**
  String get owChangeCover;

  /// No description provided for @owNewCoverPicked.
  ///
  /// In en, this message translates to:
  /// **'New cover picked'**
  String get owNewCoverPicked;

  /// No description provided for @owPricing.
  ///
  /// In en, this message translates to:
  /// **'PRICING'**
  String get owPricing;

  /// No description provided for @owOpeningHours.
  ///
  /// In en, this message translates to:
  /// **'OPENING HOURS'**
  String get owOpeningHours;

  /// No description provided for @owQrHelp.
  ///
  /// In en, this message translates to:
  /// **'The booking is confirmed only if the code is valid and belongs to one of your grounds.'**
  String get owQrHelp;

  /// No description provided for @admTabGrounds.
  ///
  /// In en, this message translates to:
  /// **'Grounds'**
  String get admTabGrounds;

  /// No description provided for @admGroundsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New submissions from ground owners will appear here.'**
  String get admGroundsEmptyBody;

  /// No description provided for @admUmpiresEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New umpire profiles will appear here for verification.'**
  String get admUmpiresEmptyBody;

  /// No description provided for @admGroundLive.
  ///
  /// In en, this message translates to:
  /// **'{name} is live.'**
  String admGroundLive(String name);

  /// No description provided for @admGroundSentBack.
  ///
  /// In en, this message translates to:
  /// **'{name} sent back to the owner.'**
  String admGroundSentBack(String name);

  /// No description provided for @admUmpireLive.
  ///
  /// In en, this message translates to:
  /// **'{name} can take bookings now.'**
  String admUmpireLive(String name);

  /// No description provided for @admUmpireSentBack.
  ///
  /// In en, this message translates to:
  /// **'{name} sent back for edits.'**
  String admUmpireSentBack(String name);

  /// No description provided for @admApprovePublish.
  ///
  /// In en, this message translates to:
  /// **'Approve & publish'**
  String get admApprovePublish;

  /// No description provided for @admApproveUmpire.
  ///
  /// In en, this message translates to:
  /// **'Approve umpire'**
  String get admApproveUmpire;

  /// No description provided for @admWeekendRate.
  ///
  /// In en, this message translates to:
  /// **'₹{rate}/hr weekend'**
  String admWeekendRate(int rate);

  /// No description provided for @frmFileEmpty.
  ///
  /// In en, this message translates to:
  /// **'That file is empty.'**
  String get frmFileEmpty;

  /// No description provided for @authErrTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes and try again.'**
  String get authErrTooMany;

  /// No description provided for @authErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get authErrNetwork;

  /// No description provided for @scoringBowlerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Bowler name'**
  String get scoringBowlerNameHint;

  /// No description provided for @noInternetTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetTitle;

  /// No description provided for @noInternetBody.
  ///
  /// In en, this message translates to:
  /// **'CricketHub needs the internet to show matches, bookings and scores. Turn on mobile data or Wi-Fi, then try again.'**
  String get noInternetBody;

  /// No description provided for @noInternetChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get noInternetChecking;

  /// No description provided for @noInternetStillOffline.
  ///
  /// In en, this message translates to:
  /// **'Still offline. Check your connection.'**
  String get noInternetStillOffline;

  /// No description provided for @backOnline.
  ///
  /// In en, this message translates to:
  /// **'Back online'**
  String get backOnline;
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
      <String>['en', 'hi', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
