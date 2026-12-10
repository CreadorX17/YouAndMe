// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'YouAndMe';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get confirm => 'Confirm';

  @override
  String get undo => 'Undo';

  @override
  String get continueLabel => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get close => 'Close';

  @override
  String get yes => 'Yes';

  @override
  String get none => 'None';

  @override
  String missingField(String field) {
    return 'Missing: $field';
  }

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get navHome => 'Home';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navTrain => 'Train';

  @override
  String get navMore => 'More';

  @override
  String get navSectionMain => 'Main';

  @override
  String get navSectionModules => 'Modules';

  @override
  String get navSectionAccount => 'Account';

  @override
  String get pointsName => 'Good puppy points';

  @override
  String get pointsAbbr => 'GPP';

  @override
  String ptsPlus(int n, String unit) {
    return '+$n $unit';
  }

  @override
  String ptsMinus(int n, String unit) {
    return '−$n $unit';
  }

  @override
  String ptsAmount(int n, String unit) {
    return '$n $unit';
  }

  @override
  String semPoints(String n, String name) {
    return '$n $name';
  }

  @override
  String get roleHandler => 'Handler';

  @override
  String get rolePet => 'Pup';

  @override
  String get roleSwitch => 'Switch';

  @override
  String get roleOther => 'Other';

  @override
  String get errPausedRed =>
      'The dynamic is on red pause. Take care of each other first.';

  @override
  String get errPausedYellow =>
      'The dynamic is on yellow pause. Talk before continuing.';

  @override
  String get errInsufficient => 'Not enough points.';

  @override
  String get errNotAllowed => 'Only the handler can do this.';

  @override
  String get trafficLight => 'Traffic light';

  @override
  String get lightGreen => 'Green · all good';

  @override
  String get lightYellow => 'Yellow · let us slow down';

  @override
  String get lightRed => 'Red · stop everything';

  @override
  String get lightYellowDesc => 'Corrections and deductions are paused.';

  @override
  String get lightRedDesc =>
      'Tasks, redeems and training are paused. Care comes first.';

  @override
  String pauseBannerYellow(String name) {
    return 'Yellow pause by $name';
  }

  @override
  String pauseBannerRed(String name) {
    return 'Red pause by $name';
  }

  @override
  String get resume => 'Resume';

  @override
  String get resumeConfirmTitle => 'Resume?';

  @override
  String get resumeConfirmBody =>
      'Resume only if you are both okay and have talked about it.';

  @override
  String get safetyNote =>
      'The in-app safeword does not replace the one you agree on for when there is no phone at hand.';

  @override
  String get safewordRed => 'Red safeword';

  @override
  String get safewordYellow => 'Yellow safeword';

  @override
  String get safewordRedDefault => 'Red';

  @override
  String get safewordYellowDefault => 'Yellow';

  @override
  String get setupTitle => 'Welcome to YouAndMe';

  @override
  String get setupSubtitle =>
      'A private space for your dynamic. First, tell us about you.';

  @override
  String get setupDynamicName => 'Name of your dynamic';

  @override
  String get setupDynamicHelp =>
      'A name for your shared space, for example \"Our pack\".';

  @override
  String get setupDynamicDefault => 'Our dynamic';

  @override
  String get setupYou => 'You';

  @override
  String get setupPartner => 'Your partner';

  @override
  String get setupName => 'Name';

  @override
  String get setupRole => 'Role';

  @override
  String get setupStart => 'Get started';

  @override
  String get setupLanguage => 'Language';

  @override
  String get setupPrivacy =>
      'You can set a PIN in Settings. For adults (18+) only.';

  @override
  String get rewardFavTreat => 'Favorite treat';

  @override
  String get rewardCuddle => 'Cuddles and scratches (10 min)';

  @override
  String get rewardMovie => 'Pick the movie';

  @override
  String get rewardPlayTime => 'Extra playtime';

  @override
  String get rewardDinner => 'Pick dinner';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeDynamicFallback => 'Our dynamic';

  @override
  String get homeRituals => 'Today’s mandatory tasks';

  @override
  String homeStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n day streak',
      one: '1 day streak',
    );
    return '$_temp0';
  }

  @override
  String homeLevel(int n) {
    return 'Level $n';
  }

  @override
  String homeXp(int xp, int total) {
    return '$xp / $total XP to next level';
  }

  @override
  String get homeForToday => 'For today';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeNothingToday => 'No tasks for today.';

  @override
  String homePendingReviews(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n to review',
      one: '1 to review',
    );
    return '$_temp0';
  }

  @override
  String homeProposals(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n proposals',
      one: '1 proposal',
    );
    return '$_temp0';
  }

  @override
  String get homeNoPets => 'Nobody has the pet role yet.';

  @override
  String homeBalanceOf(String name) {
    return '$name’s balance';
  }

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get tabToday => 'Today';

  @override
  String get tabAll => 'All';

  @override
  String get tabReview => 'Review';

  @override
  String get sectionMandatory => 'Mandatory';

  @override
  String get sectionExtra => 'Extras (optional)';

  @override
  String tagMandatoryPenalty(int n) {
    return 'Mandatory · −$n if missed';
  }

  @override
  String get tagMandatory => 'Mandatory';

  @override
  String get tagExtraBonus => 'Extra · bonus';

  @override
  String get tagProposed => 'Proposal';

  @override
  String get markDone => 'Mark as done';

  @override
  String get taskDoneToast => 'Done!';

  @override
  String get taskPendingApproval => 'Sent: awaiting review';

  @override
  String get taskMissed => 'Missed';

  @override
  String get newTask => 'New task';

  @override
  String get proposeTask => 'Propose a task';

  @override
  String get editTask => 'Edit task';

  @override
  String get taskTitleField => 'Title';

  @override
  String get taskDescriptionField => 'Description';

  @override
  String get taskCategory => 'Category';

  @override
  String get taskAssignee => 'Assigned to';

  @override
  String get taskKind => 'Task type';

  @override
  String get kindMandatory => 'Mandatory';

  @override
  String get kindExtra => 'Extra (optional)';

  @override
  String get taskRepeat => 'Repeat';

  @override
  String get taskImage => 'Image';

  @override
  String get imageFromGallery => 'Gallery';

  @override
  String get imageFromCamera => 'Camera';

  @override
  String get imageRemove => 'Remove image';

  @override
  String get imageLoadError => 'The image could not load. Tap to retry.';

  @override
  String imageViewLabel(String title) {
    return 'Image of $title';
  }

  @override
  String get imageUploading => 'Uploading image…';

  @override
  String get imageErrorTooBig =>
      'The image is larger than 3 MB. Pick a smaller one.';

  @override
  String get imageErrorOffline =>
      'The image could not be uploaded. Check your connection and edit the task again; everything else was saved.';

  @override
  String get imageErrorDenied =>
      'You are not allowed to upload images in this dynamic.';

  @override
  String get imagePickError =>
      'That image could not be opened. Try another one.';

  @override
  String get repOnce => 'Once';

  @override
  String get repDaily => 'Daily';

  @override
  String get repWeekly => 'Weekly';

  @override
  String get repMonthly => 'Monthly';

  @override
  String get taskMonthDay => 'Day of the month';

  @override
  String get taskDueDay => 'Date';

  @override
  String get taskWeekdays => 'Days';

  @override
  String get taskPointsField => 'Points when done (bonus if extra)';

  @override
  String get taskPenaltyField => 'If missed (mandatory only)';

  @override
  String get taskRequiresApproval => 'Requires approval';

  @override
  String get taskRequiresApprovalHint =>
      'The handler reviews before awarding points';

  @override
  String get taskPenaltyNote =>
      'Shown before the task is accepted. Never applied while the light is yellow or red.';

  @override
  String get taskProposeNote =>
      'Your proposal goes to the handler, who sets the points and deduction.';

  @override
  String get taskSaved => 'Task saved';

  @override
  String get taskProposedToast => 'Proposal sent';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get approve => 'Approve';

  @override
  String get requestRedo => 'Ask to redo';

  @override
  String get forgive => 'Forgive';

  @override
  String proposalFrom(String name) {
    return 'Proposal from $name';
  }

  @override
  String reviewFrom(String name) {
    return '$name sent this task';
  }

  @override
  String get tabProposals => 'Proposals';

  @override
  String get tasksEmptyHint =>
      'No tasks yet. The handler can create the first one.';

  @override
  String get tasksEmptyPet => 'No tasks yet. You can propose one.';

  @override
  String get recentMissed => 'Recent deductions';

  @override
  String get catRoutine => 'Routine';

  @override
  String get catTraining => 'Training';

  @override
  String get catObedience => 'Obedience';

  @override
  String get catCare => 'Care';

  @override
  String get catPlay => 'Play';

  @override
  String get catSocial => 'Social';

  @override
  String get catWellbeing => 'Wellbeing';

  @override
  String get catCommunication => 'Communication';

  @override
  String get catOther => 'Other';

  @override
  String get wd1 => 'M';

  @override
  String get wd2 => 'T';

  @override
  String get wd3 => 'W';

  @override
  String get wd4 => 'T';

  @override
  String get wd5 => 'F';

  @override
  String get wd6 => 'S';

  @override
  String get wd7 => 'S';

  @override
  String get trainTitle => 'Training';

  @override
  String get newCommand => 'New command';

  @override
  String get cmdName => 'Name';

  @override
  String get cmdCue => 'Cue or word';

  @override
  String get cmdPoints => 'Points per success';

  @override
  String get cmdCategory => 'Category';

  @override
  String get resultFail => 'Failed';

  @override
  String get resultPartial => 'Partly';

  @override
  String get resultSuccess => 'Nailed it!';

  @override
  String get mastery0 => 'New';

  @override
  String get mastery1 => 'Learner';

  @override
  String get mastery2 => 'In progress';

  @override
  String get mastery3 => 'Competent';

  @override
  String get mastery4 => 'Expert';

  @override
  String get trainLogged => 'Attempt logged';

  @override
  String get trainEmpty =>
      'No commands yet. The handler can add the first one.';

  @override
  String get trainNoPets => 'Add someone with the pet role first.';

  @override
  String get cmdCatBasic => 'Basic';

  @override
  String get cmdCatObedience => 'Obedience';

  @override
  String get cmdCatTricks => 'Tricks';

  @override
  String get cmdCatProtocol => 'Protocol';

  @override
  String get cmdCatPlay => 'Play';

  @override
  String get cmdCatHome => 'Home';

  @override
  String lastAttempts(int n) {
    return 'Recent attempts: $n';
  }

  @override
  String get rewardsTitle => 'Rewards';

  @override
  String get tabRewards => 'Rewards';

  @override
  String get tabLedger => 'Ledger';

  @override
  String get redeem => 'Redeem';

  @override
  String redeemedToast(String title) {
    return 'Redeemed: $title';
  }

  @override
  String missingPoints(int n) {
    return '$n short';
  }

  @override
  String get newReward => 'New reward';

  @override
  String get rewardTitleField => 'Reward';

  @override
  String get rewardCostField => 'Cost';

  @override
  String get ledgerEmpty => 'No activity yet.';

  @override
  String get rewardsEmpty => 'No rewards yet. The handler can create them.';

  @override
  String get kindTask => 'Task';

  @override
  String get kindExtraLedger => 'Extra';

  @override
  String get kindTraining => 'Training';

  @override
  String get kindPenalty => 'Deduction';

  @override
  String get kindRedeem => 'Redeem';

  @override
  String get kindManual => 'Adjustment';

  @override
  String get adjustPoints => 'Adjust points';

  @override
  String get adjustAction => 'Action';

  @override
  String get adjustAdd => 'Add points';

  @override
  String get adjustRemove => 'Remove points';

  @override
  String get adjustAmount => 'Amount';

  @override
  String get adjustReason => 'Reason (optional)';

  @override
  String get summaryTitle => 'Summary';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodAll => 'All';

  @override
  String get kpiBalance => 'Balance';

  @override
  String get kpiEarned => 'Earned';

  @override
  String get kpiPenalized => 'Deducted';

  @override
  String get kpiExtras => 'Extras';

  @override
  String kpiExtrasValue(int done, int offered) {
    return '$done of $offered';
  }

  @override
  String get chartBalance => 'Balance over time';

  @override
  String get chartCompliance => 'Mandatory completion';

  @override
  String get chartCategories => 'Where points come from';

  @override
  String get chartMoodCalendar => 'Mood calendar';

  @override
  String get moodNoCheckin => 'No check-in';

  @override
  String moodDayLabel(String day, String mood) {
    return '$day: $mood';
  }

  @override
  String get chartObligExtras => 'Mandatory and extras';

  @override
  String get chartTopCommands => 'Commands';

  @override
  String semBalanceChart(String name, int from, int to) {
    return 'Line chart: $name’s balance from $from to $to points';
  }

  @override
  String get semBarsChart => 'Bars: percentage of mandatory tasks done per day';

  @override
  String get semDonutChart => 'Donut: points share by category';

  @override
  String get summaryNoData => 'Not enough data yet.';

  @override
  String doneOfTotal(int done, int total) {
    return '$done of $total';
  }

  @override
  String summaryWho(String name) {
    return '$name’s summary';
  }

  @override
  String get settingsTitle => 'Settings and safety';

  @override
  String get language => 'Language';

  @override
  String get langSystem => 'Device';

  @override
  String get langEs => 'Español';

  @override
  String get langEn => 'English';

  @override
  String get appearance => 'Appearance';

  @override
  String get paletteTitle => 'Palette (changes buttons, stars and charts)';

  @override
  String get palette_lavender => 'Lavender';

  @override
  String get palette_rose => 'Rose';

  @override
  String get palette_mint => 'Mint';

  @override
  String get palette_peach => 'Peach';

  @override
  String get palette_sky => 'Sky';

  @override
  String get palette_butter => 'Butter';

  @override
  String get themeMode => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get security => 'Privacy';

  @override
  String get biometricTitle => 'Ask for fingerprint or face on open';

  @override
  String get biometricHint => 'Also when you come back to the app.';

  @override
  String get biometricReason => 'Unlock YouAndMe';

  @override
  String get biometricButton => 'Use fingerprint or face';

  @override
  String get biometricNotSet =>
      'First add a fingerprint or face in your phone settings.';

  @override
  String get lockTitle => 'YouAndMe is locked';

  @override
  String get keysTitle => 'Verify keys';

  @override
  String get keysTileHint => 'Check that photos go to your partner\'s phone.';

  @override
  String get keysHint =>
      'With both phones together, compare: the “This phone” code on one must match the one the other shows for it.';

  @override
  String get keysThisPhone => 'This phone';

  @override
  String get keysMyOther => 'Another device of yours';

  @override
  String keysOf(String name) {
    return '$name\'s device';
  }

  @override
  String get keysNone =>
      'No other devices yet. Your partner needs to open the linked app.';

  @override
  String get keysVerified => 'Verified';

  @override
  String get keysUnverified => 'Not verified';

  @override
  String get keysMatch => 'The code matches';

  @override
  String get keysUnverify => 'Remove verification';

  @override
  String get keysRemoveDevice => 'I no longer use it';

  @override
  String get keysWarning =>
      'Careful: this photo will also go to an unverified device. Check Settings → Verify keys.';

  @override
  String get checkinMine => 'Mine';

  @override
  String get checkinSharedNote => 'Your handler can see your check-ins.';

  @override
  String checkinSubEmpty(String name) {
    return '$name has not checked in yet.';
  }

  @override
  String homeSubMood(String name) {
    return 'How $name is doing';
  }

  @override
  String get homeSeeCheckins => 'See check-ins';

  @override
  String get homeSeeStats => 'See stats';

  @override
  String get widgetTasks => 'Tasks';

  @override
  String get widgetNext => 'Up next';

  @override
  String get widgetCheckin => 'How are you?';

  @override
  String get widgetPoints => 'Points';

  @override
  String get widgetReward => 'Reward';

  @override
  String get widgetSubMood => 'Your sub';

  @override
  String get widgetReview => 'To review';

  @override
  String get widgetProgress => 'Progress';

  @override
  String get widgetCountdown => 'Countdown';

  @override
  String get widgetOpen => 'Open YouAndMe';

  @override
  String get widgetStale => 'Open the app to see today';

  @override
  String widgetPending(int n) {
    return 'Pending: $n';
  }

  @override
  String get widgetAllDone => 'All done';

  @override
  String get widgetNoTasks => 'No tasks';

  @override
  String widgetUntil(String time) {
    return 'Until $time';
  }

  @override
  String get widgetNoDeadline => 'No deadline';

  @override
  String get widgetLate => 'Past the deadline';

  @override
  String get widgetNoRewards => 'No rewards yet';

  @override
  String get widgetRewardReady => 'Ready to redeem';

  @override
  String get widgetHandlerOnly => 'For the handler only';

  @override
  String get widgetNoCheckin => 'No check-ins yet';

  @override
  String get widgetNoEvents => 'Nothing on the calendar';

  @override
  String get widgetToday => 'Today';

  @override
  String get widgetTomorrow => 'Tomorrow';

  @override
  String get widgetInDays => 'In %d days';

  @override
  String get widgetDetailsTitle => 'Show names and notes';

  @override
  String get widgetDetailsHint => 'Visible without unlocking the app.';

  @override
  String get widgetSampleTask1 => 'Make breakfast';

  @override
  String get widgetSampleTask2 => 'Read for 20 minutes';

  @override
  String get widgetSampleTask3 => 'Drink water';

  @override
  String get widgetSampleReward => 'Movie night';

  @override
  String get widgetSampleScene => 'Special dinner';

  @override
  String get widgetTask => 'Task';

  @override
  String widgetMore(int n) {
    return '+$n more';
  }

  @override
  String widgetToLevel(int n, int level) {
    return '$n to level $level';
  }

  @override
  String widgetEarnedToday(int n) {
    return '+$n today';
  }

  @override
  String get widgetMood1 => 'Very bad';

  @override
  String get widgetMood2 => 'Bad';

  @override
  String get widgetMood3 => 'So-so';

  @override
  String get widgetMood4 => 'Good';

  @override
  String get widgetMood5 => 'Very good';

  @override
  String get widgetMonths => 'JAN,FEB,MAR,APR,MAY,JUN,JUL,AUG,SEP,OCT,NOV,DEC';

  @override
  String get widgetsTitle => 'Widgets';

  @override
  String widgetAdd(String name) {
    return 'Add $name';
  }

  @override
  String get widgetAddByHand =>
      'You can also long-press your home screen → Widgets → YouAndMe.';

  @override
  String get pinTitle => 'PIN lock';

  @override
  String get pinOn => 'On';

  @override
  String get pinOff => 'Off';

  @override
  String get pinSetTitle => 'Choose a PIN of 4 to 6 digits';

  @override
  String get pinEnter => 'Enter your PIN';

  @override
  String get pinWrong => 'Wrong PIN';

  @override
  String get pinRemove => 'Remove PIN';

  @override
  String get unlock => 'Unlock';

  @override
  String get vocabulary => 'Your own words';

  @override
  String get vocabularyHint => 'Rename things to the words you use.';

  @override
  String get dynamicNameLabel => 'Dynamic name';

  @override
  String get handlerLabel => 'Name of the guiding role';

  @override
  String get petLabel => 'Name of the pet role';

  @override
  String get pointsLabel => 'Name of the currency';

  @override
  String get data => 'Data';

  @override
  String get exportData => 'Copy backup';

  @override
  String get exportHint =>
      'Copied without your PIN. Keep it somewhere private.';

  @override
  String get activeProfile => 'Active profile';

  @override
  String showingPet(String name) {
    return 'Showing $name';
  }

  @override
  String get moreTitle => 'More';

  @override
  String get moreSubtitle => 'Everything for your dynamic';

  @override
  String get modSummary => 'Summary and charts';

  @override
  String get modRewards => 'Rewards';

  @override
  String get modSettings => 'Settings and safety';

  @override
  String get modRules => 'Protocols and contract';

  @override
  String get modConsent => 'Consent';

  @override
  String get modScenes => 'Scenes';

  @override
  String get modDiary => 'Diary';

  @override
  String get modCheckin => 'Check-in';

  @override
  String get modGear => 'Gear';

  @override
  String get modCalendar => 'Calendar';

  @override
  String get modChat => 'Chat and long distance';

  @override
  String get modDynamic => 'Our dynamic';

  @override
  String get modProfile => 'Pet profile';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonBody => 'This section arrives in a later phase.';

  @override
  String get profilesTitle => 'People & profiles';

  @override
  String get addPerson => 'Add person';

  @override
  String get editPerson => 'Edit person';

  @override
  String get personName => 'Name';

  @override
  String get personEmoji => 'Emoji';

  @override
  String get personRole => 'Role';

  @override
  String get personPetName => 'Role name (e.g. Rex)';

  @override
  String get personSpecies => 'Species (puppy, kitten, bunny, pony…)';

  @override
  String get personPronouns => 'Pronouns';

  @override
  String get personAddress => 'How they like to be called';

  @override
  String get personTraits => 'Personality';

  @override
  String get personTreats => 'Likes & rewards';

  @override
  String get personAftercare => 'Aftercare needs';

  @override
  String get personNotes => 'Notes';

  @override
  String get commaHint => 'Comma separated';

  @override
  String get removePersonTitle => 'Remove this person?';

  @override
  String get removePersonBody =>
      'Their points and history will be deleted too. This cannot be undone.';

  @override
  String get needOnePerson => 'At least one person must remain.';

  @override
  String get diaryTitle => 'Journal';

  @override
  String get newEntry => 'New note';

  @override
  String get editEntry => 'Edit note';

  @override
  String get entryTitleField => 'Title';

  @override
  String get entryTextField => 'What do you want to remember';

  @override
  String get entrySharedSwitch => 'Share with the others';

  @override
  String get entrySharedHint => 'Otherwise only you can see it.';

  @override
  String get tagPrivate => 'Private';

  @override
  String get tagShared => 'Shared';

  @override
  String get diaryEmpty => 'No notes yet.';

  @override
  String get deleteEntryTitle => 'Delete this note?';

  @override
  String deleteItemTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteItemBody => 'This cannot be undone.';

  @override
  String get deleteThisTitle => 'Delete this?';

  @override
  String get checkinTitle => 'Check-in';

  @override
  String get checkinNew => 'How are you today?';

  @override
  String get moodLabel => 'Mood';

  @override
  String get energyLabel => 'Energy';

  @override
  String get headspaceLabel => 'How you feel inside';

  @override
  String get needsLabel => 'What you need';

  @override
  String get noteLabel => 'Anything else';

  @override
  String get hsCalm => 'Calm';

  @override
  String get hsPlayful => 'Playful';

  @override
  String get hsLow => 'Low';

  @override
  String get hsDeep => 'Deep in role';

  @override
  String get needCuddles => 'Cuddles';

  @override
  String get needSpace => 'Space';

  @override
  String get needTalk => 'Talk';

  @override
  String get needFood => 'Something to eat';

  @override
  String get needRest => 'Rest';

  @override
  String get checkinEmpty => 'No check-ins yet.';

  @override
  String get checkinSaved => 'Check-in saved';

  @override
  String get checkinHistory => 'History';

  @override
  String get lowMoodNote =>
      'If you\'re not okay today, you can set the traffic light to yellow or red.';

  @override
  String get consentTitle => 'Consent';

  @override
  String get consentIntro =>
      'Everyone answers for themselves. A “no” is always respected and can be changed any time.';

  @override
  String get consentNo => 'No';

  @override
  String get consentMaybe => 'Maybe';

  @override
  String get consentYes => 'Yes';

  @override
  String get consentAddItem => 'Add topic';

  @override
  String get consentItemField => 'Topic or practice';

  @override
  String get consentEmpty =>
      'No topics yet. Add the ones you want to talk about.';

  @override
  String get consentSuggest => 'Add basic ideas';

  @override
  String get consentStatusYes => 'Everyone: yes';

  @override
  String get consentStatusMaybe => 'There\'s a “maybe”: talk about it';

  @override
  String get consentStatusNo => 'There\'s a “no”: don\'t do it';

  @override
  String get consentStatusPending => 'Waiting for answers';

  @override
  String get sugCollar => 'Collar';

  @override
  String get sugLeash => 'Leash';

  @override
  String get sugPetNames => 'Pet names';

  @override
  String get sugCrawling => 'Moving on all fours';

  @override
  String get sugHeadspace => 'Going into pet headspace';

  @override
  String get sugPhotos => 'Photos or video (just for you two)';

  @override
  String get sugPublic => 'Discreet public play';

  @override
  String get sugTreats => 'Food treats';

  @override
  String get rulesTitle => 'Protocols & agreement';

  @override
  String get rulesIntro =>
      'Your dynamic\'s agreements. If the text changes, everyone must accept again.';

  @override
  String get newRule => 'New protocol';

  @override
  String get editRule => 'Edit protocol';

  @override
  String get ruleTitleField => 'Title';

  @override
  String get ruleTextField => 'Agreement text';

  @override
  String ruleVersion(int n) {
    return 'Version $n';
  }

  @override
  String get ruleAccept => 'Accept';

  @override
  String get ruleAccepted => 'Accepted';

  @override
  String ruleWaiting(String names) {
    return 'Waiting to accept: $names';
  }

  @override
  String get ruleEmpty =>
      'No protocols yet. The handler can write the first one.';

  @override
  String get ruleHistory => 'Previous versions';

  @override
  String get roleDom => 'Dom';

  @override
  String get roleSub => 'Sub';

  @override
  String get setupAreYou => 'Are you a Dom or a sub?';

  @override
  String get setupDomTitleQ => 'What do you like to be called?';

  @override
  String get titleMaster => 'Master';

  @override
  String get titleMistress => 'Mistress';

  @override
  String get titleDominant => 'Dominant';

  @override
  String get titleDominatrix => 'Dominatrix';

  @override
  String get titleDaddy => 'Daddy';

  @override
  String get titleMommy => 'Mommy';

  @override
  String get titleCustom => 'Other…';

  @override
  String get titleCustomField => 'Your term';

  @override
  String get setupSubKindQ => 'Just a sub, or a pet?';

  @override
  String get subOnly => 'Just a sub';

  @override
  String get subPet => 'Pet';

  @override
  String get setupPetKindQ => 'Which pet?';

  @override
  String get petPuppy => 'Puppy';

  @override
  String get petBunny => 'Bunny';

  @override
  String get petKitty => 'Kitty';

  @override
  String get setupNickname => 'Role name (optional)';

  @override
  String get setupMorePeople =>
      'Your partner will join from their own account with an invite code.';

  @override
  String get personTitle => 'Title (Master, Daddy, Puppy…)';

  @override
  String get errNotAgreed => 'This consequence hasn\'t been agreed in advance.';

  @override
  String get tabIdeas => 'Ideas';

  @override
  String get ideasIntro =>
      'Ideas to inspire you. Tap one to add it and adjust it to your taste.';

  @override
  String get addIdea => 'Add';

  @override
  String get suggestReward => 'Suggest a reward';

  @override
  String get rewardSuggested => 'Suggestion sent';

  @override
  String get tabSuggestions => 'Suggestions';

  @override
  String get notesTitle => 'Comments';

  @override
  String get addNote => 'Add comment';

  @override
  String get noteField => 'Comment';

  @override
  String get noNotes => 'No comments yet.';

  @override
  String get modConsequences => 'Consequences';

  @override
  String get consIntro =>
      'Corrections agreed in advance. They only apply if the person accepted them, and never during a pause.';

  @override
  String get newConsequence => 'New consequence';

  @override
  String get suggestConsequence => 'Suggest a consequence';

  @override
  String get consTitleField => 'What it involves';

  @override
  String get consDescField => 'Details';

  @override
  String get consPenaltyField => 'Point deduction (0 = none)';

  @override
  String get consIntensityField => 'Intensity';

  @override
  String get intensity1 => 'Mild';

  @override
  String get intensity2 => 'Medium';

  @override
  String get intensity3 => 'Strong';

  @override
  String get consAgree => 'Agree in advance';

  @override
  String get consRevoke => 'Withdraw agreement';

  @override
  String get consWaiting => 'Not agreed yet';

  @override
  String get consApply => 'Apply';

  @override
  String get consApplied => 'Consequence applied';

  @override
  String get consApplyConfirmTitle => 'Apply this consequence?';

  @override
  String get consApplyConfirmBody =>
      'Confirm you are both okay and in agreement right now.';

  @override
  String get consEmpty =>
      'No consequences yet. The handler can create the first one or pick an idea.';

  @override
  String get tabAgreed => 'Agreed';

  @override
  String consSuggested(String name) {
    return 'Suggested by $name';
  }

  @override
  String get tipReward01 => '15-minute massage or cuddles';

  @override
  String get tipCons01 => 'No dessert tonight';

  @override
  String get tipReward02 => 'Choose dinner';

  @override
  String get tipCons02 => 'Bedtime 30 minutes earlier';

  @override
  String get tipReward03 => 'A day without mandatory tasks';

  @override
  String get tipCons03 => 'One extra household chore';

  @override
  String get tipReward04 => 'Movie night of their choice';

  @override
  String get tipCons04 => 'Write a reflection sentence';

  @override
  String get tipReward05 => 'Special walk somewhere new';

  @override
  String get tipCons05 => 'A quiet 5-minute break';

  @override
  String get tipReward06 => 'Their favorite treat';

  @override
  String get tipCons06 => 'No choosing the movie';

  @override
  String get tipReward07 => 'Brushing and relax session';

  @override
  String get tipCons07 => 'A day without their favorite game';

  @override
  String get tipReward08 => 'A small gift or new toy';

  @override
  String get tipCons08 => 'A talk about what happened';

  @override
  String get tipReward09 => 'Breakfast in bed';

  @override
  String get tipCons09 => 'No cuddles until tonight';

  @override
  String get tipReward10 => 'Choose the music of the day';

  @override
  String get tipCons10 => 'Lose a small privilege for a day';

  @override
  String get gearTitle => 'Gear';

  @override
  String get newGear => 'New gear';

  @override
  String get editGear => 'Edit gear';

  @override
  String get gearName => 'Name';

  @override
  String get gearType => 'Type';

  @override
  String get gearNotes => 'Notes';

  @override
  String get gearOwner => 'Whose it is';

  @override
  String get gearNobody => 'Nobody in particular';

  @override
  String get gearNeverCleaned => 'Not cleaned yet';

  @override
  String get gearMarkCleaned => 'Mark clean';

  @override
  String get gearNeedsCleaning => 'Needs cleaning';

  @override
  String get gearClean => 'Clean';

  @override
  String get gearEmpty => 'No gear yet.';

  @override
  String get gearFavorite => 'Favorite';

  @override
  String get gtCollar => 'Collar';

  @override
  String get gtLeash => 'Leash';

  @override
  String get gtEars => 'Ears';

  @override
  String get gtTail => 'Tail';

  @override
  String get gtMask => 'Mask';

  @override
  String get gtBed => 'Bed';

  @override
  String get gtToy => 'Toy';

  @override
  String get gtBowl => 'Bowl';

  @override
  String get gtOther => 'Other';

  @override
  String get scenesTitle => 'Scenes';

  @override
  String get newScene => 'New scene';

  @override
  String get editScene => 'Edit scene';

  @override
  String get sceneTitleField => 'Title';

  @override
  String get sceneDateField => 'Date';

  @override
  String get sceneParticipants => 'Who takes part';

  @override
  String get scenePlanField => 'Plan';

  @override
  String get sceneAftercareField => 'Planned aftercare';

  @override
  String get statusPlanned => 'Planned';

  @override
  String get statusDone => 'Done';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get sceneMarkDone => 'Mark as done';

  @override
  String get sceneRatingField => 'Rating (0 to 5)';

  @override
  String get sceneLogField => 'How it went';

  @override
  String get sceneAftercareDone => 'Aftercare done';

  @override
  String get sceneEmpty => 'No scenes yet.';

  @override
  String get sceneUpcoming => 'Upcoming';

  @override
  String get scenePast => 'Past';

  @override
  String get sceneCancel => 'Cancel scene';

  @override
  String sceneRatingOf(int n) {
    return 'Rated $n out of 5';
  }

  @override
  String get sceneCancelTitle => 'Cancel this scene?';

  @override
  String get sceneCancelBody => 'It will be marked as cancelled.';

  @override
  String get sceneSafetyNote =>
      'Before starting, review consent and your safeword.';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarNoEvents => 'Nothing for this day.';

  @override
  String get calendarScenes => 'Scenes';

  @override
  String get calendarTasks => 'One-off tasks';

  @override
  String get authTitle => 'Sign in to YouAndMe';

  @override
  String get authSubtitle =>
      'You need an account to use the app and share it with your partner.';

  @override
  String get tabSignIn => 'Sign in';

  @override
  String get tabSignUp => 'Create account';

  @override
  String get emailField => 'Email';

  @override
  String get passwordField => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signUpButton => 'Create account';

  @override
  String get googleButton => 'Continue with Google';

  @override
  String get orDivider => 'or';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get resetSent => 'We emailed you a link to change your password.';

  @override
  String get confirmEmailSent =>
      'Check your email and confirm the account to sign in.';

  @override
  String get ageCheck => 'I am 18 or older';

  @override
  String get ageRequired => 'You must be 18 or older.';

  @override
  String get errInvalidCredentials => 'Wrong email or password.';

  @override
  String get errEmailNotConfirmed => 'Confirm your email before signing in.';

  @override
  String get errWeakPassword => 'That password is too weak.';

  @override
  String get errAlreadyRegistered => 'That email already has an account.';

  @override
  String get errNetwork => 'Can\'t reach the server. Try again.';

  @override
  String get errUnknown => 'Something went wrong. Try again.';

  @override
  String get signOut => 'Sign out';

  @override
  String get accountTitle => 'Account';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get emailInvalid => 'Enter a valid email.';

  @override
  String get passwordShort => 'The password needs at least 8 characters.';

  @override
  String get setupModeCreate => 'Create our dynamic';

  @override
  String get setupModeJoin => 'Join with a code';

  @override
  String get joinCodeField => 'Invite code';

  @override
  String get joinCodeHelp =>
      'Your partner gets it from Settings → Invite your partner.';

  @override
  String get joinCodeMissing => 'Enter the invite code.';

  @override
  String get errInviteInvalid =>
      'The code is not valid or has expired. Ask your partner for a new one.';

  @override
  String get dynamicSection => 'Dynamic';

  @override
  String get dynamicLinked => 'Linked to your account';

  @override
  String get inviteTitle => 'Invite your partner';

  @override
  String get inviteSubtitle => 'Creates a single-use code, valid for 48 hours.';

  @override
  String get inviteRoleQ => 'What will your partner be?';

  @override
  String get inviteCreate => 'Create code';

  @override
  String get inviteCodeTitle => 'Invite code';

  @override
  String get inviteCodeBody =>
      'Give it to your partner. They must create their account, choose \"Join with a code\" and type it in. It expires in 48 hours and works once.';

  @override
  String get copyCode => 'Copy code';

  @override
  String get codeCopied => 'Code copied';

  @override
  String get linkTitle => 'Link to your account';

  @override
  String get linkSubtitle =>
      'Saves this dynamic to your account so you can invite your partner.';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncIdle => 'Up to date';

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String get syncOffline => 'Offline: it will be sent when you reconnect';

  @override
  String get syncError => 'Could not sync';

  @override
  String get syncDisabled => 'Link the dynamic to sync';

  @override
  String get syncNow => 'Sync now';

  @override
  String syncLast(String time) {
    return 'Last time: $time';
  }

  @override
  String syncRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes were not accepted (permissions)',
      one: 'One change was not accepted (permissions)',
    );
    return '$_temp0';
  }

  @override
  String get fontTitle => 'Typeface';

  @override
  String get fontDefault => 'Normal';

  @override
  String get fontPixel => 'Pixel (retro)';

  @override
  String get textSizeTitle => 'Text size';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeXLarge => 'Extra large';

  @override
  String get fontPixelNote =>
      'The pixel font has no accented letters or ñ: those characters use the normal typeface.';

  @override
  String restoreTitle(String name) {
    return 'You already have the dynamic \"$name\"';
  }

  @override
  String get restoreBody =>
      'This account already belongs to a dynamic. Restore it to bring all your data here.';

  @override
  String get restoreAction => 'Restore my dynamic';

  @override
  String get syncLive => 'Live';

  @override
  String get dangerZone => 'Danger zone';

  @override
  String get deleteAccountTitle => 'Delete my account';

  @override
  String get deleteAccountHint =>
      'Removes your account and this device\'s data. This cannot be undone.';

  @override
  String get deleteAccountBody =>
      'Your account and your private diary notes will be erased for good. If your partner is still in the dynamic, they keep what is shared and it carries on; if you were alone, the whole dynamic is deleted. You can copy your data first with \"Copy backup\".';

  @override
  String get deleteAccountAction => 'Delete forever';

  @override
  String deleteAccountType(String email) {
    return 'To confirm, type your email: $email';
  }

  @override
  String get taskDeadline => 'Deadline';

  @override
  String get taskDeadlineHint => 'No deadline';

  @override
  String get dueToday => 'Due today';

  @override
  String get dueTomorrow => 'Due tomorrow';

  @override
  String dueOnDate(String date) {
    return 'Due $date';
  }

  @override
  String dueWasDate(String date) {
    return 'Was due $date';
  }

  @override
  String get taskRequiresPhoto => 'Ask for a photo as proof';

  @override
  String get taskRequiresPhotoHint =>
      'Sent encrypted, deleted after 24 hours, and you approve it.';

  @override
  String get tagPhoto => 'Photo needed';

  @override
  String get proofTake => 'Take the proof photo';

  @override
  String get proofSendTitle => 'Send this photo?';

  @override
  String get proofPrivacyNote =>
      'It is encrypted: only your devices can open it. It is deleted after 24 hours and the app does not save it to the gallery. Whoever sees it could still take a screenshot.';

  @override
  String get proofSend => 'Send';

  @override
  String get proofSending => 'Encrypting and sending…';

  @override
  String get proofSent => 'Photo sent, waiting for review';

  @override
  String get proofSendError => 'Could not send. Check your connection.';

  @override
  String get proofCameraError => 'Could not open the camera';

  @override
  String get proofNoRecipient =>
      'Your partner needs to open the updated app (online) before they can receive photos.';

  @override
  String get proofView => 'View photo';

  @override
  String get proofDelete => 'Delete photo';

  @override
  String get proofClose => 'Close';

  @override
  String get proofGone => 'Photo deleted or expired';

  @override
  String get proofNotForDevice =>
      'This phone cannot open this photo. It usually means it was sent before the app was installed or reinstalled here. Ask for it to be sent again.';

  @override
  String get proofLoadError => 'Could not load the photo';

  @override
  String get pushTitle => 'Notifications on this phone';

  @override
  String get pushSubtitle =>
      'Messages, new tasks and things to review. The notification never shows the content.';

  @override
  String get pushFailed =>
      'Could not turn them on. Check the notification permission and your connection.';

  @override
  String get rewardEmoji => 'Emoji';

  @override
  String get rewardEmojiOther => 'Or type any other';

  @override
  String get editReward => 'Edit reward';

  @override
  String get editConsequence => 'Edit consequence';

  @override
  String get consAgreeAgain => 'It changed, so it has to be accepted again.';

  @override
  String taskUntil(String time) {
    return 'Until $time';
  }

  @override
  String taskOverdue(String time) {
    return 'Overdue since $time';
  }

  @override
  String get clear => 'Clear';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatHint => 'Write a message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatEmpty => 'No messages yet. Write here when you are apart.';

  @override
  String get chatToday => 'Today';

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get chatDeleteTitle => 'Delete this message?';

  @override
  String get chatDeleteBody => 'It is deleted for everyone in the group.';

  @override
  String get reminderChannel => 'Task reminders';

  @override
  String get reminderBeforeTitle => 'Task due soon';

  @override
  String reminderBeforeGeneric(String when) {
    return 'A task is due in $when.';
  }

  @override
  String reminderBeforeNamed(String task, String time) {
    return '“$task” is due at $time.';
  }

  @override
  String get reminderDailyTitle => 'Your tasks today';

  @override
  String reminderDaily(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You have $n tasks left today.',
      one: 'You have 1 task left today.',
    );
    return '$_temp0';
  }

  @override
  String reminderMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String reminderHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get remindersTitle => 'Task reminders';

  @override
  String get remindersSubtitle =>
      'Notifications on this phone so nothing slips. Everyone picks their own.';

  @override
  String get remindersDenied =>
      'Turn on YouAndMe notifications in your phone settings.';

  @override
  String get remindersBefore => 'Before the deadline';

  @override
  String get remindersBeforeHow => 'Remind me this long before:';

  @override
  String get remindersDaily => 'Daily summary';

  @override
  String remindersDailyAt(String time) {
    return 'At $time';
  }

  @override
  String get remindersNames =>
      'Task names only appear if you turn on “Show names and notes” in Widgets.';
}
