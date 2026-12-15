// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'কোস্ট এমএফআই';

  @override
  String get actionSave => 'সংরক্ষণ';

  @override
  String get actionCancel => 'বাতিল';

  @override
  String get actionRetry => 'আবার চেষ্টা';

  @override
  String get actionNext => 'পরবর্তী';

  @override
  String get actionBack => 'পূর্ববর্তী';

  @override
  String get actionSubmit => 'জমা দিন';

  @override
  String get actionSearch => 'খুঁজুন';

  @override
  String get actionSyncNow => 'এখনই সিঙ্ক করুন';

  @override
  String get actionLogout => 'লগ আউট';

  @override
  String get loginTitle => 'সাইন ইন';

  @override
  String get loginSubtitle => 'মাঠ কর্মকর্তা আদায়';

  @override
  String get loginUserId => 'ইউজার আইডি';

  @override
  String get loginPassword => 'পাসওয়ার্ড';

  @override
  String get loginSubmit => 'সাইন ইন';

  @override
  String get loginErrorUserIdRequired => 'আপনার ইউজার আইডি দিন';

  @override
  String get loginErrorPasswordRequired => 'আপনার পাসওয়ার্ড দিন';

  @override
  String get dashboardTitle => 'ড্যাশবোর্ড';

  @override
  String get dashboardCollection => 'আদায়';

  @override
  String get dashboardMemberEntry => 'সদস্য এন্ট্রি';

  @override
  String get dashboardLoanProposal => 'ঋণ প্রস্তাব';

  @override
  String get dashboardProfile => 'প্রোফাইল';

  @override
  String get workingDate => 'কার্যদিবস';

  @override
  String get workingDateChange => 'তারিখ পরিবর্তন';

  @override
  String get workingDateConfirm => 'এই তারিখে আদায় রেকর্ড করা হবে।';

  @override
  String get syncStatusSynced => 'সিঙ্ক হয়েছে';

  @override
  String get syncStatusOffline => 'অফলাইন';

  @override
  String syncStatusPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি অপেক্ষমাণ',
      one: '১টি অপেক্ষমাণ',
    );
    return '$_temp0';
  }

  @override
  String get syncTitle => 'সিঙ্ক';

  @override
  String get syncPullHeading => 'ডাউনলোড করা তথ্য';

  @override
  String get syncPushHeading => 'আপলোডের অপেক্ষায়';

  @override
  String get syncNeverSynced => 'কখনো সিঙ্ক হয়নি';

  @override
  String syncLastSynced(String date) {
    return 'সর্বশেষ সিঙ্ক $date';
  }

  @override
  String get syncQueueEmpty => 'আপলোডের অপেক্ষায় কিছু নেই।';

  @override
  String syncFailedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি এন্ট্রি ব্যর্থ',
      one: '১টি এন্ট্রি ব্যর্থ',
    );
    return '$_temp0';
  }

  @override
  String get collectionTitle => 'আদায়';

  @override
  String get collectionRegisters => 'রেজিস্টার';

  @override
  String get collectionGroups => 'সমিতি';

  @override
  String collectionProgress(int done, int total) {
    return '$total এর মধ্যে $done আদায় হয়েছে';
  }

  @override
  String get collectionMemberStatePending => 'বাকি';

  @override
  String get collectionMemberStateQueued => 'অপেক্ষমাণ';

  @override
  String get collectionMemberStateCollected => 'আদায় হয়েছে';

  @override
  String get collectionCompulsorySaving => 'বাধ্যতামূলক সঞ্চয়';

  @override
  String get collectionVoluntarySaving => 'স্বেচ্ছা সঞ্চয়';

  @override
  String get collectionLoan => 'ঋণ';

  @override
  String get collectionDps => 'ডিপিএস';

  @override
  String get collectionFdr => 'এফডিআর';

  @override
  String get collectionDue => 'বকেয়া';

  @override
  String get collectionRebate => 'রেয়াত';

  @override
  String get collectionRefund => 'ফেরত';

  @override
  String get collectionAmount => 'পরিমাণ';

  @override
  String get collectionBalance => 'ব্যালেন্স';

  @override
  String get collectionCashIn => 'ক্যাশ ইন';

  @override
  String get collectionCashOut => 'ক্যাশ আউট';

  @override
  String get collectionLoanTarget => 'লক্ষ্য';

  @override
  String get collectionDpsTarget => 'ডিপিএস লক্ষ্য';

  @override
  String collectionRefundTooLarge(String cap) {
    return 'মোট ফেরত $cap এর বেশি হতে পারবে না।';
  }

  @override
  String get collectionRefundOverBalance =>
      'ফেরত জমার চেয়ে বেশি হতে পারবে না।';

  @override
  String get collectionCollect => 'আদায়';

  @override
  String get collectionRebateAmount => 'রেয়াতের পরিমাণ';

  @override
  String get collectionTapToCollect => 'আদায় করতে চাপুন';

  @override
  String get collectionTotal => 'মোট';

  @override
  String get collectionFillFull => 'সম্পূর্ণ';

  @override
  String get collectionFillHalf => 'অর্ধেক';

  @override
  String get collectionSaved => 'সংরক্ষিত ও আপলোডের জন্য অপেক্ষমাণ।';

  @override
  String get searchMembersHint => 'নাম, কোড বা ফোন দিয়ে খুঁজুন';

  @override
  String get searchNoResults => 'এই অনুসন্ধানে কোনো সদস্য নেই।';

  @override
  String get emptyAwaitingApi => 'এখনো নেই';

  @override
  String get emptyAwaitingApiDetail =>
      'এই ফিচারটি ব্যাকএন্ড এপিআই-এর অপেক্ষায়।';

  @override
  String get errorGeneric => 'কিছু একটা সমস্যা হয়েছে।';

  @override
  String get errorNoConnection =>
      'সংযোগ নেই। আপনার কাজ এই ডিভাইসে সংরক্ষিত আছে।';

  @override
  String get errorSessionExpired => 'আপনার সেশন শেষ হয়েছে। আবার সাইন ইন করুন।';

  @override
  String get loginTagline => 'যেখানেই থাকুন, মাঠ পর্যায়ের আদায়';

  @override
  String get loginOfflineNotice =>
      'সাইন ইন করতে সংযোগ প্রয়োজন। একবার সাইন ইন করলে অ্যাপটি অফলাইনে কাজ করে।';

  @override
  String get languageLabel => 'ভাষা';

  @override
  String get menu => 'মেনু';

  @override
  String get refresh => 'রিফ্রেশ';

  @override
  String dashboardGreeting(String name) {
    return 'হ্যালো, $name';
  }

  @override
  String get dashboardWelcome => 'স্বাগতম';

  @override
  String get dashboardCollectedToday => 'আজ আদায় হয়েছে';

  @override
  String dashboardMembersCollected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count জন সদস্য',
      one: '১ জন সদস্য',
    );
    return '$_temp0';
  }

  @override
  String get dashboardEverythingUploaded => 'সব আপলোড হয়েছে';

  @override
  String dashboardWaitingToUpload(int count) {
    return '$count টি আপলোডের অপেক্ষায়';
  }

  @override
  String get dashboardNoMemberData =>
      'এই ডিভাইসে কোনো সদস্যের তথ্য নেই। আদায়ে যাওয়ার আগে সিঙ্ক করুন।';

  @override
  String get dashboardQuickActions => 'দ্রুত কাজ';

  @override
  String get dashboardSyncCtaNone =>
      'এই ডিভাইসে এখনো কিছু নেই। আপনার রেজিস্টার ও সদস্য লোড করতে সিঙ্ক করুন।';

  @override
  String get dashboardSyncCtaDownloadRegister =>
      'আপনার রেজিস্টার তালিকা প্রস্তুত। আদায় শুরু করতে একটি রেজিস্টার ডাউনলোড করুন।';

  @override
  String dashboardUploadAlertTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count টি আপলোডের অপেক্ষায়',
      one: '১ টি আপলোডের অপেক্ষায়',
    );
    return '$_temp0';
  }

  @override
  String get dashboardUploadNow => 'এখনই আপলোড করুন';

  @override
  String syncMembersSyncedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count জন সদস্য এই ডিভাইসে আছেন',
      one: '১ জন সদস্য এই ডিভাইসে আছেন',
    );
    return '$_temp0। আদায় স্ক্রিন থেকে আদায় করুন।';
  }

  @override
  String get syncUploadNow => 'এখনই আপলোড করুন';

  @override
  String get syncSwitchBlockedTitle => 'আগে আপলোড করুন';

  @override
  String syncSwitchBlockedBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count টি আদায় বা সদস্য',
      one: '১ টি আদায় বা সদস্য',
    );
    return '$name-এ $_temp0 আপলোডের অপেক্ষায় আছে। রেজিস্টার ডাউনলোড করার আগে আপলোড করুন।';
  }

  @override
  String syncBlockedUploadFirstBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count টি আদায় বা সদস্য আপলোডের অপেক্ষায় আছে',
      one: '১ টি আদায় বা সদস্য আপলোডের অপেক্ষায় আছে',
    );
    return '$_temp0। সিঙ্ক করার আগে আপলোড করুন।';
  }

  @override
  String get syncApproveMembers => 'সদস্য অনুমোদন করুন';

  @override
  String get syncApprovingMembers => 'সদস্য অনুমোদন হচ্ছে…';

  @override
  String syncMembersApproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count জন সদস্য অনুমোদিত ও সিঙ্ক হয়েছে',
      one: '১ জন সদস্য অনুমোদিত ও সিঙ্ক হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String get syncDownloadOneRegister => 'শুধু এই রেজিস্টার ডাউনলোড করুন';

  @override
  String get syncDownloading => 'ডাউনলোড হচ্ছে…';

  @override
  String get syncCameBackEmpty => 'খালি এসেছে — কিছুই পরিবর্তন হয়নি';

  @override
  String get syncNeedsConnection =>
      'সিঙ্ক করতে সংযোগ প্রয়োজন। যা ডাউনলোড হয়ে আছে তা অফলাইনেও কাজ করে।';

  @override
  String get syncWorkSavedOffline =>
      'আপনার কাজ এই ডিভাইসে সংরক্ষিত আছে এবং সংযোগ ফিরলে আপলোড হবে।';

  @override
  String get syncRefreshAfterUpload =>
      'আপলোড হয়েছে। সার্ভারে ব্যালেন্স পরিবর্তিত হয়েছে — আবার আদায়ের আগে রেজিস্টার রিফ্রেশ করুন।';

  @override
  String get syncNothingWaiting =>
      'অপেক্ষমাণ কিছু নেই। এই ডিভাইসের সব তথ্য সার্ভারে পৌঁছেছে।';

  @override
  String get syncNoUploadEndpoint =>
      'সার্ভার এখনো আদায়ের তথ্য গ্রহণ করে না। আপনার কাজ এই ডিভাইসে সংরক্ষিত আছে এবং এন্ডপয়েন্ট চালু হলে আপনাআপনি আপলোড হবে।';

  @override
  String syncAwaitingEndpoint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি সদস্য এন্ট্রি বা প্রস্তাব',
      one: '১টি সদস্য এন্ট্রি বা প্রস্তাব',
    );
    return '$_temp0 এই ডিভাইসে সংরক্ষিত। সার্ভারে এখনো গ্রহণের এন্ডপয়েন্ট নেই।';
  }

  @override
  String syncRegistersUpdated(String name, int members) {
    return '$name হালনাগাদ হয়েছে · $members জন সদস্য';
  }

  @override
  String syncAllUpdated(int registers, int members) {
    return '$registersটি রেজিস্টার হালনাগাদ · $members জন সদস্য আদায়ের জন্য প্রস্তুত';
  }

  @override
  String syncSomeFailed(int done, int total, int failed) {
    return '$total এর মধ্যে $done ডাউনলোড · $failedটি ব্যর্থ';
  }

  @override
  String get outboxWaitingGroup => 'আপলোডের অপেক্ষায়';

  @override
  String get outboxFailedGroup => 'ব্যর্থ';

  @override
  String get outboxUploadedGroup => 'আপলোড হয়েছে';

  @override
  String get outboxSectionCollections => 'আদায়';

  @override
  String get outboxSectionMembers => 'সদস্য';

  @override
  String get outboxUngrouped => 'কোনো সমিতি নেই';

  @override
  String get outboxSending => 'পাঠানো হচ্ছে…';

  @override
  String outboxEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি এন্ট্রি',
      one: '১টি এন্ট্রি',
    );
    return '$_temp0';
  }

  @override
  String outboxAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count বার চেষ্টা',
      one: '১ বার চেষ্টা',
    );
    return '$_temp0';
  }

  @override
  String get outboxTypeCollection => 'আদায়';

  @override
  String get outboxTypeMemberEntry => 'নতুন সদস্য';

  @override
  String get outboxTypeLoanProposal => 'ঋণ প্রস্তাব';

  @override
  String get outboxWhatWillBeSent => 'যা পাঠানো হবে';

  @override
  String get outboxDetails => 'বিস্তারিত';

  @override
  String get outboxSentToServerAs => 'সার্ভারে যাবে';

  @override
  String get outboxRecorded => 'রেকর্ড হয়েছে';

  @override
  String get outboxLastError => 'সর্বশেষ ত্রুটি';

  @override
  String get outboxNoAmount =>
      'এই এন্ট্রিতে কোনো টাকা নেই — এটি তথ্য নিবন্ধন করে, লেনদেন নয়।';

  @override
  String get outboxWaitingDetail =>
      'এই ডিভাইসে সংরক্ষিত। পরবর্তী সিঙ্কে পাঠানো হবে।';

  @override
  String get outboxSendingDetail => 'সার্ভারে পাঠানো হচ্ছে।';

  @override
  String get outboxUploadedDetail => 'সার্ভার এই এন্ট্রি গ্রহণ করেছে।';

  @override
  String get outboxFailedDetail =>
      'সার্ভার এই এন্ট্রি বাতিল করেছে। এটি ডিভাইসে থেকে যাবে।';

  @override
  String get staleNeverDownloaded =>
      'এই রেজিস্টার কখনো ডাউনলোড হয়নি। এখানের কোনো তথ্য নির্ভরযোগ্য নয়।';

  @override
  String staleOld(String age) {
    return '$age ডাউনলোড হয়েছে। ব্যালেন্স সম্ভবত বদলে গেছে — আদায়ের আগে রিফ্রেশ করুন।';
  }

  @override
  String staleAgeing(String age) {
    return '$age ডাউনলোড হয়েছে। এরপর শাখায় কোনো জমা হলে তা এখানে দেখাবে না।';
  }

  @override
  String get ageJustNow => 'এইমাত্র';

  @override
  String ageMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count মিনিট আগে',
      one: '১ মিনিট আগে',
    );
    return '$_temp0';
  }

  @override
  String ageHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ঘণ্টা আগে',
      one: '১ ঘণ্টা আগে',
    );
    return '$_temp0';
  }

  @override
  String ageDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন আগে',
      one: '১ দিন আগে',
    );
    return '$_temp0';
  }

  @override
  String get collectionNoLoan => 'এই সদস্যের কোনো চলমান ঋণ নেই।';

  @override
  String collectionOverpaid(String amount) {
    return '$amount বেশি জমা — আদায়ের কিছু নেই।';
  }

  @override
  String get collectionSyncFirst =>
      'আদায়ে যাওয়ার আগে আপনার রেজিস্টার ডাউনলোড করুন।';

  @override
  String get collectionNoGroups =>
      'এই রেজিস্টারে ডিভাইসে কোনো সমিতি নেই। সিঙ্ক করুন, তারপরও খালি থাকলে শাখার সাথে রেজিস্টার আইডি যাচাই করুন।';

  @override
  String get memberLabel => 'সদস্য';

  @override
  String get formMemberName => 'সদস্যের নাম';

  @override
  String get formFatherName => 'পিতার নাম';

  @override
  String get formMotherName => 'মাতার নাম';

  @override
  String get formSpouseName => 'স্বামী/স্ত্রীর নাম';

  @override
  String get formDateOfBirth => 'জন্ম তারিখ';

  @override
  String get formAdmissionDate => 'ভর্তির তারিখ';

  @override
  String get formMaritalStatus => 'বৈবাহিক অবস্থা';

  @override
  String get formMarried => 'বিবাহিত';

  @override
  String get formUnmarried => 'অবিবাহিত';

  @override
  String get formWidowed => 'বিধবা/বিপত্নীক';

  @override
  String get formDivorced => 'তালাকপ্রাপ্ত';

  @override
  String get formPresentAddress => 'বর্তমান ঠিকানা';

  @override
  String get formPermanentAddress => 'স্থায়ী ঠিকানা';

  @override
  String get formSameAddress => 'স্থায়ী ঠিকানা একই';

  @override
  String get formOccupation => 'পেশা';

  @override
  String get formEducation => 'শিক্ষাগত যোগ্যতা';

  @override
  String get formMonthlyIncome => 'মাসিক আয়';

  @override
  String get formNid => 'এনআইডি নম্বর';

  @override
  String get formBirthCertificate => 'জন্ম নিবন্ধন নম্বর';

  @override
  String get formContactNumber => 'মোবাইল নম্বর';

  @override
  String get formNotes => 'মন্তব্য';

  @override
  String get formOptional => 'ঐচ্ছিক';

  @override
  String get formSelectGroupForMember =>
      'সদস্য যে সমিতিতে যোগ দেবে তা নির্বাচন করুন';

  @override
  String get formEnterDateOfBirth => 'জন্ম তারিখ দিন';

  @override
  String get formNidLength => 'এনআইডি ১৭ সংখ্যার হয়';

  @override
  String get formSmartCardLength => 'স্মার্ট কার্ড নম্বর ১০ সংখ্যার হয়';

  @override
  String get formBirthCertificateLength => 'জন্ম নিবন্ধন নম্বর ১৭ সংখ্যার হয়';

  @override
  String get formContactRequired => 'মোবাইল নম্বর দিন';

  @override
  String get formContactFormat => '১১ সংখ্যার নম্বর দিন';

  @override
  String get formContactStart01 => 'নম্বরটি অবশ্যই ০১ দিয়ে শুরু হবে';

  @override
  String get formMobileLength => '১১ সংখ্যার মোবাইল নম্বর দিন';

  @override
  String formEnterField(String label) {
    return '$label দিন';
  }

  @override
  String get formSelect => 'নির্বাচন করুন';

  @override
  String get memberStepMember => 'সদস্য';

  @override
  String get memberStepContact => 'যোগাযোগ ও পরিচয়পত্র';

  @override
  String get memberStepAddress => 'ঠিকানা';

  @override
  String get memberStepImages => 'ছবি';

  @override
  String get memberStepOther => 'অন্যান্য তথ্য';

  @override
  String get memberStepNeedsAttention => 'এই ধাপে কিছু সংশোধন করতে হবে';

  @override
  String get memberSyncFirst =>
      'প্রথমে রেজিস্টার সিঙ্ক করুন — নতুন সদস্যকে একটি সমিতিতে যুক্ত করতে হয়।';

  @override
  String get memberSavedLocally =>
      'সদস্য এই ডিভাইসে সংরক্ষিত। সার্ভারে এন্ডপয়েন্ট এলে আপলোড হবে।';

  @override
  String memberCreatedSuccess(String name) {
    return '\"$name\" সদস্যটি সার্ভারে তৈরি হয়েছে।';
  }

  @override
  String get proposalSavedLocally =>
      'প্রস্তাব এই ডিভাইসে সংরক্ষিত। সার্ভারে এন্ডপয়েন্ট এলে আপলোড হবে।';

  @override
  String get proposalNoEndpoint =>
      'প্রস্তাব এই ডিভাইসে সংরক্ষিত হয়। সার্ভারে এখনো জমা দেওয়ার এন্ডপয়েন্ট নেই।';

  @override
  String get proposalSyncFirst =>
      'প্রথমে রেজিস্টার সিঙ্ক করুন — প্রস্তাব ফর্মে সদস্য, কম্পোনেন্ট ও উদ্দেশ্যের তালিকা প্রয়োজন।';

  @override
  String get proposalLoanComponent => 'ঋণ কম্পোনেন্ট';

  @override
  String get proposalPurpose => 'উদ্দেশ্য';

  @override
  String get proposalAmount => 'প্রস্তাবিত পরিমাণ';

  @override
  String get proposalSelectComponentFirst =>
      'অনুমোদিত সীমা দেখতে কম্পোনেন্ট নির্বাচন করুন';

  @override
  String proposalAmountRange(String min, String max) {
    return '$min থেকে $max এর মধ্যে';
  }

  @override
  String proposalAmountOutOfRange(String min, String max) {
    return '$min থেকে $max এর মধ্যে হতে হবে';
  }

  @override
  String get proposalEmployment => 'সৃষ্ট কর্মসংস্থান';

  @override
  String get proposalSelfFull => 'স্ব-কর্মসংস্থান (পূর্ণকালীন)';

  @override
  String get proposalSelfPart => 'স্ব-কর্মসংস্থান (খণ্ডকালীন)';

  @override
  String get proposalWageFull => 'মজুরি কর্মসংস্থান (পূর্ণকালীন)';

  @override
  String get proposalWagePart => 'মজুরি কর্মসংস্থান (খণ্ডকালীন)';

  @override
  String get proposalMale => 'পুরুষ';

  @override
  String get proposalFemale => 'নারী';

  @override
  String get proposalTotalSavings => 'মোট সঞ্চয়';

  @override
  String get proposalNoExistingLoan => 'কোনো চলমান ঋণ নেই';

  @override
  String get syncNoRegisters => 'আপনার অ্যাকাউন্টে কোনো রেজিস্টার নেই';

  @override
  String get syncNoRegistersDetail =>
      'সার্ভার আপনার সাইন ইন গ্রহণ করেছে, কিন্তু আদায় করার মতো কোনো রেজিস্টার নেই। এটি শাখা থেকে সেট করা হয়, এই ডিভাইসে নয় — আপনার শাখা অফিসে যোগাযোগ করুন।';

  @override
  String get logoutConfirmTitle => 'লগ আউট করবেন?';

  @override
  String get logoutConfirmPlain =>
      'ডাউনলোড করা সদস্যের তথ্য এই ডিভাইস থেকে মুছে যাবে। সাইন ইন করার পর আবার ডাউনলোড করতে পারবেন।';

  @override
  String logoutConfirmPending(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি আদায়',
      one: '১টি আদায়',
    );
    return '$_temp0 এখনো সার্ভারে পৌঁছায়নি। লগ আউট করলে $amount এর রেকর্ড স্থায়ীভাবে মুছে যাবে। সম্ভব হলে আগে আপলোড করুন।';
  }

  @override
  String get logoutAnyway => 'লগ আউট ও মুছে ফেলুন';

  @override
  String get logoutUploadFirst => 'আগে আপলোড করুন';

  @override
  String get rowBreakdown => 'বিভাজন';

  @override
  String rowAllocated(String allocated, String total) {
    return '$total এর মধ্যে $allocated বণ্টন হয়েছে';
  }

  @override
  String get rowAllocateRemainder =>
      'সংরক্ষণের আগে পুরো টাকা নিচের খাতগুলোতে ভাগ করুন';

  @override
  String get rowOverpaidShort => 'বেশি জমা — আদায়ের কিছু নেই';

  @override
  String get rowTapToEdit => 'সম্পাদনা করতে চাপুন';

  @override
  String sheetSummary(int done, int total) {
    return '$total এর মধ্যে $done আদায় হয়েছে';
  }

  @override
  String get memberCreateTitle => 'সদস্য তৈরি করুন';

  @override
  String get memberSaving => 'সংরক্ষণ হচ্ছে...';

  @override
  String get memberGroup => 'সমিতি';

  @override
  String get memberAuthorizedPerson => 'অনুমোদিত ব্যক্তি';

  @override
  String get memberGender => 'লিঙ্গ';

  @override
  String get memberOther => 'অন্যান্য';

  @override
  String get memberAge => 'বয়স';

  @override
  String get memberNationalId => 'জাতীয় পরিচয়পত্র';

  @override
  String get memberSmartCard => 'স্মার্ট কার্ড';

  @override
  String get memberTinCertificate => 'টিআইএন সনদ';

  @override
  String get memberMobileNumber => 'মোবাইল নম্বর';

  @override
  String get memberSameAsPresent => 'স্থায়ী ঠিকানা বর্তমান ঠিকানার মতোই';

  @override
  String get memberCountry => 'দেশ';

  @override
  String get memberDivision => 'বিভাগ';

  @override
  String get memberDistrict => 'জেলা';

  @override
  String get memberUpazilla => 'উপজেলা';

  @override
  String get memberUnion => 'ইউনিয়ন';

  @override
  String get memberVillage => 'গ্রাম';

  @override
  String get memberHomeLocation => 'বাড়ির অবস্থান';

  @override
  String get memberImage => 'ছবি';

  @override
  String get memberSignature => 'স্বাক্ষর';

  @override
  String get memberNidFront => 'এনআইডি সামনে';

  @override
  String get memberNidBack => 'এনআইডি পেছনে';

  @override
  String get memberAcademicQualification => 'শিক্ষাগত যোগ্যতা';

  @override
  String get memberAdmissionFee => 'ভর্তি ফি';

  @override
  String get memberPassbookFee => 'পাসবুক ফি';

  @override
  String get memberPassbookNo => 'পাসবুক নম্বর';

  @override
  String get memberVerificationNote => 'যাচাই নোট';

  @override
  String get memberRemarks => 'মন্তব্য';

  @override
  String get memberCompulsorySavingsTarget => 'বাধ্যতামূলক সঞ্চয় লক্ষ্যমাত্রা';

  @override
  String get memberVolunteerSavingsTarget => 'স্বেচ্ছা সঞ্চয় লক্ষ্যমাত্রা';

  @override
  String get memberInitialSavingsAmount => 'প্রাথমিক সঞ্চয়ের পরিমাণ';

  @override
  String get memberIdentifierName => 'পরিচয়কারীর নাম';

  @override
  String get memberRelationWith => 'সম্পর্ক';

  @override
  String get memberReferenceMember => 'রেফারেন্স সদস্য';

  @override
  String get memberIncomeType => 'আয়ের ধরন';

  @override
  String get memberIncomeAmount => 'আয়ের পরিমাণ';

  @override
  String get memberFamilyMember => 'পরিবারের সদস্য';

  @override
  String get memberChildren => 'সন্তান';

  @override
  String get memberTotalIncome => 'মোট আয়';

  @override
  String get memberResidentialHouseArea => 'বসতবাড়ির এলাকা';

  @override
  String get memberLocation => 'অবস্থান';

  @override
  String get memberArableLandArea => 'আবাদি জমির এলাকা';

  @override
  String get memberPreviouslyLoanReceiver => 'পূর্বে ঋণ গ্রহীতা';

  @override
  String get memberRelatedToOtherProgram => 'অন্য কর্মসূচির সাথে সম্পর্কিত';

  @override
  String get memberMemberOfOtherOrganization => 'অন্য সংস্থার সদস্য';

  @override
  String get memberTapToUpload => 'ছবি যোগ করুন';

  @override
  String get memberTakePhoto => 'ছবি তুলুন';

  @override
  String get memberChooseFile => 'ফাইল বাছাই করুন';

  @override
  String get memberRemovePhoto => 'সরান';

  @override
  String get memberCaptureFailed =>
      'ছবি তোলা যায়নি। আবার চেষ্টা করুন, অথবা ফাইল বাছাই করুন।';

  @override
  String get memberFileAttached => 'যুক্ত হয়েছে';

  @override
  String get memberSelectGroup => 'সদস্য যে সমিতিতে যোগ দেবে তা নির্বাচন করুন';

  @override
  String get memberFileReadError => 'নির্বাচিত ফাইলটি পড়া যায়নি।';

  @override
  String get memberLocationRequired =>
      'বর্তমান ঠিকানার জন্য বিভাগ, জেলা, উপজেলা, ইউনিয়ন ও গ্রাম নির্বাচন করুন।';

  @override
  String get memberLocationLoadFailed =>
      'অবস্থান তালিকা লোড করা যায়নি। সংযোগ পরীক্ষা করুন।';

  @override
  String get memberIsRented => 'ভাড়াটিয়া';

  @override
  String get formAgeBetween22And48 => 'বয়স ২২ থেকে ৪৮ বছরের মধ্যে হতে হবে';

  @override
  String get demoBanner => 'ডেমো';

  @override
  String get outboxEdit => 'সম্পাদনা';

  @override
  String get outboxDelete => 'মুছুন';

  @override
  String get outboxDeleteConfirmTitle => 'এই এন্ট্রি মুছবেন?';

  @override
  String outboxDeleteConfirmCollection(String member, String date) {
    return '$date তারিখে $member-এর আদায় এই ডিভাইস থেকে মুছে যাবে এবং সদস্যটি অনাদায়ী দেখাবে। এটি ফেরানো যাবে না।';
  }

  @override
  String get outboxDeleteConfirmOther =>
      'এই এন্ট্রি এই ডিভাইস থেকে মুছে যাবে। এটি ফেরানো যাবে না।';

  @override
  String outboxMayHaveReached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count বার',
      one: 'একবার',
    );
    return 'এই এন্ট্রি আগে $_temp0 পাঠানোর চেষ্টা হয়েছে এবং সার্ভারে পৌঁছে থাকতে পারে। পরিবর্তনের আগে সুপারভাইজারের সাথে মিলিয়ে নিন।';
  }

  @override
  String get outboxCannotChangeSending =>
      'এই এন্ট্রি এখন পাঠানো হচ্ছে, তাই পরিবর্তন করা যাবে না।';

  @override
  String get outboxCannotChangeUploaded =>
      'সার্ভারে এই এন্ট্রি ইতিমধ্যে আছে, তাই এখানে পরিবর্তন করা যাবে না।';

  @override
  String get outboxMemberMissing =>
      'সদস্যটি ডাউনলোড করা রেজিস্টারে আর নেই, তাই এন্ট্রি সম্পাদনা করা যাবে না। চাইলে মুছে ফেলতে পারেন।';

  @override
  String get outboxCannotRead =>
      'এই এন্ট্রির সংরক্ষিত তথ্য পড়া যাচ্ছে না, তাই সম্পাদনা করা যাবে না। চাইলে মুছে ফেলতে পারেন।';

  @override
  String get outboxEditSaved => 'সংরক্ষিত হয়েছে। পরের সিঙ্কে পাঠানো হবে।';

  @override
  String get outboxDeleted => 'এন্ট্রি মুছে ফেলা হয়েছে।';

  @override
  String get collectionBeingSent =>
      'এই সদস্যের আদায় এখন পাঠানো হচ্ছে। একটু পরে আবার চেষ্টা করুন।';

  @override
  String get memberEditQueuedTitle => 'অপেক্ষমাণ সদস্য সম্পাদনা';

  @override
  String get memberLookupKept => 'অপরিবর্তিত — বদলাতে ইন্টারনেট সংযোগ দিন';

  @override
  String get memberPhotoMissing =>
      'সংরক্ষিত ছবিটি আর এই ডিভাইসে নেই। প্রয়োজনে আবার তুলুন।';

  @override
  String get memberQueuedUpdated => 'সংরক্ষিত হয়েছে। সংযোগ পেলে পাঠানো হবে।';

  @override
  String get loanEditQueuedTitle => 'অপেক্ষমাণ প্রস্তাব সম্পাদনা';

  @override
  String loanQueuedItemMissing(String item) {
    return '$item আর ডাউনলোড করা তথ্যে নেই। আবার বেছে নিন।';
  }

  @override
  String get loanQueuedUpdated =>
      'প্রস্তাব হালনাগাদ হয়েছে। এটি এই ডিভাইসে সংরক্ষিত থাকবে।';

  @override
  String get memberNidScanHint =>
      'সদস্যের তথ্য স্বয়ংক্রিয়ভাবে পূরণ করতে এনআইডির সামনের ও পেছনের ছবি তুলুন বা বাছাই করুন, অথবা হাতে লিখতে পরবর্তী চাপুন।';

  @override
  String get memberNidScanning => 'এনআইডি কার্ড স্ক্যান হচ্ছে…';

  @override
  String get memberNidScanSuccess =>
      'এনআইডি থেকে তথ্য পাওয়া গেছে। পরবর্তী ধাপে যাচাই ও সম্পাদনা করুন।';

  @override
  String get memberNidScanEmpty =>
      'এনআইডির ছবি থেকে লেখা পড়া যায়নি। পরিষ্কার ছবি তুলুন অথবা হাতে লিখুন।';

  @override
  String get memberNidScanFailed =>
      'এনআইডি স্ক্যান করা যায়নি। আপনি হাতে তথ্য লিখতে পারেন।';

  @override
  String get memberNidRescan => 'পুনরায় স্ক্যান';

  @override
  String get memberNidPdfSkipOcr =>
      'পিডিএফ যুক্ত হয়েছে। অটো-ফিল শুধু এনআইডি ছবির জন্য কাজ করে।';

  @override
  String memberNidAutoFilledFields(String fields) {
    return 'স্বয়ংক্রিয়ভাবে পূরণ হয়েছে: $fields';
  }
}
