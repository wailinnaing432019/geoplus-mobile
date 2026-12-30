import '../providers/locale_provider.dart';

class AppStrings {
  const AppStrings(this.lang);

  final AppLanguage lang;

  bool get isMy => lang == AppLanguage.my;

  static AppStrings of(AppLanguage lang) => AppStrings(lang);

  // Navigation Tabs
  String get tabHome => isMy ? 'ရုံးတက်/ဆင်း' : 'Check-In';
  String get tabHistory => isMy ? 'မှတ်တမ်း' : 'History';
  String get tabLeaves => isMy ? 'ခွင့်တိုင်ကြား' : 'Leaves';
  String get tabProfile => isMy ? 'ကိုယ်ရေးအချက်' : 'Profile';

  // Common Actions & Status
  String get cancel => isMy ? 'မလုပ်တော့ပါ' : 'Cancel';
  String get submit => isMy ? 'တင်သွင်းမည်' : 'Submit';
  String get submitting => isMy ? 'တင်သွင်းနေသည်...' : 'Submitting...';
  String get refresh => isMy ? 'ပြန်လည်စစ်ဆေးမည်' : 'Refresh';
  String get loading => isMy ? 'ခေတ္တစောင့်ပါ...' : 'Loading...';
  String get all => isMy ? 'အားလုံး' : 'All';
  String get pending => isMy ? 'စောင့်ဆိုင်းဆဲ' : 'PENDING';
  String get approved => isMy ? 'အတည်ပြုပြီး' : 'APPROVED';
  String get rejected => isMy ? 'ပယ်ချခံရ' : 'REJECTED';
  String get present => isMy ? 'ရုံးတက်' : 'PRESENT';
  String get late => isMy ? 'နောက်ကျ' : 'LATE';
  String get halfDay => isMy ? 'တစ်ဝက်ပျက်' : 'HALF DAY';
  String get unassigned => isMy ? 'သတ်မှတ်မထား' : 'Unassigned';

  String statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return approved;
      case 'rejected':
        return rejected;
      case 'pending':
        return pending;
      case 'pending_manager':
        return pendingManager;
      case 'present':
        return present;
      case 'late':
        return late;
      case 'half_day':
        return halfDay;
      default:
        return status.toUpperCase();
    }
  }

  // Auth / Login
  String get signInSubtitle => isMy
      ? 'လုံခြုံစိတ်ချစွာ ရုံးတက်မှတ်တမ်းသွင်းရန် ဝန်ထမ်းအကောင့်ဖြင့် ဝင်ရောက်ပါ။'
      : 'Sign in with your employee credentials to check in securely.';
  String get workEmail => isMy ? 'လုပ်ငန်းသုံး အီးမေးလ်' : 'Work Email';
  String get emailValidation =>
      isMy ? 'မှန်ကန်သော အီးမေးလ်ထည့်သွင်းပါ' : 'Enter a valid work email';
  String get passwordLabel => isMy ? 'စကားဝှက် (Password)' : 'Password';
  String get passwordValidation =>
      isMy ? 'စကားဝှက်ထည့်သွင်းပါ' : 'Enter your password';
  String get signIn => isMy ? 'အကောင့်ဝင်ရောက်မည်' : 'Sign In';
  String get signOut => isMy ? 'အကောင့်မှ ထွက်မည်' : 'Sign Out';
  String get hardwareDeviceId =>
      isMy ? 'စက်ပစ္စည်းအမှတ် (Device ID)' : 'Hardware Device ID';
  String get viewOnboardingGuide =>
      isMy ? 'အသုံးပြုနည်း လမ်းညွှန်ကြည့်ရန်' : 'View App Walkthrough';

  // Device Binding Errors
  String get phoneBoundTitle => isMy
      ? 'ဤဖုန်းသည် အခြားဝန်ထမ်းအကောင့်နှင့် ချိတ်ဆက်ထားပြီးဖြစ်သည်'
      : 'Phone Already Bound to Another Account';
  String get phoneBoundMessage => isMy
      ? 'ဤဖုန်းကို အခြားဝန်ထမ်းအကောင့်တစ်ခုတွင် ချိတ်ဆက်အသုံးပြုနေပါသည်။ ဖုန်းတစ်လုံးလျှင် ဝန်ထမ်းအကောင့်တစ်ခုသာ ခွင့်ပြုပါသည်။'
      : 'This mobile device is already linked to another active employee account. Each physical phone can only be bound to one account.';
  List<String> get phoneBoundSteps => isMy
      ? const [
          '၁။ ဝန်ထမ်းချင်း ဖုန်းမျှဝေ၍ Check-in လုပ်ခြင်း မပြုပါနှင့်။',
          '၂။ ဖုန်းအသစ်ပြောင်းလဲပါက HR ထံ ယခင်အကောင့်၏ Device Binding ဖြုတ်ပေးရန် တောင်းဆိုပါ။',
          '၃။ HR မှ Reset လုပ်ပြီးပါက ထပ်မံဝင်ရောက်ကြည့်ပါ။',
        ]
      : const [
          '1. Do not share devices for attendance check-ins.',
          '2. Ask HR to click "Reset Device" on the previous employee account if you switched phones.',
          '3. Try signing in again once HR clears the old binding.',
        ];

  String get accountBoundTitle => isMy
      ? 'သင်၏အကောင့်သည် အခြားဖုန်းတစ်လုံးနှင့် ချိတ်ဆက်ထားသည်'
      : 'Account Locked to Another Phone';
  String get accountBoundMessage => isMy
      ? 'သင်၏ဝန်ထမ်းအကောင့်ကို အခြားမိုဘိုင်းဖုန်းတစ်လုံးတွင် မှတ်ပုံတင်ထားပြီးဖြစ်ပါသည်။'
      : 'Your employee account is already registered to a different mobile phone.';
  List<String> get accountBoundSteps => isMy
      ? const [
          '၁။ ကုမ္ပဏီ HR တာဝန်ခံထံ ဆက်သွယ်ပါ။',
          '၂။ HR Portal > Employees တွင် သင့်အကောင့်အတွက် "Reset Device" နှိပ်ပေးရန် တောင်းဆိုပါ။',
          '၃။ ပြီးလျှင် ဤဖုန်းအသစ်ဖြင့် ပြန်လည်ဝင်ရောက်ပါ။',
        ]
      : const [
          '1. Contact your company HR Administrator.',
          '2. Ask HR to open Employees and click "Reset Device" on your profile.',
          '3. Log in again on this phone to bind this device.',
        ];

  // Home & Attendance Screen
  String get attendanceTitle =>
      isMy ? 'GeoPlus ဝန်ထမ်းပေါ်တယ်' : 'GeoPlus Portal';
  String helloGreeting(String name) =>
      isMy ? 'မင်္ဂလာပါ၊ $name' : 'Hello, $name';
  String get shiftLabel => isMy ? 'အလုပ်ချိန်' : 'Shift';
  String get noShiftAssigned =>
      isMy ? 'အလုပ်ချိန် သတ်မှတ်မထားပါ' : 'No shift assigned';
  String get checkInBtn => isMy ? 'ရုံးတက်မှတ်တမ်းသွင်းရန်' : 'Check In';
  String get checkingIn => isMy ? 'မှတ်တမ်းသွင်းနေသည်...' : 'Checking In...';
  String get checkOutBtn => isMy ? 'ရုံးဆင်းမှတ်တမ်းသွင်းရန်' : 'Check Out';
  String get checkingOut => isMy ? 'ရုံးဆင်းနေသည်...' : 'Checking Out...';
  String get noSelfieTitle =>
      isMy ? 'Selfie ဓာတ်ပုံ မရိုက်ကူးရသေးပါ' : 'No Selfie Captured';
  String get noSelfieBody => isMy
      ? 'ကင်မရာ Selfie ပယ်ဖျက်လိုက်သည် (သို့) မရရှိနိုင်ပါ။ GPS တည်နေရာဖြင့် ရုံးတက်မှတ်တမ်းသွင်းမည်လား?'
      : 'Camera selfie was cancelled or unavailable. Proceed with GPS check-in?';
  String get cameraUnavailableMsg => isMy
      ? 'ကင်မရာအသုံးမပြုနိုင်ပါ။ GPS ဖြင့် ဆက်လက်လုပ်ဆောင်ပါမည်။'
      : 'Camera unavailable. Proceeding with GPS verification.';
  String get todayAttendance =>
      isMy ? 'ယနေ့ ရုံးတက်/ဆင်း မှတ်တမ်း' : "Today's Attendance";
  String get checkInTimeLabel => isMy ? 'ရုံးတက်ချိန်' : 'Check-In';
  String get checkOutTimeLabel => isMy ? 'ရုံးဆင်းချိန်' : 'Check-Out';
  String get checkOutPending =>
      isMy ? 'ရုံးဆင်းမှတ်တမ်း မသွင်းရသေးပါ' : 'Pending';
  String formatWorkDuration(int mins) {
    if (mins <= 0) return isMy ? '0 မိနစ်' : '0m';
    final h = mins ~/ 60;
    final m = mins % 60;
    if (h == 0) return isMy ? '$m မိနစ်' : '${m}m';
    if (m == 0) return isMy ? '$h နာရီ' : '${h}h';
    return isMy ? '$h နာရီ $m မိနစ်' : '${h}h ${m}m';
  }

  String workedMinutesText(int mins) =>
      isMy ? 'အလုပ်ချိန် ${formatWorkDuration(mins)}' : 'Worked ${formatWorkDuration(mins)}';
  String lateMinutesText(int mins) =>
      isMy ? '($mins မိနစ် နောက်ကျ)' : '(${mins}m late)';

  // Geofence & Fake GPS
  String get noBranchAssigned =>
      isMy ? 'ရုံးခွဲ သတ်မှတ်မထားပါ' : 'No Branch Assigned';
  String distanceToOffice(String dist, int radius) => isMy
      ? 'ရုံးနှင့်အကွာအဝေး: ${dist}m (ခွင့်ပြု: ${radius}m)'
      : 'Distance to office: ${dist}m (Allowed: ${radius}m)';
  String get insideGeofence =>
      isMy ? 'ရုံးသတ်မှတ်နယ်မြေအတွင်း ရှိနေပါသည်' : 'Inside office geofence';
  String get outsideGeofence => isMy
      ? 'ရုံးနယ်မြေပြင်ပ ရောက်နေသည် — ပြင်ပတာဝန်ဖြစ်ပါက Field Work ဖွင့်ပါ'
      : 'Outside office geofence — enable Field Work if visiting a client';
  String get acquiringGps =>
      isMy ? 'GPS တည်နေရာ ရှာဖွေနေသည်...' : 'Acquiring GPS coordinates...';
  String get fieldWorkTitle =>
      isMy ? 'ပြင်ပတာဝန် (Field Work)' : 'Field Work Check-In';
  String get fieldWorkSubtitle => isMy
      ? 'ရုံးပြင်ပတာဝန်ထမ်းဆောင်ချိန်တွင် ရုံးအကွာအဝေးကန့်သတ်ချက်ကို ကျော်လွန်ခွင့်ပြုရန်'
      : 'Bypass office radius check when working off-site';
  String get fakeGpsTitle =>
      isMy ? 'GPS အတု (Fake GPS) တွေ့ရှိပါသည်' : 'Fake GPS / Mock Location Detected';
  String get fakeGpsBody => isMy
      ? 'တည်နေရာအတုပြုလုပ်သည့် App များကို ခွင့်မပြုပါ။ Developer Options မှ Mock Location ပိတ်ပြီး ပြန်လည်စစ်ဆေးပါ။'
      : 'Mock location apps are blocked for attendance verification. Disable mock GPS in Developer Options and refresh your location.';

  // Home Dashboard Widgets & Quick Actions
  String get pinnedAnnouncement =>
      isMy ? 'အရေးကြီး ကြေညာချက်' : 'Pinned Announcement';
  String get upcomingHoliday =>
      isMy ? 'နီးကပ်လာသော ရုံးပိတ်ရက်' : 'Upcoming Holiday';
  String get noUpcomingHolidays =>
      isMy ? 'လာမည့် ရုံးပိတ်ရက် မရှိသေးပါ' : 'No upcoming holidays scheduled';
  String daysLeft(int days) => days == 0
      ? (isMy ? 'ယနေ့' : 'Today')
      : days == 1
          ? (isMy ? 'မနက်ဖြန်' : 'Tomorrow')
          : (isMy ? '$days ရက်အလို' : 'In $days days');
  String get quickActions => isMy ? 'အမြန်ဝန်ဆောင်မှုများ' : 'Quick Actions';
  String get actionOvertime =>
      isMy ? 'အချိန်ပို (OT)' : 'Overtime (OT)';
  String get actionMissedPunch =>
      isMy ? 'အဝင်/အထွက် ပြင်ဆင်' : 'Missed Punch';
  String get actionAnnouncements =>
      isMy ? 'ရုံးကြေညာချက်များ' : 'Announcements';
  String get actionRules =>
      isMy ? 'ရုံးစည်းကမ်းချက်များ' : 'Company Rules';
  String get actionHolidays =>
      isMy ? 'ရုံးပိတ်ရက်များ' : 'Holidays';
  String get actionDirectory =>
      isMy ? 'ဝန်ထမ်းလမ်းညွှန်' : 'Directory';

  // Attendance History
  String get attendanceHistoryTitle =>
      isMy ? 'ရုံးတက်/ဆင်း မှတ်တမ်းများ' : 'Attendance History';
  String get presentCountLabel => isMy ? 'တက်ရောက်' : 'Present';
  String get lateCountLabel => isMy ? 'နောက်ကျ' : 'Late';
  String get hoursCountLabel => isMy ? 'နာရီပေါင်း' : 'Hours';
  String get noHistoryLogs =>
      isMy ? 'ဤလအတွက် မှတ်တမ်းမရှိသေးပါ။' : 'No attendance logs for this month.';

  // Leaves & Balances
  String get leaveRequestsTitle =>
      isMy ? 'ခွင့်တိုင်ကြားရန် နှင့် မှတ်တမ်း' : 'Leave Requests';
  String get applyLeaveBtn => isMy ? 'ခွင့်တိုင်ကြားရန်' : 'Apply Leave';
  String get leaveBalanceTitle =>
      isMy ? 'နှစ်စဉ်ခွင့်လက်ကျန် (Balance)' : 'Annual Leave Balances';
  String get casualLeave => isMy ? 'ရှောင်တခင်ခွင့် (Casual)' : 'Casual Leave';
  String get medicalLeave => isMy ? 'ဆေးခွင့် (Medical)' : 'Medical Leave';
  String get unpaidLeave => isMy ? 'လစာမဲ့ခွင့် (Unpaid)' : 'Unpaid Leave';
  String leaveRemainingText(int remaining, int quota) => isMy
      ? 'လက်ကျန် $remaining / $quota ရက်'
      : '$remaining / $quota days left';
  String get submitLeaveTitle =>
      isMy ? 'ခွင့်တိုင်ကြားလွှာ တင်သွင်းရန်' : 'Submit Leave Request';
  String get leaveTypeLabel => isMy ? 'ခွင့်အမျိုးအစား' : 'Leave Type';
  String get fromLabel => isMy ? 'မှ' : 'From';
  String get toLabel => isMy ? 'ထိ' : 'To';
  String get reasonLabel => isMy ? 'အကြောင်းပြချက်' : 'Reason';
  String get enterReason =>
      isMy ? 'အကြောင်းပြချက် ထည့်သွင်းပါ' : 'Enter a reason';
  String get noLeavesYet =>
      isMy ? 'ခွင့်တိုင်ကြားထားခြင်း မရှိသေးပါ။' : 'No leave requests submitted yet.';

  // Overtime (OT) & Adjustments
  String get overtimeTitle =>
      isMy ? 'အချိန်ပို (OT) တောင်းခံရန်' : 'Overtime (OT) Requests';
  String get applyOvertime =>
      isMy ? 'OT အချိန်ပို တောင်းခံမည်' : 'Request OT';
  String get startTimeLabel => isMy ? 'စတင်ချိန်' : 'Start Time';
  String get endTimeLabel => isMy ? 'ပြီးဆုံးချိန်' : 'End Time';
  String get noOvertimeYet =>
      isMy ? 'အချိန်ပိုတောင်းဆိုမှု မရှိသေးပါ။' : 'No overtime requests submitted yet.';

  String get adjustmentTitle =>
      isMy ? 'အဝင်/အထွက် မေ့လျော့မှု ပြင်ဆင်ရန်' : 'Missed Check-In / Out Fix';
  String get applyAdjustment =>
      isMy ? 'ပြင်ဆင်ခွင့် တောင်းခံမည်' : 'Request Fix';
  String get dateLabel => isMy ? 'နေ့စွဲ' : 'Date';
  String get reqCheckInLabel =>
      isMy ? 'တောင်းဆိုသည့် ရုံးတက်ချိန်' : 'Requested Check-In';
  String get reqCheckOutLabel =>
      isMy ? 'တောင်းဆိုသည့် ရုံးဆင်းချိန်' : 'Requested Check-Out';
  String get noAdjustmentsYet => isMy
      ? 'ပြင်ဆင်တောင်းဆိုမှု မရှိသေးပါ။'
      : 'No missed-punch adjustment requests yet.';

  // Announcements, Rules, Holidays, Directory
  String get announcementsTitle =>
      isMy ? 'ရုံးကြေညာချက်များ' : 'Company Announcements';
  String get noAnnouncementsYet =>
      isMy ? 'ကြေညာချက်များ မရှိသေးပါ။' : 'No announcements published yet.';
  String get companyRulesTitle =>
      isMy ? 'ရုံးစည်းကမ်းချက်များ နှင့် မူဝါဒ' : 'Company Rules & Policies';
  String get noRulesYet =>
      isMy ? 'စည်းကမ်းချက်များ ထည့်သွင်းမထားသေးပါ။' : 'No company rules found.';
  String get holidaysTitle =>
      isMy ? 'ရုံးပိတ်ရက် ပြက္ခဒိန်' : 'Holidays Calendar';
  String get publicHolidayBadge => isMy ? 'အစိုးရရုံးပိတ်ရက်' : 'Public Holiday';
  String get companyHolidayBadge => isMy ? 'ကုမ္ပဏီပိတ်ရက်' : 'Company Holiday';
  String get directoryTitle =>
      isMy ? 'ဝန်ထမ်းလမ်းညွှန်' : 'Employee Directory';
  String get searchDirectoryHint => isMy
      ? 'အမည်၊ ကုဒ် (သို့) ဌာနဖြင့် ရှာဖွေပါ...'
      : 'Search by name, code, or department...';
  String get noCoworkersFound =>
      isMy ? 'ဝန်ထမ်း ရှာမတွေ့ပါ။' : 'No active coworkers found.';

  // Profile, Digital ID, Guide & FAQ
  String get profileTitle => isMy ? 'ကျွန်ုပ်၏ ပရိုဖိုင်' : 'My Profile';
  String get digitalIdCard =>
      isMy ? 'ဒစ်ဂျစ်တယ် ဝန်ထမ်းကတ် (ID Card)' : 'Digital Employee ID Card';
  String get userGuideAndFaq =>
      isMy ? 'အသုံးပြုနည်းလမ်းညွှန် နှင့် အမေးအဖြေများ' : 'User Guide & FAQ';
  String get languageLabel => isMy ? 'ဘာသာစကား' : 'Language';
  String get companyLabel => isMy ? 'ကုမ္ပဏီ' : 'Company';
  String get departmentLabel => isMy ? 'ဌာန' : 'Department';
  String get branchLabel => isMy ? 'ရုံးခွဲ' : 'Assigned Branch';
  String get shiftInfoLabel => isMy ? 'အလုပ်ချိန်ဇယား' : 'Assigned Shift';
  String get editProfileTitle =>
      isMy ? 'ပရိုဖိုင် ပြင်ဆင်ရန်' : 'Edit Profile';
  String get changePasswordTitle =>
      isMy ? 'စကားဝှက် ပြောင်းလဲရန်' : 'Change Password';
  String get fullNameLabel => isMy ? 'အမည်အပြည့်အစုံ' : 'Full Name';
  String get phoneLabel => isMy ? 'ဖုန်းနံပါတ်' : 'Phone Number';
  String get changePhotoLabel =>
      isMy ? 'ဓာတ်ပုံပြောင်းလဲရန်' : 'Change Photo';
  String get currentPasswordLabel =>
      isMy ? 'လက်ရှိစကားဝှက်' : 'Current Password';
  String get newPasswordLabel => isMy ? 'စကားဝှက်အသစ်' : 'New Password';
  String get confirmPasswordLabel =>
      isMy ? 'စကားဝှက်အသစ် ထပ်မံအတည်ပြုပါ' : 'Confirm New Password';
  String get passwordMismatchError =>
      isMy ? 'စကားဝှက်အသစ်များ တူညီမှုမရှိပါ' : 'Passwords do not match';
  String get passwordMinError => isMy
      ? 'စကားဝှက်သည် အနည်းဆုံး ၈ လုံး ရှိရပါမည်'
      : 'Minimum 8 characters required';
  String get saveChanges =>
      isMy ? 'ပြောင်းလဲမှု သိမ်းဆည်းမည်' : 'Save Changes';
  String get profileUpdatedMsg => isMy
      ? 'သင်၏ ပရိုဖိုင်ကို အောင်မြင်စွာ ပြင်ဆင်ပြီးပါပြီ။'
      : 'Profile updated successfully.';
  String get passwordChangedMsg => isMy
      ? 'စကားဝှက်ကို အောင်မြင်စွာ ပြောင်းလဲပြီးပါပြီ။'
      : 'Password changed successfully.';

  // Walkthrough 4 Steps
  String get skip => isMy ? 'ကျော်မည်' : 'Skip';
  String get next => isMy ? 'ရှေ့ဆက်မည်' : 'Next';
  String get getStarted => isMy ? 'စတင်အသုံးပြုမည်' : 'Get Started';
  List<Map<String, String>> get walkthroughSteps => isMy
      ? const [
          {
            'title': 'GPS နှင့် Selfie ဖြင့် ရုံးတက်/ဆင်း မှတ်တမ်းသွင်းခြင်း',
            'body':
                'ရုံးသတ်မှတ်နယ်မြေအတွင်း ရောက်ရှိချိန်တွင် Front Camera Selfie ရိုက်ကူး၍ တိကျစွာ Check-In / Check-Out ပြုလုပ်နိုင်ပါသည်။ Fake GPS အသုံးပြုခြင်းကို အလိုအလျောက် တားမြစ်ပေးပါသည်။',
          },
          {
            'title': 'ခွင့်၊ အချိန်ပို (OT) နှင့် မေ့လျော့မှု ပြင်ဆင်ခြင်း',
            'body':
                'နှစ်စဉ်ခွင့်လက်ကျန်များကို တိုက်ရိုက်ကြည့်ရှုပြီး ခွင့်တိုင်ကြားခြင်း၊ OT တောင်းခံခြင်း နှင့် ရုံးတက်/ဆင်း နှိပ်ရန်မေ့လျော့သည့်အခါ ပြင်ဆင်တောင်းဆိုခြင်းများကို အက်ပ်မှ တိုက်ရိုက်ပြုလုပ်နိုင်ပါသည်။',
          },
          {
            'title': 'ရုံးကြေညာချက်၊ စည်းကမ်း နှင့် ရုံးပိတ်ရက်များ',
            'body':
                'HR မှ ထုတ်ပြန်သော အရေးကြီးကြေညာချက်များ၊ ရုံးစည်းကမ်းမူဝါဒများ၊ မြန်မာရုံးပိတ်ရက်များ နှင့် လုပ်ဖော်ကိုင်ဖက် ဝန်ထမ်းလမ်းညွှန်ကို တစ်နေရာတည်းတွင် ကြည့်ရှုနိုင်ပါသည်။',
          },
          {
            'title': 'ဖုန်း ၁ လုံး ၊ အကောင့် ၁ ခု စည်းကမ်းချက်',
            'body':
                'သူတစ်ပါးကိုယ်စား ရုံးတက်မှတ်တမ်းသွင်းခြင်းမှ ကာကွယ်ရန် သင်၏အကောင့်သည် ဤဖုန်းတစ်လုံးတည်းနှင့်သာ ချိတ်ဆက်ထားပါသည်။ ဖုန်းအသစ်ပြောင်းပါက HR ထံ Reset Device တောင်းဆိုပါ။',
          },
        ]
      : const [
          {
            'title': 'GPS Geofence & Live Selfie Check-In',
            'body':
                'Check in accurately inside your office radius with live camera selfie verification. Field Work mode lets off-site staff check in, while mock/fake GPS apps are automatically blocked.',
          },
          {
            'title': 'Leave Balances, OT & Missed Punch Fixes',
            'body':
                'Track remaining Casual and Medical leave days in real time, apply for Overtime (OT) hours, and submit missed check-in or check-out adjustments straight to HR.',
          },
          {
            'title': 'Company News, HR Policies & Holidays',
            'body':
                'Stay updated with pinned announcements, browse categorized company rules, check upcoming Myanmar public holidays, and search the coworker directory anytime.',
          },
          {
            'title': 'Strict 1-Device-to-1-Account Lock',
            'body':
                'To stop buddy punching, your GeoPlus account binds exclusively to this phone. If you upgrade or switch phones, ask HR to reset your device binding before signing in again.',
          },
        ];

  // User Guide & FAQ Items
  List<Map<String, String>> get guideFaqs => isMy
      ? const [
          {
            'q': 'GPS တည်နေရာ တိကျမှုမြင့်မားစေရန် မည်သို့ချိန်ညှိရမည်နည်း?',
            'a':
                'ဖုန်း Settings > Location ကို ဖွင့်ထားပြီး High Accuracy (Precise Location) ကို ရွေးချယ်ပါ။ Developer Options ထဲရှိ Mock Location app ကို None ထားပေးရပါမည်။',
          },
          {
            'q': 'ဖုန်းအသစ်ပြောင်းလဲလျှင် မည်သို့လုပ်ဆောင်ရမည်နည်း?',
            'a':
                'GeoPlus သည် ဖုန်း ၁ လုံးလျှင် ဝန်ထမ်း ၁ ဦးသာ ချိတ်ဆက်ခွင့်ပြုပါသည်။ ဖုန်းအသစ်ပြောင်းပါက HR Admin ထံ ဆက်သွယ်၍ "Reset Device" ပြုလုပ်ပေးရန် ပြောကြားပြီးနောက် ဖုန်းအသစ်ဖြင့် ဝင်ရောက်ပါ။',
          },
          {
            'q': 'ရုံးတက်/ဆင်း နှိပ်ရန် မေ့သွားပါက မည်သို့ပြင်ဆင်မည်နည်း?',
            'a':
                'Home မျက်နှာပြင်ရှိ "အဝင်/အထွက် ပြင်ဆင်" (Missed Punch) ခလုတ်ကို နှိပ်၍ နေ့စွဲ၊ မှန်ကန်သောအချိန် နှင့် အကြောင်းပြချက်ကို တင်ပြပါ။ HR အတည်ပြုပြီးပါက မှတ်တမ်းအလိုအလျောက် ပြင်ဆင်ပေးပါမည်။',
          },
          {
            'q': 'ပြင်ပတာဝန် (Field Work) ကို မည်သည့်အချိန်တွင် ဖွင့်သင့်သနည်း?',
            'a':
                'Customer ထံ သွားရောက်တွေ့ဆုံခြင်း (သို့) ရုံးပြင်ပတာဝန်ကျချိန်တွင်သာ Field Work ခလုတ်ကို ဖွင့်၍ Check-In ဝင်ပါ။',
          },
          {
            'q': 'Android အက်ပ်ကို ဗားရှင်းအသစ်သို့ မည်သို့မြှင့်တင်ရမည်နည်း?',
            'a':
                'GeoPlus ကို ဖွင့်တိုင်း ဗားရှင်းအသစ်ကို အလိုအလျောက် စစ်ဆေးပေးပါမည်။ အသိပေးချက် Dialog ပေါ်လာပါက "ယခု အပ်ဒိတ်လုပ်မည်" ကို နှိပ်၍ APK အသစ်ကို တိုက်ရိုက်ဒေါင်းလုဒ်ဆွဲ တပ်ဆင်နိုင်ပါသည်။',
          },
        ]
      : const [
          {
            'q': 'How do I enable High-Accuracy GPS?',
            'a':
                'Open your phone Settings > Location and ensure Precise / High Accuracy mode is enabled. Make sure any Mock Location apps are turned off in Developer Options before checking in.',
          },
          {
            'q': 'What should I do when switching to a new phone?',
            'a':
                'GeoPlus enforces a strict 1-device-per-employee rule. Ask your company HR Administrator to open Web Portal > Employees and click "Reset Device" on your account, then sign in on your new phone.',
          },
          {
            'q': 'How do I fix a forgotten check-in or check-out?',
            'a':
                'Tap "Missed Punch" on the Home screen, choose the date and actual check-in/out times, and submit a reason. Once HR approves it, your official attendance record updates automatically.',
          },
          {
            'q': 'When should I use the Field Work toggle?',
            'a':
                'Enable "Field Work Check-In" only when visiting a client or working off-site outside your assigned branch geofence radius.',
          },
          {
            'q': 'How do I update the Android app to a newer version?',
            'a':
                'GeoPlus checks for updates automatically when opened. When a dialog appears, tap "Update Now" to download and install the newest APK directly.',
          },
        ];

  String get userManualHeader => isMy
      ? 'အသုံးပြုနည်း လမ်းညွှန် အပြည့်အစုံ'
      : 'Complete Employee User Manual';

  List<Map<String, String>> get manualChapters => isMy
      ? const [
          {
            'title': '၁။ အကောင့်ဝင်ခြင်း နှင့် ဖုန်း ၁ လုံး စည်းကမ်း',
            'body':
                'HR မှပေးသော အီးမေးလ်နှင့် စကားဝှက်ဖြင့် ဝင်ရောက်ပါ။ စတင်ဝင်သည့်ဖုန်းနှင့် အကောင့်ကို အလိုအလျောက် ချိတ်ဆက်ပေးမည်ဖြစ်ပြီး ဖုန်းအသစ်ပြောင်းပါက HR ထံ "Reset Device" တောင်းဆိုပါ။',
          },
          {
            'title': '၂။ နေ့စဉ် Check-In / Check-Out (GPS + Selfie)',
            'body':
                'ရုံးသတ်မှတ်မီတာအတွင်း GPS ချိန်ပြီး Front Camera ဖြင့် တိုက်ရိုက် Selfie ရိုက်ကူး၍ Check-In ဝင်ပါ။ အလုပ်ဆင်းချိန်တွင် Check-Out နှိပ်ရန် မမေ့ပါနှင့်။',
          },
          {
            'title': '၃။ ပြင်ပတာဝန် (Field Work Mode)',
            'body':
                'Customer ထံ သွားရောက်ခြင်း (သို့) ရုံးပြင်ပတာဝန်ကျချိန်တွင် "Field Work Check-In" ခလုတ်ကို ဖွင့်ပြီး Check-In ဝင်နိုင်ပါသည်။',
          },
          {
            'title': '၄။ ခွင့်၊ အချိန်ပို (OT) နှင့် မေ့လျော့မှု ပြင်ဆင်ချက်',
            'body':
                'Leaves တက်ဘ်တွင် ခွင့်လက်ကျန်များကို စစ်ဆေး၍ ခွင့်တိုင်နိုင်ပါသည်။ Home မျက်နှာပြင်ရှိ OT နှင့် Missed Punch ခလုတ်များမှလည်း အချိန်ပိုနှင့် မေ့လျော့မှုများ တင်ပြနိုင်ပါသည်။',
          },
          {
            'title': '၅။ ရုံးသတင်း၊ စည်းကမ်း၊ ပိတ်ရက် နှင့် ဝန်ထမ်းကတ်',
            'body':
                'HR ကြေညာချက်များ၊ ရုံးစည်းကမ်းများ၊ မြန်မာရုံးပိတ်ရက်များ၊ လုပ်ဖော်ကိုင်ဖက်ဖုန်းနံပါတ်များ နှင့် ဒစ်ဂျစ်တယ် ID Card ကို Profile နှင့် Home မှတစ်ဆင့် ကြည့်ရှုနိုင်ပါသည်။',
          },
          {
            'title': '၆။ ဗားရှင်းအသစ် In-App Update ပြုလုပ်ခြင်း',
            'body':
                'GeoPlus ဗားရှင်းအသစ်ထွက်တိုင်း အက်ပ်ဖွင့်ချိန်တွင် Update Dialog ပြသပေးပါမည်။ "ယခု အပ်ဒိတ်လုပ်မည်" ကို နှိပ်၍ တိုက်ရိုက်ဒေါင်းလုဒ်ဆွဲ တပ်ဆင်နိုင်ပါသည်။',
          },
        ]
      : const [
          {
            'title': '1. Sign In & 1-Phone Security Rule',
            'body':
                'Log in using the work email and password from your HR team. Your account locks to this physical phone on first login. Ask HR for "Reset Device" if you change phones.',
          },
          {
            'title': '2. Daily Check-In & Check-Out (GPS + Selfie)',
            'body':
                'Make sure GPS is turned on inside your office radius, take a live front-camera selfie, and tap "Check In". Remember to tap "Check Out" at the end of your shift.',
          },
          {
            'title': '3. Off-Site Work (Field Work Toggle)',
            'body':
                'Turn on the "Field Work Check-In" switch only when visiting clients or working away from your assigned office branch.',
          },
          {
            'title': '4. Leave Balances, Overtime & Missed Punch',
            'body':
                'View remaining Casual and Medical leave days and submit Leave requests from the Leaves tab. Use OT and Missed Punch buttons on Home to request overtime or fix forgotten punches.',
          },
          {
            'title': '5. Company News, Rules, Holidays & Digital ID',
            'body':
                'Read pinned announcements, HR policies, Myanmar public holidays, coworker contacts, and your QR Digital Employee ID card anytime in the app.',
          },
          {
            'title': '6. Built-In App Updates',
            'body':
                'When a new GeoPlus Android release is published, the app prompts you automatically at startup—just tap "Update Now" to download and install cleanly.',
          },
        ];

  // In-App Update Dialog
  String get updateRequiredTitle => isMy
      ? 'ဗားရှင်းအသစ် မဖြစ်မနေမြှင့်တင်ရန် လိုအပ်ပါသည်'
      : 'Mandatory App Update Required';
  String get updateAvailableTitle =>
      isMy ? 'GeoPlus ဗားရှင်းအသစ် ထွက်ရှိပါပြီ' : 'New Version Available';
  String get updateMandatoryDesc => isMy
      ? 'သင်အသုံးပြုနေသော ဗားရှင်းမှာ ဟောင်းနွမ်းနေပြီဖြစ်၍ ဆက်လက်အသုံးပြုရန် ဗားရှင်းအသစ်သို့ မြှင့်တင်ပေးပါ။'
      : 'Your current app version is no longer supported. Please update now to continue using GeoPlus securely.';
  String get updateOptionalDesc => isMy
      ? 'စွမ်းဆောင်ရည်ပိုမိုကောင်းမွန်စေရန် နောက်ဆုံးထွက်ဗားရှင်းကို ဒေါင်းလုဒ်လုပ်၍ ထည့်သွင်းနိုင်ပါသည်။'
      : 'A newer version of GeoPlus is ready with improvements and fixes.';
  String get updateWhatsNew => isMy ? 'အသစ်ပါဝင်ချက်များ' : "What's New";
  String get updateNow => isMy ? 'ယခု အပ်ဒိတ်လုပ်မည်' : 'Update Now';
  String get updateLater => isMy ? 'နောက်မှ' : 'Later';
  String get updateDownloading =>
      isMy ? 'APK ဖိုင်ကို ဒေါင်းလုဒ်ဆွဲနေပါသည်...' : 'Downloading update APK...';
  String get updateOpeningInstaller =>
      isMy ? 'Installer ဖွင့်နေပါသည်...' : 'Opening Android installer...';
  String get updateRetry => isMy ? 'ထပ်မံကြိုးစားမည်' : 'Retry Download';

  // Phase 6.1 Parity Strings (Roster Override, Lifecycle, Notifications & Forgot Password)
  String get temporaryBranchBadge =>
      isMy ? 'ယာယီရုံးခွဲ' : 'Temp Branch';
  String get notEmployedTitle =>
      isMy ? 'ရုံးတက်ခွင့် မရှိသေးပါ' : 'Check-In Unavailable';
  String get positionLabel => isMy ? 'ရာထူး' : 'Position';
  String get joinedAtLabel => isMy ? 'အလုပ်စတင်ရက်' : 'Join Date';
  String get employmentTypeLabel =>
      isMy ? 'ဝန်ထမ်းအမျိုးအစား' : 'Employment Type';
  String get notificationsTitle =>
      isMy ? 'အသိပေးချက်များ' : 'Notifications';
  String get markAllRead => isMy ? 'အားလုံးဖတ်ပြီး' : 'Mark All Read';
  String get noNotifications =>
      isMy ? 'အသိပေးချက် အသစ်မရှိသေးပါ။' : 'You are all caught up.';
  String get forgotPasswordLink =>
      isMy ? 'စကားဝှက် မေ့နေပါသလား?' : 'Forgot Password?';
  String get resetPasswordTitle =>
      isMy ? 'စကားဝှက် အသစ်ပြန်သတ်မှတ်ရန်' : 'Reset Password';
  String get resetPasswordStep1Desc => isMy
      ? 'သင်၏အီးမေးလ်သို့ ဂဏန်း ၆ လုံးပါ OTP ကုဒ်ပေးပို့ပေးပါမည်။'
      : 'Enter your work email to receive a 6-digit password reset code.';
  String get sendResetCodeBtn =>
      isMy ? 'OTP ကုဒ်ပို့မည်' : 'Send 6-Digit Code';
  String get resetCodeLabel =>
      isMy ? 'OTP ကုဒ် (ဂဏန်း ၆ လုံး)' : '6-Digit Reset Code';
  String get resetCodeValidation =>
      isMy ? 'ဂဏန်း ၆ လုံး ထည့်သွင်းပါ' : 'Enter the 6-digit code';
  String get resetPasswordBtn =>
      isMy ? 'စကားဝှက် ပြောင်းလဲမည်' : 'Reset Password';
  String get fieldWorkRemarkLabel =>
      isMy ? 'ပြင်ပတာဝန် မှတ်ချက် (ရွေးချယ်)' : 'Field Work Note (Optional)';
  String get fieldWorkRemarkHint => isMy
      ? 'ဥပမာ - Customer တွေ့ဆုံပွဲ (သို့) Site အမည်'
      : 'e.g., Client visit or off-site location';
  String get selfieFlaggedTitle =>
      isMy ? 'HR မှ ယနေ့ Selfie ကို စစ်ဆေးမှတ်သားထားသည်' : 'HR Flagged Check-In Selfie';
  String get flaggedBadge => isMy ? 'စစ်ဆေးရန်' : 'FLAGGED';
  String get pushAlertsLabel =>
      isMy ? 'အသိပေးချက် Alert များ ဖွင့်ထားရန်' : 'Mobile Alert Notifications';
  String get pushAlertsSubtitle => isMy
      ? 'ခွင့်/OT အတည်ပြုချက် နှင့် ရုံးတက်သတိပေးချက်များ လက်ခံရန်'
      : 'Receive leave, OT approvals, and shift reminders';
  String get scanQrCheckInBtn =>
      isMy ? 'ရုံး Kiosk QR ဖတ်၍ Check-In ဝင်မည်' : 'Indoor QR Kiosk Check-In';
  String get scanQrTitle =>
      isMy ? 'ရုံး Reception QR Code ကို Scan ဖတ်ပါ' : 'Scan Office Reception QR';
  String get scanQrHint => isMy
      ? 'ရုံးအဝင် Screen ပေါ်ရှိ စက္ကန့် ၃၀ ပြောင်း QR Code ကို ချိန်ပါ'
      : 'Point camera at the live 30-second QR code on Reception display';
  String get wifiGuardBadge =>
      isMy ? 'ရုံး Wi-Fi စစ်ဆေးမည်' : 'Office Wi-Fi Required';
  String get myPayslipsTitle =>
      isMy ? 'ကျွန်ုပ်၏ လစာစလစ်များ' : 'My Payslips';
  String get noPayslipsYet =>
      isMy ? 'ထုတ်ပြန်ပြီးသော လစာစလစ် မရှိသေးပါ။' : 'No published payslips yet.';
  String get netPayLabel => isMy ? 'အသားတင်လစာ (Net Pay)' : 'Net Pay';
  String get showAmountsLabel => isMy ? 'ငွေပမာဏ ကြည့်မည်' : 'Show Pay';
  String get hideAmountsLabel => isMy ? 'ဝှက်ထားမည်' : 'Hide';
  String get pendingManager =>
      isMy ? 'မန်နေဂျာ စစ်ဆေးနေဆဲ' : 'Pending Manager';
  String get managerApprovalsTitle =>
      isMy ? 'ဌာနဆိုင်ရာ ခွင့်ပြုချက်များ' : 'Team Approvals';
  String get managerApprovalsSubtitle => isMy
      ? 'ဝန်ထမ်းများ၏ ခွင့်/OT နှင့် ရုံးတက်မှု စစ်ဆေးရန်'
      : 'Review leaves, OT, adjustments & team attendance';
  String get approveToHrBtn => isMy ? 'အတည်ပြုမည် (HR သို့)' : 'Approve to HR';
  String get rejectBtn => isMy ? 'ငြင်းပယ်မည်' : 'Reject';
  String get noPendingApprovals => isMy
      ? 'စစ်ဆေးရန် တောင်းဆိုမှု မရှိသေးပါ။'
      : 'No pending team requests to review.';
  String get teamAttendanceTitle =>
      isMy ? 'ယနေ့ အဖွဲ့ဝင်များ ရုံးတက်မှု' : 'Team Attendance Today';
  String get myDocumentsTitle =>
      isMy ? 'ကျွန်ုပ်၏ စာရွက်စာတမ်းများ' : 'My Documents';
  String get noDocumentsYet =>
      isMy ? 'HR မှ ထည့်သွင်းထားသော စာရွက်စာတမ်း မရှိသေးပါ။' : 'No HR documents uploaded yet.';
  String get openDocumentBtn => isMy ? 'ဖွင့်ကြည့်မည်' : 'Open';
  String get calendarViewLabel => isMy ? 'ပြက္ခဒိန်' : 'Calendar';
  String get listViewLabel => isMy ? 'စာရင်း' : 'List';
  String get absentCountLabel => isMy ? 'ပျက်ကွက်' : 'Absent';

  // Phase 6 Global Parity, Error & Overflow-Safe Localization
  String get retryBtn => isMy ? 'ထပ်မံကြိုးစားမည်' : 'Retry';
  String get unexpectedErrorMsg => isMy
      ? 'လုပ်ဆောင်ချက် မအောင်မြင်ပါ။ ထပ်မံကြိုးစားပါ။'
      : 'Something went wrong. Please try again.';
  String get sessionExpiredMsg => isMy
      ? 'အကောင့်ဝင်ရောက်မှု သက်တမ်းကုန်ဆုံးသွားပါပြီ။ ပြန်လည်ဝင်ရောက်ပါ။'
      : 'Your session has expired. Please sign in again.';
  String get subscriptionExpiredBanner => isMy
      ? 'ကုမ္ပဏီ Subscription သက်တမ်းကုန်ဆုံးနေပါသည်။ HR Admin ထံ ဆက်သွယ်ပါ။'
      : 'Company subscription has expired. Please ask your HR Admin to renew.';
  String get inactiveAccountTitle => isMy
      ? 'သင်၏ဝန်ထမ်းအကောင့်ကို ပိတ်ထားပါသည်'
      : 'Account Inactive';
  String get deviceNotBound =>
      isMy ? 'ဖုန်းချိတ်ဆက်မထားသေးပါ' : 'Not bound yet';
  String get howToResolveLabel =>
      isMy ? 'ဖြေရှင်းရန်နည်းလမ်း:' : 'How to resolve:';
  String currentPhoneIdLabel(String id) =>
      isMy ? 'လက်ရှိဖုန်း ID: $id' : 'Current Phone ID: $id';

  // Home / GPS / QR / Offline Queue
  String get offlineQueuedBanner => isMy
      ? 'အင်တာနက်မရှိသဖြင့် Check-In ကို သိမ်းဆည်းထားပါသည်။ လိုင်းမိချိန်တွင် Sync နှိပ်ပါ။'
      : 'Offline check-in queued. Tap Sync when connected.';
  String get syncNowBtn => isMy ? 'Sync လုပ်မည်' : 'Sync Now';
  String get offlineSavedSuccess => isMy
      ? 'အင်တာနက်မရှိသဖြင့် Check-In ကို ဖုန်းထဲသို့ သိမ်းဆည်းပြီးပါပြီ။'
      : 'No internet — Check-in saved offline and will sync when online.';
  String get offlineSyncedSuccess => isMy
      ? 'Offline Check-In ကို အောင်မြင်စွာ Sync လုပ်ပြီးပါပြီ။'
      : 'Offline check-in synced successfully!';
  String get checkedInSuccess => isMy
      ? 'ရုံးတက်မှတ်တမ်း အောင်မြင်စွာ သွင်းပြီးပါပြီ။'
      : 'Checked in successfully!';
  String get qrCheckedInSuccess => isMy
      ? 'QR Kiosk ဖြင့် ရုံးတက်မှတ်တမ်း အောင်မြင်စွာ သွင်းပြီးပါပြီ။'
      : 'Checked in via Office QR Kiosk!';
  String get checkedOutSuccess => isMy
      ? 'ရုံးဆင်းမှတ်တမ်း အောင်မြင်စွာ သွင်းပြီးပါပြီ။'
      : 'Checked out successfully!';
  String get gpsFetchFailedMsg => isMy
      ? 'GPS တည်နေရာ ရယူ၍မရပါ။ GPS ဖွင့်ပြီး ထပ်မံစစ်ဆေးပါ။'
      : 'Failed to retrieve GPS coordinates.';
  String get gpsDisabledError => isMy
      ? 'GPS တည်နေရာ ဝန်ဆောင်မှု ပိတ်ထားပါသည်။ ကျေးဇူးပြု၍ GPS ဖွင့်ပေးပါ။'
      : 'Location services (GPS) are disabled. Please enable GPS to continue.';
  String get gpsDeniedError => isMy
      ? 'တည်နေရာ ခွင့်ပြုချက် မပေးထားပါ။ ကျေးဇူးပြု၍ Location Access ခွင့်ပြုပါ။'
      : 'Location permission was denied. Please grant location access.';
  String get gpsPermanentDeniedError => isMy
      ? 'Location ခွင့်ပြုချက်ကို အမြဲပိတ်ထားပါသည်။ ဖုန်း Settings တွင် ပြန်ဖွင့်ပေးပါ။'
      : 'Location permission is permanently denied. Enable it in device settings.';
  String get outsideRangeBlockedHint => isMy
      ? 'ရုံးနယ်မြေပြင်ပဖြစ်နေ၍ Field Work ဖွင့်ပါ (သို့) QR Kiosk သုံးပါ'
      : 'Move inside office radius, enable Field Work, or scan Kiosk QR.';
  String get qrSelfieTitle =>
      isMy ? 'QR Check-In Selfie ရိုက်မည်လား?' : 'Add Check-In Selfie?';
  String get qrSelfieBody => isMy
      ? 'Kiosk QR ဖြင့် ရုံးတက်ရာတွင် မျက်နှာဓာတ်ပုံ Selfie တွဲတင်လိုပါသလား (သို့) ကျော်သွားမည်လား?'
      : 'Take a quick selfie for HR verification, or skip to check in immediately.';
  String get takeSelfieBtn => isMy ? 'Selfie ရိုက်မည်' : 'Take Selfie';
  String get skipAndCheckInBtn =>
      isMy ? 'ကျော်၍ Check-In ဝင်မည်' : 'Skip & Check In';
  String get qrScannerErrorMsg => isMy
      ? 'ကင်မရာ ဖွင့်၍မရပါ — QR ဖတ်ရန် ကင်မရာခွင့်ပြုချက် ဖွင့်ပေးပါ။'
      : 'Camera access failed. Enable camera permission to scan the kiosk QR.';

  // Attendance Calendar & Day Detail
  List<String> get shortWeekdayHeaders => isMy
      ? const ['လာ', 'ဂါ', 'ဟူး', 'တေး', 'ကြာ', 'နေ', 'နွေ']
      : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  String get legendPresent => isMy ? 'P တက်' : 'P Present';
  String get legendLate => isMy ? 'L နောက်ကျ' : 'L Late';
  String get legendHalfDay => isMy ? 'H½ တစ်ဝက်' : 'H½ Half';
  String get legendAbsent => isMy ? 'A ပျက်' : 'A Absent';
  String get legendLeave => isMy ? 'LV ခွင့်' : 'LV Leave';
  String get legendHoliday => isMy ? 'H ပိတ်ရက်' : 'H Holiday';
  String get legendOff => isMy ? 'OFF နားရက်' : 'OFF';
  String get workTimeLabel => isMy ? 'အလုပ်ချိန်' : 'Work Time';
  String get fieldWorkNoteLabel =>
      isMy ? 'ပြင်ပတာဝန် မှတ်ချက်' : 'Field Work Note';
  String get auditNoteLabel => isMy ? 'HR မှတ်ချက်' : 'HR Audit Note';
  String get viewSelfieBtn => isMy ? 'Selfie ဓာတ်ပုံကြည့်ရန်' : 'View Selfie';
  String get leaveDayPrefix => isMy ? 'ခွင့်' : 'Leave';
  String get holidayLabel => isMy ? 'ရုံးပိတ်ရက်' : 'Holiday';
  String get offDayLabel => isMy ? 'နားရက် / ပိတ်ရက်' : 'Off Day / Weekend';
  String get notEmployedLabel =>
      isMy ? 'အလုပ်စတင်ခြင်းမရှိသေး' : 'Not Employed';
  String get upcomingLabel => isMy ? 'လာမည့်ရက်' : 'Upcoming';
  String get absentDayDesc => isMy
      ? 'ဤအလုပ်လုပ်ရက်တွင် Check-In မှတ်တမ်း မရှိပါ။'
      : 'No check-in recorded for this working day.';
  String get offDayDesc => isMy
      ? 'သတ်မှတ်ထားသော အလုပ်နားရက် ဖြစ်ပါသည်။'
      : 'Scheduled rest day / weekend.';
  String get leaveDayDesc =>
      isMy ? 'အတည်ပြုပြီးသော ခွင့်ရက်ဖြစ်ပါသည်။' : 'Approved leave day.';
  String get noAttendanceForDay => isMy
      ? 'ဤနေ့အတွက် ရုံးတက်မှတ်တမ်း မရှိသေးပါ။'
      : 'No attendance punch for this date.';

  // Leave, OT, Adjustment, Payslip, Documents
  String unpaidDaysUsedText(int days) =>
      isMy ? 'လစာမဲ့ခွင့် $days ရက်' : '$days unpaid d used';
  String get unpaidTag => isMy ? 'လစာမဲ့' : 'Unpaid';
  String get endDateBeforeStartError => isMy
      ? 'ပြီးဆုံးရက်သည် စတင်ရက်ထက် နောက်ကျရပါမည်။'
      : 'End date must be on or after start date.';
  String get rejectionNoteLabel =>
      isMy ? 'ငြင်းပယ်ရခြင်း မှတ်ချက်' : 'Rejection Note';
  String get selectAtLeastOneTimeError => isMy
      ? 'အဝင် (သို့) အထွက် အချိန်အနည်းဆုံးတစ်ခု ရွေးချယ်ပါ။'
      : 'Select Check-In and/or Check-Out time to adjust.';
  String get includeCheckInToggle =>
      isMy ? 'ရုံးတက်ချိန် ပြင်ဆင်မည်' : 'Adjust Check-In Time';
  String get includeCheckOutToggle =>
      isMy ? 'ရုံးဆင်းချိန် ပြင်ဆင်မည်' : 'Adjust Check-Out Time';
  String get grossPayLabel =>
      isMy ? 'စုစုပေါင်းလစာ (Gross)' : 'Gross Pay';
  String get baseAndAllowancesLabel =>
      isMy ? 'အခြေခံလစာ + ထောက်ပံ့ကြေး' : 'Base + Allowances';
  String otAndBonusLabel(double hours) => isMy
      ? 'အချိန်ပို (${hours}h) + ဘောနပ်စ်'
      : 'Overtime (${hours}h) + Bonus';
  String get ssbDeductionLabel =>
      isMy ? 'လူမှုဖူလုံရေး (SSB)' : 'SSB Deduction';
  String get taxDeductionLabel =>
      isMy ? 'ဝင်ငွေခွန် (Income Tax)' : 'Income Tax';
  String get lateDeductionLabel =>
      isMy ? 'နောက်ကျဖြတ်တောက်ငွေ' : 'Late Deduction';
  String get absentDeductionLabel =>
      isMy ? 'ပျက်ကွက်ဖြတ်တောက်ငွေ' : 'Absent Deduction';
  String get otherDeductionLabel =>
      isMy ? 'အခြားဖြတ်တောက်ငွေ' : 'Other Deductions';
  String get totalDeductionsLabel =>
      isMy ? 'စုစုပေါင်း ဖြတ်တောက်ငွေ' : 'Total Deductions';
  String get printPayslipBtn =>
      isMy ? 'စလစ်ဖွင့် / Print ထုတ်ရန်' : 'Printable Payslip';
  String get expiresPrefix => isMy ? 'သက်တမ်းကုန်:' : 'Expires:';
  String get unableToOpenFileMsg => isMy
      ? 'ဖိုင်ကို ဖွင့်၍မရပါ။ နောက်တစ်ကြိမ် ထပ်စမ်းကြည့်ပါ။'
      : 'Unable to open file on this device.';
  String categoryLabel(String cat) {
    if (!isMy) return cat;
    switch (cat) {
      case '':
        return all;
      case 'General':
        return 'အထွေထွေ';
      case 'Attendance':
        return 'ရုံးတက်မှု';
      case 'Leave':
        return 'ခွင့်';
      case 'Code of Conduct':
        return 'ကျင့်ဝတ်စည်းကမ်း';
      default:
        return cat;
    }
  }

  // Manager Portal & App Update Check
  String get managerTabLeaves => isMy ? 'ခွင့်များ' : 'Leaves';
  String get managerTabOvertime => isMy ? 'အချိန်ပို' : 'Overtime';
  String get managerTabAdjustments => isMy ? 'မေ့လျော့မှု' : 'Missed Punch';
  String get managerTabTeamToday => isMy ? 'ယနေ့အဖွဲ့' : 'Team Today';
  String get statTeamLabel => isMy ? 'အဖွဲ့ဝင်' : 'Team';
  String get statPendingLabel => isMy ? 'စောင့်ဆိုင်း' : 'Pending';
  String get approveFinalBtn =>
      isMy ? 'အပြီးသတ် အတည်ပြုမည်' : 'Approve Final';
  String get companyWideScopeLabel =>
      isMy ? 'ကုမ္ပဏီတစ်ခုလုံး (HR/Admin)' : 'Company-Wide (Admin)';
  String get managedDeptsPrefix =>
      isMy ? 'စီမံခန့်ခွဲသည့် ဌာန:' : 'Managed Depts:';
  String get optionalNoteHint =>
      isMy ? 'ဝန်ထမ်းအတွက် မှတ်ချက် (ရွေးချယ်)...' : 'Optional note for employee...';
  String approvedRequestSnack(bool isAdmin) => isAdmin
      ? (isMy ? 'တောင်းဆိုမှုကို အပြီးသတ် အတည်ပြုပြီးပါပြီ။' : 'Request finally approved.')
      : (isMy ? 'အတည်ပြုပြီး HR ထံ ဆက်လက်ပေးပို့ပြီးပါပြီ။' : 'Approved and forwarded to HR.');
  String get rejectedRequestSnack =>
      isMy ? 'တောင်းဆိုမှုကို ငြင်းပယ်လိုက်ပါသည်။' : 'Request rejected.';
  String get noTeamCheckInsToday =>
      isMy ? 'ရုံးတက်မှတ်တမ်း မရှိသေးပါ။' : 'No team check-ins recorded for this date.';
  String get checkForUpdatesTitle =>
      isMy ? 'အက်ပ်ဗားရှင်း စစ်ဆေးရန်' : 'Check for App Updates';
  String get upToDateMsg =>
      isMy ? 'နောက်ဆုံးထွက် ဗားရှင်းကို အသုံးပြုနေပါသည်။' : 'You are running the latest version.';
  String get editBtn => isMy ? 'ပြင်ဆင်မည်' : 'Edit';
  String get deleteBtn => isMy ? 'ပယ်ဖျက်မည်' : 'Cancel';
  String get updateLeaveTitle =>
      isMy ? 'ခွင့်တိုင်ကြားလွှာ ပြင်ဆင်ရန်' : 'Edit Leave Request';
  String get cancelLeaveConfirmTitle =>
      isMy ? 'ခွင့်တောင်းဆိုမှု ပယ်ဖျက်မည်လား?' : 'Cancel Leave Request?';
  String get cancelLeaveConfirmBody => isMy
      ? 'စောင့်ဆိုင်းဆဲ ခွင့်တောင်းဆိုမှုကို အပြီးတိုင် ဖျက်သိမ်းပါမည်။'
      : 'This pending leave request will be permanently removed.';
}
