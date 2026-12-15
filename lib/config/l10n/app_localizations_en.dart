// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'COAST MFI';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionNext => 'Next';

  @override
  String get actionBack => 'Back';

  @override
  String get actionSubmit => 'Submit';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionSyncNow => 'Sync now';

  @override
  String get actionLogout => 'Log out';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Field officer collection';

  @override
  String get loginUserId => 'User ID';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginErrorUserIdRequired => 'Enter your user ID';

  @override
  String get loginErrorPasswordRequired => 'Enter your password';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get dashboardCollection => 'Collection';

  @override
  String get dashboardMemberEntry => 'Member entry';

  @override
  String get dashboardLoanProposal => 'Loan proposal';

  @override
  String get dashboardProfile => 'Profile';

  @override
  String get workingDate => 'Working date';

  @override
  String get workingDateChange => 'Change date';

  @override
  String get workingDateConfirm =>
      'Collections will be recorded against this date.';

  @override
  String get syncStatusSynced => 'Synced';

  @override
  String get syncStatusOffline => 'Offline';

  @override
  String syncStatusPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending',
      one: '1 pending',
    );
    return '$_temp0';
  }

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncPullHeading => 'Downloaded data';

  @override
  String get syncPushHeading => 'Waiting to upload';

  @override
  String get syncNeverSynced => 'Never synced';

  @override
  String syncLastSynced(String date) {
    return 'Last synced $date';
  }

  @override
  String get syncQueueEmpty => 'Nothing waiting to upload.';

  @override
  String syncFailedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries failed',
      one: '1 entry failed',
    );
    return '$_temp0';
  }

  @override
  String get collectionTitle => 'Collection';

  @override
  String get collectionRegisters => 'Registers';

  @override
  String get collectionGroups => 'Groups';

  @override
  String collectionProgress(int done, int total) {
    return '$done of $total collected';
  }

  @override
  String get collectionMemberStatePending => 'Pending';

  @override
  String get collectionMemberStateQueued => 'Queued';

  @override
  String get collectionMemberStateCollected => 'Collected';

  @override
  String get collectionCompulsorySaving => 'Compulsory saving';

  @override
  String get collectionVoluntarySaving => 'Voluntary saving';

  @override
  String get collectionLoan => 'Loan';

  @override
  String get collectionDps => 'DPS';

  @override
  String get collectionFdr => 'FDR';

  @override
  String get collectionDue => 'Due';

  @override
  String get collectionRebate => 'Rebate';

  @override
  String get collectionRefund => 'Refund';

  @override
  String get collectionAmount => 'Amount';

  @override
  String get collectionBalance => 'Balance';

  @override
  String get collectionCashIn => 'Cash in';

  @override
  String get collectionCashOut => 'Cash out';

  @override
  String get collectionLoanTarget => 'Target';

  @override
  String get collectionDpsTarget => 'DPS target';

  @override
  String collectionRefundTooLarge(String cap) {
    return 'Total refund cannot exceed $cap.';
  }

  @override
  String get collectionRefundOverBalance => 'Refund cannot exceed the balance.';

  @override
  String get collectionCollect => 'Coll.';

  @override
  String get collectionRebateAmount => 'Rebate amt';

  @override
  String get collectionTapToCollect => 'Tap to collect';

  @override
  String get collectionTotal => 'Total';

  @override
  String get collectionFillFull => 'Full';

  @override
  String get collectionFillHalf => 'Half';

  @override
  String get collectionSaved => 'Saved and queued for upload.';

  @override
  String get searchMembersHint => 'Search by name, code or phone';

  @override
  String get searchNoResults => 'No members match that search.';

  @override
  String get emptyAwaitingApi => 'Not available yet';

  @override
  String get emptyAwaitingApiDetail =>
      'This feature is waiting on the backend API.';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get errorNoConnection =>
      'No connection. Your work is saved on this device.';

  @override
  String get errorSessionExpired =>
      'Your session expired. Please sign in again.';

  @override
  String get loginTagline => 'Field collection, wherever you are';

  @override
  String get loginOfflineNotice =>
      'You need a connection to sign in. Once signed in, the app works offline.';

  @override
  String get languageLabel => 'Language';

  @override
  String get menu => 'Menu';

  @override
  String get refresh => 'Refresh';

  @override
  String dashboardGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get dashboardWelcome => 'Welcome';

  @override
  String get dashboardCollectedToday => 'Collected today';

  @override
  String dashboardMembersCollected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get dashboardEverythingUploaded => 'Everything uploaded';

  @override
  String dashboardWaitingToUpload(int count) {
    return '$count waiting to upload';
  }

  @override
  String get dashboardNoMemberData =>
      'No member data on this device. Sync before going out to collect.';

  @override
  String get dashboardQuickActions => 'Quick actions';

  @override
  String get dashboardSyncCtaNone =>
      'Nothing is on this device yet. Sync to load your registers and members.';

  @override
  String get dashboardSyncCtaDownloadRegister =>
      'Your register list is ready. Download a register to start collecting.';

  @override
  String dashboardUploadAlertTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items waiting to upload',
      one: '1 item waiting to upload',
    );
    return '$_temp0';
  }

  @override
  String get dashboardUploadNow => 'Upload now';

  @override
  String syncMembersSyncedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members are on this device',
      one: '1 member is on this device',
    );
    return '$_temp0. Collect from the Collection screen.';
  }

  @override
  String get syncUploadNow => 'Upload now';

  @override
  String get syncSwitchBlockedTitle => 'Upload first';

  @override
  String syncSwitchBlockedBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collections or members',
      one: '1 collection or member',
    );
    return '$name has $_temp0 waiting to upload. Upload it before downloading a register.';
  }

  @override
  String syncBlockedUploadFirstBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collections or members are waiting to upload',
      one: '1 collection or member is waiting to upload',
    );
    return '$_temp0. Upload it before syncing.';
  }

  @override
  String get syncApproveMembers => 'Approve members';

  @override
  String get syncApprovingMembers => 'Approving members…';

  @override
  String syncMembersApproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members approved and synced',
      one: '1 member approved and synced',
    );
    return '$_temp0';
  }

  @override
  String get syncDownloadOneRegister => 'Download this register only';

  @override
  String get syncDownloading => 'Downloading…';

  @override
  String get syncCameBackEmpty => 'Came back empty — nothing was changed';

  @override
  String get syncNeedsConnection =>
      'Syncing needs a connection. Everything already downloaded still works offline.';

  @override
  String get syncWorkSavedOffline =>
      'Your work is saved on this device and will upload when a connection returns.';

  @override
  String get syncRefreshAfterUpload =>
      'Uploaded. Balances on the server have changed — refresh a register before collecting from it again.';

  @override
  String get syncNothingWaiting =>
      'Nothing waiting. Everything recorded on this device has reached the server.';

  @override
  String get syncNoUploadEndpoint =>
      'The server does not accept collection uploads yet. Your work is saved on this device and will upload automatically once the endpoint is available.';

  @override
  String syncAwaitingEndpoint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count member entries or proposals are',
      one: '1 member entry or proposal is',
    );
    return '$_temp0 saved on this device. The server has no endpoint to receive them yet.';
  }

  @override
  String syncRegistersUpdated(String name, int members) {
    return '$name updated · $members members';
  }

  @override
  String syncAllUpdated(int registers, int members) {
    return '$registers registers updated · $members members ready to collect';
  }

  @override
  String syncSomeFailed(int done, int total, int failed) {
    return '$done of $total downloaded · $failed failed';
  }

  @override
  String get outboxWaitingGroup => 'Waiting to upload';

  @override
  String get outboxFailedGroup => 'Failed';

  @override
  String get outboxUploadedGroup => 'Uploaded';

  @override
  String get outboxSectionCollections => 'Collections';

  @override
  String get outboxSectionMembers => 'Members';

  @override
  String get outboxUngrouped => 'No group';

  @override
  String get outboxSending => 'Sending…';

  @override
  String outboxEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String outboxAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
    );
    return '$_temp0';
  }

  @override
  String get outboxTypeCollection => 'Collection';

  @override
  String get outboxTypeMemberEntry => 'New member';

  @override
  String get outboxTypeLoanProposal => 'Loan proposal';

  @override
  String get outboxWhatWillBeSent => 'What will be sent';

  @override
  String get outboxDetails => 'Details';

  @override
  String get outboxSentToServerAs => 'Sent to server as';

  @override
  String get outboxRecorded => 'Recorded';

  @override
  String get outboxLastError => 'Last error';

  @override
  String get outboxNoAmount =>
      'This entry has no cash amount — it registers information rather than a payment.';

  @override
  String get outboxWaitingDetail =>
      'Saved on this device. It will be sent on the next sync.';

  @override
  String get outboxSendingDetail => 'Currently being sent to the server.';

  @override
  String get outboxUploadedDetail => 'The server has accepted this entry.';

  @override
  String get outboxFailedDetail =>
      'The server rejected this entry. It stays on the device.';

  @override
  String get staleNeverDownloaded =>
      'This register has never been downloaded. Nothing here is reliable.';

  @override
  String staleOld(String age) {
    return 'Downloaded $age. Balances have probably changed — refresh before collecting.';
  }

  @override
  String staleAgeing(String age) {
    return 'Downloaded $age. A payment made at the branch since then would not show here.';
  }

  @override
  String get ageJustNow => 'just now';

  @override
  String ageMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String ageHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String ageDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get collectionNoLoan => 'No active loan for this member.';

  @override
  String collectionOverpaid(String amount) {
    return 'Overpaid by $amount — nothing to collect.';
  }

  @override
  String get collectionSyncFirst =>
      'Download your registers before going out to collect.';

  @override
  String get collectionNoGroups =>
      'This register has no groups on the device. Sync it, and if it stays empty check the register id with your branch.';

  @override
  String get memberLabel => 'Member';

  @override
  String get formMemberName => 'Member name';

  @override
  String get formFatherName => 'Father\'s name';

  @override
  String get formMotherName => 'Mother\'s name';

  @override
  String get formSpouseName => 'Spouse\'s name';

  @override
  String get formDateOfBirth => 'Date of birth';

  @override
  String get formAdmissionDate => 'Admission date';

  @override
  String get formMaritalStatus => 'Marital status';

  @override
  String get formMarried => 'Married';

  @override
  String get formUnmarried => 'Unmarried';

  @override
  String get formWidowed => 'Widowed';

  @override
  String get formDivorced => 'Divorced';

  @override
  String get formPresentAddress => 'Present address';

  @override
  String get formPermanentAddress => 'Permanent address';

  @override
  String get formSameAddress => 'Permanent address is the same';

  @override
  String get formOccupation => 'Occupation';

  @override
  String get formEducation => 'Education';

  @override
  String get formMonthlyIncome => 'Monthly income';

  @override
  String get formNid => 'NID number';

  @override
  String get formBirthCertificate => 'Birth certificate no';

  @override
  String get formContactNumber => 'Contact number';

  @override
  String get formNotes => 'Notes';

  @override
  String get formOptional => 'Optional';

  @override
  String get formSelectGroupForMember => 'Select the group this member joins';

  @override
  String get formEnterDateOfBirth => 'Enter the date of birth';

  @override
  String get formNidLength => 'An NID is 17 digits';

  @override
  String get formSmartCardLength => 'A SMART card number is 10 digits';

  @override
  String get formBirthCertificateLength =>
      'A birth certificate number is 17 digits';

  @override
  String get formContactRequired => 'Enter a contact number';

  @override
  String get formContactFormat => 'Enter an 11-digit number';

  @override
  String get formContactStart01 => 'Number must start with 01';

  @override
  String get formMobileLength => 'Enter an 11-digit mobile number';

  @override
  String formEnterField(String label) {
    return 'Enter $label';
  }

  @override
  String get formSelect => 'Select';

  @override
  String get memberStepMember => 'Member';

  @override
  String get memberStepContact => 'Contact and ID';

  @override
  String get memberStepAddress => 'Address';

  @override
  String get memberStepImages => 'Photos';

  @override
  String get memberStepOther => 'Other details';

  @override
  String get memberStepNeedsAttention =>
      'There is something to fix on this step';

  @override
  String get memberSyncFirst =>
      'Sync your registers first — a new member has to be attached to a group.';

  @override
  String get memberSavedLocally =>
      'Member saved on this device. It will upload once the server provides an endpoint.';

  @override
  String memberCreatedSuccess(String name) {
    return 'Member \"$name\" created on the server.';
  }

  @override
  String get proposalSavedLocally =>
      'Proposal saved on this device. It will upload once the server provides an endpoint.';

  @override
  String get proposalNoEndpoint =>
      'Proposals are saved on this device. The server has no submission endpoint yet.';

  @override
  String get proposalSyncFirst =>
      'Sync your registers first — the proposal form needs the member, component and purpose lists.';

  @override
  String get proposalLoanComponent => 'Loan component';

  @override
  String get proposalPurpose => 'Purpose';

  @override
  String get proposalAmount => 'Proposed amount';

  @override
  String get proposalSelectComponentFirst =>
      'Select a component to see the allowed range';

  @override
  String proposalAmountRange(String min, String max) {
    return 'Between $min and $max';
  }

  @override
  String proposalAmountOutOfRange(String min, String max) {
    return 'Must be between $min and $max';
  }

  @override
  String get proposalEmployment => 'Employment created';

  @override
  String get proposalSelfFull => 'Self employed (full time)';

  @override
  String get proposalSelfPart => 'Self employed (part time)';

  @override
  String get proposalWageFull => 'Wage employed (full time)';

  @override
  String get proposalWagePart => 'Wage employed (part time)';

  @override
  String get proposalMale => 'Male';

  @override
  String get proposalFemale => 'Female';

  @override
  String get proposalTotalSavings => 'Total savings';

  @override
  String get proposalNoExistingLoan => 'No existing loan';

  @override
  String get syncNoRegisters => 'No registers are assigned to your account';

  @override
  String get syncNoRegistersDetail =>
      'The server accepted your sign-in but has no registers for you to collect against. This is set up at the branch, not on this device — contact your branch office.';

  @override
  String get logoutConfirmTitle => 'Sign out?';

  @override
  String get logoutConfirmPlain =>
      'Downloaded member data will be removed from this device. You can download it again after signing in.';

  @override
  String logoutConfirmPending(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collections have',
      one: '1 collection has',
    );
    return '$_temp0 not reached the server yet. Signing out deletes $amount of recorded collections permanently. Upload first if you can.';
  }

  @override
  String get logoutAnyway => 'Sign out and delete';

  @override
  String get logoutUploadFirst => 'Upload first';

  @override
  String get rowBreakdown => 'Breakdown';

  @override
  String rowAllocated(String allocated, String total) {
    return 'Allocated $allocated of $total';
  }

  @override
  String get rowAllocateRemainder =>
      'Split the full amount across the lines below before this can be saved';

  @override
  String get rowOverpaidShort => 'Overpaid — nothing to collect';

  @override
  String get rowTapToEdit => 'Tap to edit';

  @override
  String sheetSummary(int done, int total) {
    return '$done of $total collected';
  }

  @override
  String get memberCreateTitle => 'Create member';

  @override
  String get memberSaving => 'Saving...';

  @override
  String get memberGroup => 'Group';

  @override
  String get memberAuthorizedPerson => 'Authorized person';

  @override
  String get memberGender => 'Gender';

  @override
  String get memberOther => 'Other';

  @override
  String get memberAge => 'Age';

  @override
  String get memberNationalId => 'National ID';

  @override
  String get memberSmartCard => 'Smart card';

  @override
  String get memberTinCertificate => 'TIN certificate';

  @override
  String get memberMobileNumber => 'Mobile number';

  @override
  String get memberSameAsPresent => 'Permanent address is the same as present';

  @override
  String get memberCountry => 'Country';

  @override
  String get memberDivision => 'Division';

  @override
  String get memberDistrict => 'District';

  @override
  String get memberUpazilla => 'Upazilla';

  @override
  String get memberUnion => 'Union';

  @override
  String get memberVillage => 'Village';

  @override
  String get memberHomeLocation => 'Home location';

  @override
  String get memberImage => 'Image';

  @override
  String get memberSignature => 'Signature';

  @override
  String get memberNidFront => 'NID front';

  @override
  String get memberNidBack => 'NID back';

  @override
  String get memberAcademicQualification => 'Academic qualification';

  @override
  String get memberAdmissionFee => 'Admission fee';

  @override
  String get memberPassbookFee => 'Passbook fee';

  @override
  String get memberPassbookNo => 'Passbook no.';

  @override
  String get memberVerificationNote => 'Verification note';

  @override
  String get memberRemarks => 'Remarks';

  @override
  String get memberCompulsorySavingsTarget => 'Compulsory savings target';

  @override
  String get memberVolunteerSavingsTarget => 'Volunteer savings target';

  @override
  String get memberInitialSavingsAmount => 'Initial savings amount';

  @override
  String get memberIdentifierName => 'Identifier name';

  @override
  String get memberRelationWith => 'Relation with';

  @override
  String get memberReferenceMember => 'Reference member';

  @override
  String get memberIncomeType => 'Income type';

  @override
  String get memberIncomeAmount => 'Income amount';

  @override
  String get memberFamilyMember => 'Family member';

  @override
  String get memberChildren => 'Children';

  @override
  String get memberTotalIncome => 'Total income';

  @override
  String get memberResidentialHouseArea => 'Residential house area';

  @override
  String get memberLocation => 'Location';

  @override
  String get memberArableLandArea => 'Arable land area';

  @override
  String get memberPreviouslyLoanReceiver => 'Previously loan receiver';

  @override
  String get memberRelatedToOtherProgram => 'Related to other program';

  @override
  String get memberMemberOfOtherOrganization => 'Member of other organization';

  @override
  String get memberTapToUpload => 'Add photo';

  @override
  String get memberTakePhoto => 'Take photo';

  @override
  String get memberChooseFile => 'Choose file';

  @override
  String get memberRemovePhoto => 'Remove';

  @override
  String get memberCaptureFailed =>
      'Could not take the photo. Try again, or choose a file instead.';

  @override
  String get memberFileAttached => 'Attached';

  @override
  String get memberSelectGroup => 'Select the group this member joins';

  @override
  String get memberFileReadError => 'Could not read the selected file.';

  @override
  String get memberLocationRequired =>
      'Select division, district, upazila, union and village for the present address.';

  @override
  String get memberLocationLoadFailed =>
      'Could not load the location lists. Check your connection.';

  @override
  String get memberIsRented => 'Rented';

  @override
  String get formAgeBetween22And48 => 'Age must be between 22 and 48 years';

  @override
  String get demoBanner => 'DEMO';

  @override
  String get outboxEdit => 'Edit';

  @override
  String get outboxDelete => 'Delete';

  @override
  String get outboxDeleteConfirmTitle => 'Delete this entry?';

  @override
  String outboxDeleteConfirmCollection(String member, String date) {
    return 'The collection for $member on $date will be removed from this device and the member will show as not collected. This cannot be undone.';
  }

  @override
  String get outboxDeleteConfirmOther =>
      'This entry will be removed from this device. This cannot be undone.';

  @override
  String outboxMayHaveReached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return 'This entry was already tried $_temp0 and may have reached the server. Check with your supervisor before changing it.';
  }

  @override
  String get outboxCannotChangeSending =>
      'This entry is being sent right now and can\'t be changed.';

  @override
  String get outboxCannotChangeUploaded =>
      'The server already has this entry, so it can\'t be changed here.';

  @override
  String get outboxMemberMissing =>
      'This member is no longer in the downloaded register, so the entry can\'t be edited. You can still delete it.';

  @override
  String get outboxCannotRead =>
      'This entry\'s saved data can\'t be read, so it can\'t be edited. You can still delete it.';

  @override
  String get outboxEditSaved => 'Saved. It will be sent on the next sync.';

  @override
  String get outboxDeleted => 'Entry deleted.';

  @override
  String get collectionBeingSent =>
      'This member\'s collection is being sent right now. Try again in a moment.';

  @override
  String get memberEditQueuedTitle => 'Edit queued member';

  @override
  String get memberLookupKept => 'Kept — connect to change';

  @override
  String get memberPhotoMissing =>
      'The saved photo is no longer on this device. Take it again if needed.';

  @override
  String get memberQueuedUpdated =>
      'Saved. It will be sent when there is a connection.';

  @override
  String get loanEditQueuedTitle => 'Edit queued proposal';

  @override
  String loanQueuedItemMissing(String item) {
    return '$item is no longer in the downloaded data. Please choose again.';
  }

  @override
  String get loanQueuedUpdated =>
      'Proposal updated. It stays saved on this device.';

  @override
  String get memberNidScanHint =>
      'Take or choose NID front and back photos to auto-fill member details, or continue to enter manually.';

  @override
  String get memberNidScanning => 'Scanning NID card…';

  @override
  String get memberNidScanSuccess =>
      'NID details extracted. Review and edit in the next steps.';

  @override
  String get memberNidScanEmpty =>
      'Could not read text from the NID photo. Try a clearer photo or enter manually.';

  @override
  String get memberNidScanFailed =>
      'Failed to scan the NID photo. You can still enter details manually.';

  @override
  String get memberNidRescan => 'Re-scan';

  @override
  String get memberNidPdfSkipOcr =>
      'PDF attached. Auto-fill works with NID photos only.';

  @override
  String memberNidAutoFilledFields(String fields) {
    return 'Auto-filled: $fields';
  }
}
