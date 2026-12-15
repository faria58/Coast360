import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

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
    Locale('bn'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'COAST MFI'**
  String get appName;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get actionSubmit;

  /// No description provided for @actionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// No description provided for @actionSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get actionSyncNow;

  /// No description provided for @actionLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get actionLogout;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Field officer collection'**
  String get loginSubtitle;

  /// No description provided for @loginUserId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get loginUserId;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @loginErrorUserIdRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your user ID'**
  String get loginErrorUserIdRequired;

  /// No description provided for @loginErrorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginErrorPasswordRequired;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @dashboardCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get dashboardCollection;

  /// No description provided for @dashboardMemberEntry.
  ///
  /// In en, this message translates to:
  /// **'Member entry'**
  String get dashboardMemberEntry;

  /// No description provided for @dashboardLoanProposal.
  ///
  /// In en, this message translates to:
  /// **'Loan proposal'**
  String get dashboardLoanProposal;

  /// No description provided for @dashboardProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get dashboardProfile;

  /// No description provided for @workingDate.
  ///
  /// In en, this message translates to:
  /// **'Working date'**
  String get workingDate;

  /// No description provided for @workingDateChange.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get workingDateChange;

  /// No description provided for @workingDateConfirm.
  ///
  /// In en, this message translates to:
  /// **'Collections will be recorded against this date.'**
  String get workingDateConfirm;

  /// No description provided for @syncStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncStatusSynced;

  /// No description provided for @syncStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get syncStatusOffline;

  /// No description provided for @syncStatusPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pending} other{{count} pending}}'**
  String syncStatusPending(int count);

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncPullHeading.
  ///
  /// In en, this message translates to:
  /// **'Downloaded data'**
  String get syncPullHeading;

  /// No description provided for @syncPushHeading.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get syncPushHeading;

  /// No description provided for @syncNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'Never synced'**
  String get syncNeverSynced;

  /// No description provided for @syncLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {date}'**
  String syncLastSynced(String date);

  /// No description provided for @syncQueueEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting to upload.'**
  String get syncQueueEmpty;

  /// No description provided for @syncFailedEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry failed} other{{count} entries failed}}'**
  String syncFailedEntries(int count);

  /// No description provided for @collectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collectionTitle;

  /// No description provided for @collectionRegisters.
  ///
  /// In en, this message translates to:
  /// **'Registers'**
  String get collectionRegisters;

  /// No description provided for @collectionGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get collectionGroups;

  /// No description provided for @collectionProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} collected'**
  String collectionProgress(int done, int total);

  /// No description provided for @collectionMemberStatePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get collectionMemberStatePending;

  /// No description provided for @collectionMemberStateQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get collectionMemberStateQueued;

  /// No description provided for @collectionMemberStateCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collectionMemberStateCollected;

  /// No description provided for @collectionCompulsorySaving.
  ///
  /// In en, this message translates to:
  /// **'Compulsory saving'**
  String get collectionCompulsorySaving;

  /// No description provided for @collectionVoluntarySaving.
  ///
  /// In en, this message translates to:
  /// **'Voluntary saving'**
  String get collectionVoluntarySaving;

  /// No description provided for @collectionLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get collectionLoan;

  /// No description provided for @collectionDps.
  ///
  /// In en, this message translates to:
  /// **'DPS'**
  String get collectionDps;

  /// No description provided for @collectionFdr.
  ///
  /// In en, this message translates to:
  /// **'FDR'**
  String get collectionFdr;

  /// No description provided for @collectionDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get collectionDue;

  /// No description provided for @collectionRebate.
  ///
  /// In en, this message translates to:
  /// **'Rebate'**
  String get collectionRebate;

  /// No description provided for @collectionRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get collectionRefund;

  /// No description provided for @collectionAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get collectionAmount;

  /// No description provided for @collectionBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get collectionBalance;

  /// No description provided for @collectionCashIn.
  ///
  /// In en, this message translates to:
  /// **'Cash in'**
  String get collectionCashIn;

  /// No description provided for @collectionCashOut.
  ///
  /// In en, this message translates to:
  /// **'Cash out'**
  String get collectionCashOut;

  /// No description provided for @collectionLoanTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get collectionLoanTarget;

  /// No description provided for @collectionDpsTarget.
  ///
  /// In en, this message translates to:
  /// **'DPS target'**
  String get collectionDpsTarget;

  /// No description provided for @collectionRefundTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Total refund cannot exceed {cap}.'**
  String collectionRefundTooLarge(String cap);

  /// No description provided for @collectionRefundOverBalance.
  ///
  /// In en, this message translates to:
  /// **'Refund cannot exceed the balance.'**
  String get collectionRefundOverBalance;

  /// No description provided for @collectionCollect.
  ///
  /// In en, this message translates to:
  /// **'Coll.'**
  String get collectionCollect;

  /// No description provided for @collectionRebateAmount.
  ///
  /// In en, this message translates to:
  /// **'Rebate amt'**
  String get collectionRebateAmount;

  /// No description provided for @collectionTapToCollect.
  ///
  /// In en, this message translates to:
  /// **'Tap to collect'**
  String get collectionTapToCollect;

  /// No description provided for @collectionTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get collectionTotal;

  /// No description provided for @collectionFillFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get collectionFillFull;

  /// No description provided for @collectionFillHalf.
  ///
  /// In en, this message translates to:
  /// **'Half'**
  String get collectionFillHalf;

  /// No description provided for @collectionSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved and queued for upload.'**
  String get collectionSaved;

  /// No description provided for @searchMembersHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, code or phone'**
  String get searchMembersHint;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No members match that search.'**
  String get searchNoResults;

  /// No description provided for @emptyAwaitingApi.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get emptyAwaitingApi;

  /// No description provided for @emptyAwaitingApiDetail.
  ///
  /// In en, this message translates to:
  /// **'This feature is waiting on the backend API.'**
  String get emptyAwaitingApiDetail;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errorGeneric;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your work is saved on this device.'**
  String get errorNoConnection;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get errorSessionExpired;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Field collection, wherever you are'**
  String get loginTagline;

  /// No description provided for @loginOfflineNotice.
  ///
  /// In en, this message translates to:
  /// **'You need a connection to sign in. Once signed in, the app works offline.'**
  String get loginOfflineNotice;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String dashboardGreeting(String name);

  /// No description provided for @dashboardWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get dashboardWelcome;

  /// No description provided for @dashboardCollectedToday.
  ///
  /// In en, this message translates to:
  /// **'Collected today'**
  String get dashboardCollectedToday;

  /// No description provided for @dashboardMembersCollected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String dashboardMembersCollected(int count);

  /// No description provided for @dashboardEverythingUploaded.
  ///
  /// In en, this message translates to:
  /// **'Everything uploaded'**
  String get dashboardEverythingUploaded;

  /// No description provided for @dashboardWaitingToUpload.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting to upload'**
  String dashboardWaitingToUpload(int count);

  /// No description provided for @dashboardNoMemberData.
  ///
  /// In en, this message translates to:
  /// **'No member data on this device. Sync before going out to collect.'**
  String get dashboardNoMemberData;

  /// No description provided for @dashboardQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get dashboardQuickActions;

  /// No description provided for @dashboardSyncCtaNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing is on this device yet. Sync to load your registers and members.'**
  String get dashboardSyncCtaNone;

  /// No description provided for @dashboardSyncCtaDownloadRegister.
  ///
  /// In en, this message translates to:
  /// **'Your register list is ready. Download a register to start collecting.'**
  String get dashboardSyncCtaDownloadRegister;

  /// No description provided for @dashboardUploadAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item waiting to upload} other{{count} items waiting to upload}}'**
  String dashboardUploadAlertTitle(int count);

  /// No description provided for @dashboardUploadNow.
  ///
  /// In en, this message translates to:
  /// **'Upload now'**
  String get dashboardUploadNow;

  /// No description provided for @syncMembersSyncedNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member is on this device} other{{count} members are on this device}}. Collect from the Collection screen.'**
  String syncMembersSyncedNote(int count);

  /// No description provided for @syncUploadNow.
  ///
  /// In en, this message translates to:
  /// **'Upload now'**
  String get syncUploadNow;

  /// No description provided for @syncSwitchBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload first'**
  String get syncSwitchBlockedTitle;

  /// No description provided for @syncSwitchBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} has {count, plural, =1{1 collection or member} other{{count} collections or members}} waiting to upload. Upload it before downloading a register.'**
  String syncSwitchBlockedBody(String name, int count);

  /// No description provided for @syncBlockedUploadFirstBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 collection or member is waiting to upload} other{{count} collections or members are waiting to upload}}. Upload it before syncing.'**
  String syncBlockedUploadFirstBody(int count);

  /// No description provided for @syncApproveMembers.
  ///
  /// In en, this message translates to:
  /// **'Approve members'**
  String get syncApproveMembers;

  /// No description provided for @syncApprovingMembers.
  ///
  /// In en, this message translates to:
  /// **'Approving members…'**
  String get syncApprovingMembers;

  /// No description provided for @syncMembersApproved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member approved and synced} other{{count} members approved and synced}}'**
  String syncMembersApproved(int count);

  /// No description provided for @syncDownloadOneRegister.
  ///
  /// In en, this message translates to:
  /// **'Download this register only'**
  String get syncDownloadOneRegister;

  /// No description provided for @syncDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get syncDownloading;

  /// No description provided for @syncCameBackEmpty.
  ///
  /// In en, this message translates to:
  /// **'Came back empty — nothing was changed'**
  String get syncCameBackEmpty;

  /// No description provided for @syncNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Syncing needs a connection. Everything already downloaded still works offline.'**
  String get syncNeedsConnection;

  /// No description provided for @syncWorkSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'Your work is saved on this device and will upload when a connection returns.'**
  String get syncWorkSavedOffline;

  /// No description provided for @syncRefreshAfterUpload.
  ///
  /// In en, this message translates to:
  /// **'Uploaded. Balances on the server have changed — refresh a register before collecting from it again.'**
  String get syncRefreshAfterUpload;

  /// No description provided for @syncNothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting. Everything recorded on this device has reached the server.'**
  String get syncNothingWaiting;

  /// No description provided for @syncNoUploadEndpoint.
  ///
  /// In en, this message translates to:
  /// **'The server does not accept collection uploads yet. Your work is saved on this device and will upload automatically once the endpoint is available.'**
  String get syncNoUploadEndpoint;

  /// No description provided for @syncAwaitingEndpoint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member entry or proposal is} other{{count} member entries or proposals are}} saved on this device. The server has no endpoint to receive them yet.'**
  String syncAwaitingEndpoint(int count);

  /// No description provided for @syncRegistersUpdated.
  ///
  /// In en, this message translates to:
  /// **'{name} updated · {members} members'**
  String syncRegistersUpdated(String name, int members);

  /// No description provided for @syncAllUpdated.
  ///
  /// In en, this message translates to:
  /// **'{registers} registers updated · {members} members ready to collect'**
  String syncAllUpdated(int registers, int members);

  /// No description provided for @syncSomeFailed.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} downloaded · {failed} failed'**
  String syncSomeFailed(int done, int total, int failed);

  /// No description provided for @outboxWaitingGroup.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get outboxWaitingGroup;

  /// No description provided for @outboxFailedGroup.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get outboxFailedGroup;

  /// No description provided for @outboxUploadedGroup.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get outboxUploadedGroup;

  /// No description provided for @outboxSectionCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get outboxSectionCollections;

  /// No description provided for @outboxSectionMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get outboxSectionMembers;

  /// No description provided for @outboxUngrouped.
  ///
  /// In en, this message translates to:
  /// **'No group'**
  String get outboxUngrouped;

  /// No description provided for @outboxSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get outboxSending;

  /// No description provided for @outboxEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String outboxEntries(int count);

  /// No description provided for @outboxAttempts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attempt} other{{count} attempts}}'**
  String outboxAttempts(int count);

  /// No description provided for @outboxTypeCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get outboxTypeCollection;

  /// No description provided for @outboxTypeMemberEntry.
  ///
  /// In en, this message translates to:
  /// **'New member'**
  String get outboxTypeMemberEntry;

  /// No description provided for @outboxTypeLoanProposal.
  ///
  /// In en, this message translates to:
  /// **'Loan proposal'**
  String get outboxTypeLoanProposal;

  /// No description provided for @outboxWhatWillBeSent.
  ///
  /// In en, this message translates to:
  /// **'What will be sent'**
  String get outboxWhatWillBeSent;

  /// No description provided for @outboxDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get outboxDetails;

  /// No description provided for @outboxSentToServerAs.
  ///
  /// In en, this message translates to:
  /// **'Sent to server as'**
  String get outboxSentToServerAs;

  /// No description provided for @outboxRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get outboxRecorded;

  /// No description provided for @outboxLastError.
  ///
  /// In en, this message translates to:
  /// **'Last error'**
  String get outboxLastError;

  /// No description provided for @outboxNoAmount.
  ///
  /// In en, this message translates to:
  /// **'This entry has no cash amount — it registers information rather than a payment.'**
  String get outboxNoAmount;

  /// No description provided for @outboxWaitingDetail.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. It will be sent on the next sync.'**
  String get outboxWaitingDetail;

  /// No description provided for @outboxSendingDetail.
  ///
  /// In en, this message translates to:
  /// **'Currently being sent to the server.'**
  String get outboxSendingDetail;

  /// No description provided for @outboxUploadedDetail.
  ///
  /// In en, this message translates to:
  /// **'The server has accepted this entry.'**
  String get outboxUploadedDetail;

  /// No description provided for @outboxFailedDetail.
  ///
  /// In en, this message translates to:
  /// **'The server rejected this entry. It stays on the device.'**
  String get outboxFailedDetail;

  /// No description provided for @staleNeverDownloaded.
  ///
  /// In en, this message translates to:
  /// **'This register has never been downloaded. Nothing here is reliable.'**
  String get staleNeverDownloaded;

  /// No description provided for @staleOld.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {age}. Balances have probably changed — refresh before collecting.'**
  String staleOld(String age);

  /// No description provided for @staleAgeing.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {age}. A payment made at the branch since then would not show here.'**
  String staleAgeing(String age);

  /// No description provided for @ageJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get ageJustNow;

  /// No description provided for @ageMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String ageMinutes(int count);

  /// No description provided for @ageHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String ageHours(int count);

  /// No description provided for @ageDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String ageDays(int count);

  /// No description provided for @collectionNoLoan.
  ///
  /// In en, this message translates to:
  /// **'No active loan for this member.'**
  String get collectionNoLoan;

  /// No description provided for @collectionOverpaid.
  ///
  /// In en, this message translates to:
  /// **'Overpaid by {amount} — nothing to collect.'**
  String collectionOverpaid(String amount);

  /// No description provided for @collectionSyncFirst.
  ///
  /// In en, this message translates to:
  /// **'Download your registers before going out to collect.'**
  String get collectionSyncFirst;

  /// No description provided for @collectionNoGroups.
  ///
  /// In en, this message translates to:
  /// **'This register has no groups on the device. Sync it, and if it stays empty check the register id with your branch.'**
  String get collectionNoGroups;

  /// No description provided for @memberLabel.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get memberLabel;

  /// No description provided for @formMemberName.
  ///
  /// In en, this message translates to:
  /// **'Member name'**
  String get formMemberName;

  /// No description provided for @formFatherName.
  ///
  /// In en, this message translates to:
  /// **'Father\'s name'**
  String get formFatherName;

  /// No description provided for @formMotherName.
  ///
  /// In en, this message translates to:
  /// **'Mother\'s name'**
  String get formMotherName;

  /// No description provided for @formSpouseName.
  ///
  /// In en, this message translates to:
  /// **'Spouse\'s name'**
  String get formSpouseName;

  /// No description provided for @formDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get formDateOfBirth;

  /// No description provided for @formAdmissionDate.
  ///
  /// In en, this message translates to:
  /// **'Admission date'**
  String get formAdmissionDate;

  /// No description provided for @formMaritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Marital status'**
  String get formMaritalStatus;

  /// No description provided for @formMarried.
  ///
  /// In en, this message translates to:
  /// **'Married'**
  String get formMarried;

  /// No description provided for @formUnmarried.
  ///
  /// In en, this message translates to:
  /// **'Unmarried'**
  String get formUnmarried;

  /// No description provided for @formWidowed.
  ///
  /// In en, this message translates to:
  /// **'Widowed'**
  String get formWidowed;

  /// No description provided for @formDivorced.
  ///
  /// In en, this message translates to:
  /// **'Divorced'**
  String get formDivorced;

  /// No description provided for @formPresentAddress.
  ///
  /// In en, this message translates to:
  /// **'Present address'**
  String get formPresentAddress;

  /// No description provided for @formPermanentAddress.
  ///
  /// In en, this message translates to:
  /// **'Permanent address'**
  String get formPermanentAddress;

  /// No description provided for @formSameAddress.
  ///
  /// In en, this message translates to:
  /// **'Permanent address is the same'**
  String get formSameAddress;

  /// No description provided for @formOccupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get formOccupation;

  /// No description provided for @formEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get formEducation;

  /// No description provided for @formMonthlyIncome.
  ///
  /// In en, this message translates to:
  /// **'Monthly income'**
  String get formMonthlyIncome;

  /// No description provided for @formNid.
  ///
  /// In en, this message translates to:
  /// **'NID number'**
  String get formNid;

  /// No description provided for @formBirthCertificate.
  ///
  /// In en, this message translates to:
  /// **'Birth certificate no'**
  String get formBirthCertificate;

  /// No description provided for @formContactNumber.
  ///
  /// In en, this message translates to:
  /// **'Contact number'**
  String get formContactNumber;

  /// No description provided for @formNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get formNotes;

  /// No description provided for @formOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get formOptional;

  /// No description provided for @formSelectGroupForMember.
  ///
  /// In en, this message translates to:
  /// **'Select the group this member joins'**
  String get formSelectGroupForMember;

  /// No description provided for @formEnterDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Enter the date of birth'**
  String get formEnterDateOfBirth;

  /// No description provided for @formNidLength.
  ///
  /// In en, this message translates to:
  /// **'An NID is 17 digits'**
  String get formNidLength;

  /// No description provided for @formSmartCardLength.
  ///
  /// In en, this message translates to:
  /// **'A SMART card number is 10 digits'**
  String get formSmartCardLength;

  /// No description provided for @formBirthCertificateLength.
  ///
  /// In en, this message translates to:
  /// **'A birth certificate number is 17 digits'**
  String get formBirthCertificateLength;

  /// No description provided for @formContactRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a contact number'**
  String get formContactRequired;

  /// No description provided for @formContactFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter an 11-digit number'**
  String get formContactFormat;

  /// No description provided for @formContactStart01.
  ///
  /// In en, this message translates to:
  /// **'Number must start with 01'**
  String get formContactStart01;

  /// No description provided for @formMobileLength.
  ///
  /// In en, this message translates to:
  /// **'Enter an 11-digit mobile number'**
  String get formMobileLength;

  /// No description provided for @formEnterField.
  ///
  /// In en, this message translates to:
  /// **'Enter {label}'**
  String formEnterField(String label);

  /// No description provided for @formSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get formSelect;

  /// No description provided for @memberStepMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get memberStepMember;

  /// No description provided for @memberStepContact.
  ///
  /// In en, this message translates to:
  /// **'Contact and ID'**
  String get memberStepContact;

  /// No description provided for @memberStepAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get memberStepAddress;

  /// No description provided for @memberStepImages.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get memberStepImages;

  /// No description provided for @memberStepOther.
  ///
  /// In en, this message translates to:
  /// **'Other details'**
  String get memberStepOther;

  /// No description provided for @memberStepNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'There is something to fix on this step'**
  String get memberStepNeedsAttention;

  /// No description provided for @memberSyncFirst.
  ///
  /// In en, this message translates to:
  /// **'Sync your registers first — a new member has to be attached to a group.'**
  String get memberSyncFirst;

  /// No description provided for @memberSavedLocally.
  ///
  /// In en, this message translates to:
  /// **'Member saved on this device. It will upload once the server provides an endpoint.'**
  String get memberSavedLocally;

  /// Shown after the server confirms a new member was created.
  ///
  /// In en, this message translates to:
  /// **'Member \"{name}\" created on the server.'**
  String memberCreatedSuccess(String name);

  /// No description provided for @proposalSavedLocally.
  ///
  /// In en, this message translates to:
  /// **'Proposal saved on this device. It will upload once the server provides an endpoint.'**
  String get proposalSavedLocally;

  /// No description provided for @proposalNoEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Proposals are saved on this device. The server has no submission endpoint yet.'**
  String get proposalNoEndpoint;

  /// No description provided for @proposalSyncFirst.
  ///
  /// In en, this message translates to:
  /// **'Sync your registers first — the proposal form needs the member, component and purpose lists.'**
  String get proposalSyncFirst;

  /// No description provided for @proposalLoanComponent.
  ///
  /// In en, this message translates to:
  /// **'Loan component'**
  String get proposalLoanComponent;

  /// No description provided for @proposalPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get proposalPurpose;

  /// No description provided for @proposalAmount.
  ///
  /// In en, this message translates to:
  /// **'Proposed amount'**
  String get proposalAmount;

  /// No description provided for @proposalSelectComponentFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a component to see the allowed range'**
  String get proposalSelectComponentFirst;

  /// No description provided for @proposalAmountRange.
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max}'**
  String proposalAmountRange(String min, String max);

  /// No description provided for @proposalAmountOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Must be between {min} and {max}'**
  String proposalAmountOutOfRange(String min, String max);

  /// No description provided for @proposalEmployment.
  ///
  /// In en, this message translates to:
  /// **'Employment created'**
  String get proposalEmployment;

  /// No description provided for @proposalSelfFull.
  ///
  /// In en, this message translates to:
  /// **'Self employed (full time)'**
  String get proposalSelfFull;

  /// No description provided for @proposalSelfPart.
  ///
  /// In en, this message translates to:
  /// **'Self employed (part time)'**
  String get proposalSelfPart;

  /// No description provided for @proposalWageFull.
  ///
  /// In en, this message translates to:
  /// **'Wage employed (full time)'**
  String get proposalWageFull;

  /// No description provided for @proposalWagePart.
  ///
  /// In en, this message translates to:
  /// **'Wage employed (part time)'**
  String get proposalWagePart;

  /// No description provided for @proposalMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get proposalMale;

  /// No description provided for @proposalFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get proposalFemale;

  /// No description provided for @proposalTotalSavings.
  ///
  /// In en, this message translates to:
  /// **'Total savings'**
  String get proposalTotalSavings;

  /// No description provided for @proposalNoExistingLoan.
  ///
  /// In en, this message translates to:
  /// **'No existing loan'**
  String get proposalNoExistingLoan;

  /// No description provided for @syncNoRegisters.
  ///
  /// In en, this message translates to:
  /// **'No registers are assigned to your account'**
  String get syncNoRegisters;

  /// No description provided for @syncNoRegistersDetail.
  ///
  /// In en, this message translates to:
  /// **'The server accepted your sign-in but has no registers for you to collect against. This is set up at the branch, not on this device — contact your branch office.'**
  String get syncNoRegistersDetail;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmPlain.
  ///
  /// In en, this message translates to:
  /// **'Downloaded member data will be removed from this device. You can download it again after signing in.'**
  String get logoutConfirmPlain;

  /// No description provided for @logoutConfirmPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 collection has} other{{count} collections have}} not reached the server yet. Signing out deletes {amount} of recorded collections permanently. Upload first if you can.'**
  String logoutConfirmPending(int count, String amount);

  /// No description provided for @logoutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sign out and delete'**
  String get logoutAnyway;

  /// No description provided for @logoutUploadFirst.
  ///
  /// In en, this message translates to:
  /// **'Upload first'**
  String get logoutUploadFirst;

  /// No description provided for @rowBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get rowBreakdown;

  /// No description provided for @rowAllocated.
  ///
  /// In en, this message translates to:
  /// **'Allocated {allocated} of {total}'**
  String rowAllocated(String allocated, String total);

  /// No description provided for @rowAllocateRemainder.
  ///
  /// In en, this message translates to:
  /// **'Split the full amount across the lines below before this can be saved'**
  String get rowAllocateRemainder;

  /// No description provided for @rowOverpaidShort.
  ///
  /// In en, this message translates to:
  /// **'Overpaid — nothing to collect'**
  String get rowOverpaidShort;

  /// No description provided for @rowTapToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap to edit'**
  String get rowTapToEdit;

  /// No description provided for @sheetSummary.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} collected'**
  String sheetSummary(int done, int total);

  /// No description provided for @memberCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create member'**
  String get memberCreateTitle;

  /// No description provided for @memberSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get memberSaving;

  /// No description provided for @memberGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get memberGroup;

  /// No description provided for @memberAuthorizedPerson.
  ///
  /// In en, this message translates to:
  /// **'Authorized person'**
  String get memberAuthorizedPerson;

  /// No description provided for @memberGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get memberGender;

  /// No description provided for @memberOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get memberOther;

  /// No description provided for @memberAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get memberAge;

  /// No description provided for @memberNationalId.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get memberNationalId;

  /// No description provided for @memberSmartCard.
  ///
  /// In en, this message translates to:
  /// **'Smart card'**
  String get memberSmartCard;

  /// No description provided for @memberTinCertificate.
  ///
  /// In en, this message translates to:
  /// **'TIN certificate'**
  String get memberTinCertificate;

  /// No description provided for @memberMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get memberMobileNumber;

  /// No description provided for @memberSameAsPresent.
  ///
  /// In en, this message translates to:
  /// **'Permanent address is the same as present'**
  String get memberSameAsPresent;

  /// No description provided for @memberCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get memberCountry;

  /// No description provided for @memberDivision.
  ///
  /// In en, this message translates to:
  /// **'Division'**
  String get memberDivision;

  /// No description provided for @memberDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get memberDistrict;

  /// No description provided for @memberUpazilla.
  ///
  /// In en, this message translates to:
  /// **'Upazilla'**
  String get memberUpazilla;

  /// No description provided for @memberUnion.
  ///
  /// In en, this message translates to:
  /// **'Union'**
  String get memberUnion;

  /// No description provided for @memberVillage.
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get memberVillage;

  /// No description provided for @memberHomeLocation.
  ///
  /// In en, this message translates to:
  /// **'Home location'**
  String get memberHomeLocation;

  /// No description provided for @memberImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get memberImage;

  /// No description provided for @memberSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get memberSignature;

  /// No description provided for @memberNidFront.
  ///
  /// In en, this message translates to:
  /// **'NID front'**
  String get memberNidFront;

  /// No description provided for @memberNidBack.
  ///
  /// In en, this message translates to:
  /// **'NID back'**
  String get memberNidBack;

  /// No description provided for @memberAcademicQualification.
  ///
  /// In en, this message translates to:
  /// **'Academic qualification'**
  String get memberAcademicQualification;

  /// No description provided for @memberAdmissionFee.
  ///
  /// In en, this message translates to:
  /// **'Admission fee'**
  String get memberAdmissionFee;

  /// No description provided for @memberPassbookFee.
  ///
  /// In en, this message translates to:
  /// **'Passbook fee'**
  String get memberPassbookFee;

  /// No description provided for @memberPassbookNo.
  ///
  /// In en, this message translates to:
  /// **'Passbook no.'**
  String get memberPassbookNo;

  /// No description provided for @memberVerificationNote.
  ///
  /// In en, this message translates to:
  /// **'Verification note'**
  String get memberVerificationNote;

  /// No description provided for @memberRemarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get memberRemarks;

  /// No description provided for @memberCompulsorySavingsTarget.
  ///
  /// In en, this message translates to:
  /// **'Compulsory savings target'**
  String get memberCompulsorySavingsTarget;

  /// No description provided for @memberVolunteerSavingsTarget.
  ///
  /// In en, this message translates to:
  /// **'Volunteer savings target'**
  String get memberVolunteerSavingsTarget;

  /// No description provided for @memberInitialSavingsAmount.
  ///
  /// In en, this message translates to:
  /// **'Initial savings amount'**
  String get memberInitialSavingsAmount;

  /// No description provided for @memberIdentifierName.
  ///
  /// In en, this message translates to:
  /// **'Identifier name'**
  String get memberIdentifierName;

  /// No description provided for @memberRelationWith.
  ///
  /// In en, this message translates to:
  /// **'Relation with'**
  String get memberRelationWith;

  /// No description provided for @memberReferenceMember.
  ///
  /// In en, this message translates to:
  /// **'Reference member'**
  String get memberReferenceMember;

  /// No description provided for @memberIncomeType.
  ///
  /// In en, this message translates to:
  /// **'Income type'**
  String get memberIncomeType;

  /// No description provided for @memberIncomeAmount.
  ///
  /// In en, this message translates to:
  /// **'Income amount'**
  String get memberIncomeAmount;

  /// No description provided for @memberFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Family member'**
  String get memberFamilyMember;

  /// No description provided for @memberChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get memberChildren;

  /// No description provided for @memberTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total income'**
  String get memberTotalIncome;

  /// No description provided for @memberResidentialHouseArea.
  ///
  /// In en, this message translates to:
  /// **'Residential house area'**
  String get memberResidentialHouseArea;

  /// No description provided for @memberLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get memberLocation;

  /// No description provided for @memberArableLandArea.
  ///
  /// In en, this message translates to:
  /// **'Arable land area'**
  String get memberArableLandArea;

  /// No description provided for @memberPreviouslyLoanReceiver.
  ///
  /// In en, this message translates to:
  /// **'Previously loan receiver'**
  String get memberPreviouslyLoanReceiver;

  /// No description provided for @memberRelatedToOtherProgram.
  ///
  /// In en, this message translates to:
  /// **'Related to other program'**
  String get memberRelatedToOtherProgram;

  /// No description provided for @memberMemberOfOtherOrganization.
  ///
  /// In en, this message translates to:
  /// **'Member of other organization'**
  String get memberMemberOfOtherOrganization;

  /// No description provided for @memberTapToUpload.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get memberTapToUpload;

  /// No description provided for @memberTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get memberTakePhoto;

  /// No description provided for @memberChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get memberChooseFile;

  /// No description provided for @memberRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get memberRemovePhoto;

  /// No description provided for @memberCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not take the photo. Try again, or choose a file instead.'**
  String get memberCaptureFailed;

  /// No description provided for @memberFileAttached.
  ///
  /// In en, this message translates to:
  /// **'Attached'**
  String get memberFileAttached;

  /// No description provided for @memberSelectGroup.
  ///
  /// In en, this message translates to:
  /// **'Select the group this member joins'**
  String get memberSelectGroup;

  /// No description provided for @memberFileReadError.
  ///
  /// In en, this message translates to:
  /// **'Could not read the selected file.'**
  String get memberFileReadError;

  /// No description provided for @memberLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Select division, district, upazila, union and village for the present address.'**
  String get memberLocationRequired;

  /// No description provided for @memberLocationLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the location lists. Check your connection.'**
  String get memberLocationLoadFailed;

  /// No description provided for @memberIsRented.
  ///
  /// In en, this message translates to:
  /// **'Rented'**
  String get memberIsRented;

  /// No description provided for @formAgeBetween22And48.
  ///
  /// In en, this message translates to:
  /// **'Age must be between 22 and 48 years'**
  String get formAgeBetween22And48;

  /// No description provided for @demoBanner.
  ///
  /// In en, this message translates to:
  /// **'DEMO'**
  String get demoBanner;

  /// No description provided for @outboxEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get outboxEdit;

  /// No description provided for @outboxDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get outboxDelete;

  /// No description provided for @outboxDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get outboxDeleteConfirmTitle;

  /// No description provided for @outboxDeleteConfirmCollection.
  ///
  /// In en, this message translates to:
  /// **'The collection for {member} on {date} will be removed from this device and the member will show as not collected. This cannot be undone.'**
  String outboxDeleteConfirmCollection(String member, String date);

  /// No description provided for @outboxDeleteConfirmOther.
  ///
  /// In en, this message translates to:
  /// **'This entry will be removed from this device. This cannot be undone.'**
  String get outboxDeleteConfirmOther;

  /// No description provided for @outboxMayHaveReached.
  ///
  /// In en, this message translates to:
  /// **'This entry was already tried {count, plural, =1{once} other{{count} times}} and may have reached the server. Check with your supervisor before changing it.'**
  String outboxMayHaveReached(int count);

  /// No description provided for @outboxCannotChangeSending.
  ///
  /// In en, this message translates to:
  /// **'This entry is being sent right now and can\'t be changed.'**
  String get outboxCannotChangeSending;

  /// No description provided for @outboxCannotChangeUploaded.
  ///
  /// In en, this message translates to:
  /// **'The server already has this entry, so it can\'t be changed here.'**
  String get outboxCannotChangeUploaded;

  /// No description provided for @outboxMemberMissing.
  ///
  /// In en, this message translates to:
  /// **'This member is no longer in the downloaded register, so the entry can\'t be edited. You can still delete it.'**
  String get outboxMemberMissing;

  /// No description provided for @outboxCannotRead.
  ///
  /// In en, this message translates to:
  /// **'This entry\'s saved data can\'t be read, so it can\'t be edited. You can still delete it.'**
  String get outboxCannotRead;

  /// No description provided for @outboxEditSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. It will be sent on the next sync.'**
  String get outboxEditSaved;

  /// No description provided for @outboxDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted.'**
  String get outboxDeleted;

  /// No description provided for @collectionBeingSent.
  ///
  /// In en, this message translates to:
  /// **'This member\'s collection is being sent right now. Try again in a moment.'**
  String get collectionBeingSent;

  /// No description provided for @memberEditQueuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit queued member'**
  String get memberEditQueuedTitle;

  /// No description provided for @memberLookupKept.
  ///
  /// In en, this message translates to:
  /// **'Kept — connect to change'**
  String get memberLookupKept;

  /// No description provided for @memberPhotoMissing.
  ///
  /// In en, this message translates to:
  /// **'The saved photo is no longer on this device. Take it again if needed.'**
  String get memberPhotoMissing;

  /// No description provided for @memberQueuedUpdated.
  ///
  /// In en, this message translates to:
  /// **'Saved. It will be sent when there is a connection.'**
  String get memberQueuedUpdated;

  /// No description provided for @loanEditQueuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit queued proposal'**
  String get loanEditQueuedTitle;

  /// No description provided for @loanQueuedItemMissing.
  ///
  /// In en, this message translates to:
  /// **'{item} is no longer in the downloaded data. Please choose again.'**
  String loanQueuedItemMissing(String item);

  /// No description provided for @loanQueuedUpdated.
  ///
  /// In en, this message translates to:
  /// **'Proposal updated. It stays saved on this device.'**
  String get loanQueuedUpdated;

  /// No description provided for @memberNidScanHint.
  ///
  /// In en, this message translates to:
  /// **'Take or choose NID front and back photos to auto-fill member details, or continue to enter manually.'**
  String get memberNidScanHint;

  /// No description provided for @memberNidScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning NID card…'**
  String get memberNidScanning;

  /// No description provided for @memberNidScanSuccess.
  ///
  /// In en, this message translates to:
  /// **'NID details extracted. Review and edit in the next steps.'**
  String get memberNidScanSuccess;

  /// No description provided for @memberNidScanEmpty.
  ///
  /// In en, this message translates to:
  /// **'Could not read text from the NID photo. Try a clearer photo or enter manually.'**
  String get memberNidScanEmpty;

  /// No description provided for @memberNidScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to scan the NID photo. You can still enter details manually.'**
  String get memberNidScanFailed;

  /// No description provided for @memberNidRescan.
  ///
  /// In en, this message translates to:
  /// **'Re-scan'**
  String get memberNidRescan;

  /// No description provided for @memberNidPdfSkipOcr.
  ///
  /// In en, this message translates to:
  /// **'PDF attached. Auto-fill works with NID photos only.'**
  String get memberNidPdfSkipOcr;

  /// No description provided for @memberNidAutoFilledFields.
  ///
  /// In en, this message translates to:
  /// **'Auto-filled: {fields}'**
  String memberNidAutoFilledFields(String fields);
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
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
