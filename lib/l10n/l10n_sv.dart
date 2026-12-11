// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class L10nSv extends L10n {
  L10nSv([String locale = 'sv']) : super(locale);

  @override
  String get editImage => 'Edit image';

  @override
  String get rotateLeft => 'Rotate left';

  @override
  String get rotateRight => 'Rotate right';

  @override
  String get mirror => 'Mirror';

  @override
  String get save => 'Save';

  @override
  String get draw => 'Draw';

  @override
  String get undo => 'Undo';

  @override
  String get clear => 'Clear';

  @override
  String get eraser => 'Eraser';

  @override
  String get crop => 'Crop';

  @override
  String get repeatPassword => 'Upprepa lösenord';

  @override
  String get notAnImage => 'Inte en bildfil.';

  @override
  String get remove => 'Ta bort';

  @override
  String get importNow => 'Importera nu';

  @override
  String get importEmojis => 'Importera emojier';

  @override
  String get importFromZipFile => 'Importera från .zip-fil';

  @override
  String get exportEmotePack => 'Exportera Emote-pack som .zip';

  @override
  String get replace => 'Ersätt';

  @override
  String get about => 'Om';

  @override
  String aboutHomeserver(String homeserver) {
    return 'Om $homeserver';
  }

  @override
  String get accept => 'Acceptera';

  @override
  String acceptedTheInvitation(String username) {
    return '👍 $username accepterade inbjudan';
  }

  @override
  String get account => 'Konto';

  @override
  String get accountsAndSettings => 'Accounts and settings';

  @override
  String activatedEndToEndEncryption(String username) {
    return '🔐 $username aktiverade ändpunktskryptering';
  }

  @override
  String get addEmail => 'Lägg till e-post';

  @override
  String get confirmMatrixId =>
      'Bekräfta ditt Matrix-ID för att radera ditt konto.';

  @override
  String supposedMxid(String mxid) {
    return 'Detta bör vara $mxid';
  }

  @override
  String get addToSpace => 'Lägg till i utrymme';

  @override
  String get admin => 'Admin';

  @override
  String get alias => 'alias';

  @override
  String get all => 'Alla';

  @override
  String get commandHint_roomupgrade =>
      'Uppgradera detta rum till den givna rumsversionen';

  @override
  String get commandHint_googly => 'Skicka några googly ögon';

  @override
  String get commandHint_cuddle => 'Skicka en omfamning';

  @override
  String get commandHint_hug => 'Skicka en kram';

  @override
  String googlyEyesContent(String senderName) {
    return '$senderName skickar dig googly ögon';
  }

  @override
  String cuddleContent(String senderName) {
    return '$senderName omfamnar dig';
  }

  @override
  String hugContent(String senderName) {
    return '$senderName kramar dig';
  }

  @override
  String answeredTheCall(String senderName) {
    return '$senderName besvarade samtalet';
  }

  @override
  String get anyoneCanJoin => 'Vem som helst kan gå med';

  @override
  String get appLock => 'App-lås';

  @override
  String get appLockDescription =>
      'Lås appen när den inte används med en pin-kod';

  @override
  String get archive => 'Arkiv';

  @override
  String get areGuestsAllowedToJoin => 'Får gästanvändare gå med?';

  @override
  String get areYouSure => 'Är du säker?';

  @override
  String get discardEdits =>
      'Du har ändringar som inte sparats. Kasta bort dina ändringar?';

  @override
  String get areYouSureYouWantToLogout =>
      'Är du säker på att du vill logga ut?';

  @override
  String get askSSSSSign =>
      'För att kunna signera den andra personen, vänligen ange din lösenfras eller återställningsnyckel för säker lagring.';

  @override
  String askVerificationRequest(String username) {
    return 'Acceptera denna verifikationsförfrågan från $username?';
  }

  @override
  String get autoplayImages =>
      'Automatisk spela upp animerade klistermärken och emoji';

  @override
  String badServerLoginTypesException(
    String serverVersions,
    String supportedVersions,
  ) {
    return 'Hemma servern stödjer följande inloggnings typer :\n $serverVersions\nMen denna applikation stödjer enbart:\n$supportedVersions';
  }

  @override
  String get sendTypingNotifications => 'Skicka skrivnotifikationer';

  @override
  String get swipeRightToLeftToReply =>
      'Svep från höger till vänster för att svara';

  @override
  String get sendOnEnter => 'Skicka med Enter';

  @override
  String get noMoreChatsFound => 'Inga fler chattar hittades...';

  @override
  String get noChatsFoundHere =>
      'Inga chattar kunde hittas här ännu. Starta en ny chatt med någon genom att använda knappen nedan. ⤵️';

  @override
  String get unread => 'Olästa';

  @override
  String get space => 'Utrymme';

  @override
  String get banFromChat => 'Bannlys från chatt';

  @override
  String get banned => 'Bannlyst';

  @override
  String bannedUser(String username, String targetName) {
    return '$username bannlös $targetName';
  }

  @override
  String get blockDevice => 'Blockera Enhet';

  @override
  String get blocked => 'Blockerad';

  @override
  String get cancel => 'Avbryt';

  @override
  String cantOpenUri(String uri) {
    return 'Kan inte öppna URL $uri';
  }

  @override
  String get changeDeviceName => 'Ändra enhetsnamn';

  @override
  String changedTheChatAvatar(String username) {
    return '$username ändrade sin chatt-avatar';
  }

  @override
  String changedTheChatDescription(Object username) {
    return '$username ändrade chattens beskrivning';
  }

  @override
  String changedTheChatName(Object username) {
    return '$username ändrade chattens namn';
  }

  @override
  String changedTheChatPermissions(String username) {
    return '$username ändrade chatt-rättigheterna';
  }

  @override
  String changedTheDisplaynameTo(String username, String displayname) {
    return '$username ändrade visningsnamnet till: \'$displayname\'';
  }

  @override
  String changedTheGuestAccessRules(String username) {
    return '$username ändrade reglerna för gästaccess';
  }

  @override
  String changedTheGuestAccessRulesTo(String username, String rules) {
    return '$username ändrade reglerna för gästaccess till: $rules';
  }

  @override
  String changedTheHistoryVisibility(String username) {
    return '$username ändrade historikens synlighet';
  }

  @override
  String changedTheHistoryVisibilityTo(String username, String rules) {
    return '$username ändrade historikens synlighet till: $rules';
  }

  @override
  String changedTheJoinRules(String username) {
    return '$username ändrade anslutningsreglerna';
  }

  @override
  String changedTheJoinRulesTo(String username, String joinRules) {
    return '$username ändrade anslutningsreglerna till $joinRules';
  }

  @override
  String changedTheProfileAvatar(String username) {
    return '$username ändrade sin avatar';
  }

  @override
  String changedTheRoomAliases(String username) {
    return '$username ändrade rummets alias';
  }

  @override
  String changedTheRoomInvitationLink(String username) {
    return '$username ändrade inbjudningslänken';
  }

  @override
  String get changePassword => 'Ändra lösenord';

  @override
  String get changeTheHomeserver => 'Ändra hemserver';

  @override
  String get changeTheme => 'Ändra din stil';

  @override
  String get changeTheNameOfTheGroup => 'Ändra namn på gruppen';

  @override
  String get changeYourAvatar => 'Ändra din avatar';

  @override
  String get channelCorruptedDecryptError => 'Krypteringen har blivit korrupt';

  @override
  String get chat => 'Chatt';

  @override
  String get chatBackup => 'Chatt backup';

  @override
  String get chatDetails => 'Chatt-detaljer';

  @override
  String get chats => 'Chatter';

  @override
  String get chooseAStrongPassword => 'Välj ett starkt lösenord';

  @override
  String get clearArchive => 'Rensa arkiv';

  @override
  String get close => 'Stäng';

  @override
  String get commandHint_markasdm =>
      'Märk som rum för direktmeddelanden för det givante Matrix ID';

  @override
  String get commandHint_markasgroup => 'Märk som grupp';

  @override
  String get commandHint_ban => 'Bannlys användaren från detta rum';

  @override
  String get commandHint_clearcache => 'Rensa cache';

  @override
  String get commandHint_create =>
      'Skapa en tom grupp-chatt\nAnvänd --no-encryption för att inaktivera kryptering';

  @override
  String get commandHint_discardsession => 'Kasta bort sessionen';

  @override
  String get commandHint_dm =>
      'Starta en direkt-chatt\nAnvänd --no-encryption för att inaktivera kryptering';

  @override
  String get commandHint_html => 'Skicka HTML-formatted text';

  @override
  String get commandHint_invite => 'Bjud in användaren till detta rum';

  @override
  String get commandHint_join => 'Gå med i rum';

  @override
  String get commandHint_kick => 'Ta bort användare från detta rum';

  @override
  String get commandHint_leave => 'Lämna detta rum';

  @override
  String get commandHint_me => 'Beskriv dig själv';

  @override
  String get commandHint_myroomavatar =>
      'Sätt din bild för detta rum (by mxc-uri)';

  @override
  String get commandHint_myroomnick => 'Sätt ditt användarnamn för rummet';

  @override
  String get commandHint_op => 'Sätt användarens kraft nivå ( standard: 50)';

  @override
  String get commandHint_plain => 'Skicka oformaterad text';

  @override
  String get commandHint_react => 'Skicka svar som reaktion';

  @override
  String get commandHint_send => 'Skicka text';

  @override
  String get commandHint_unban => 'Tillåt användare i rummet';

  @override
  String get commandInvalid => 'Felaktigt kommando';

  @override
  String commandMissing(String command) {
    return '$command är inte ett kommando.';
  }

  @override
  String get compareEmojiMatch => 'Vänligen jämför uttryckssymbolerna';

  @override
  String get compareNumbersMatch => 'Vänligen jämför siffrorna';

  @override
  String get configureChat => 'Konfigurera chatt';

  @override
  String get contactHasBeenInvitedToTheGroup =>
      'Kontakten har blivit inbjuden till gruppen';

  @override
  String get contentHasBeenReported =>
      'Innehållet har rapporterats till server-admins';

  @override
  String get copiedToClipboard => 'Kopierat till urklipp';

  @override
  String get copy => 'Kopiera';

  @override
  String get copyToClipboard => 'Kopiera till urklipp';

  @override
  String couldNotDecryptMessage(String error) {
    return 'Kunde ej avkoda meddelande: $error';
  }

  @override
  String get checkList => 'Att-göra lista';

  @override
  String countParticipants(int count) {
    return '$count deltagare';
  }

  @override
  String countInvited(int count) {
    return '$count inbjudna';
  }

  @override
  String get create => 'Skapa';

  @override
  String createdTheChat(String username) {
    return '💬 $username skapade chatten';
  }

  @override
  String get createGroup => 'Skapa grupp';

  @override
  String get createNewSpace => 'Nytt utrymme';

  @override
  String get currentlyActive => 'För närvarande aktiv';

  @override
  String get darkTheme => 'Mörkt';

  @override
  String dateAndTimeOfDay(String date, String timeOfDay) {
    return '$date, $timeOfDay';
  }

  @override
  String get deactivateAccountWarning =>
      'Detta kommer att avaktivera ditt konto. Det här går inte att ångra! Är du säker?';

  @override
  String get defaultPermissionLevel => 'Standard behörighetsnivå';

  @override
  String get delete => 'Radera';

  @override
  String get deleteAccount => 'Ta bort konto';

  @override
  String get deleteMessage => 'Ta bort meddelande';

  @override
  String get devices => 'Enheter';

  @override
  String get directChats => 'Direkt chatt';

  @override
  String get displaynameHasBeenChanged => 'Visningsnamn har ändrats';

  @override
  String get downloadFile => 'Ladda ner fil';

  @override
  String get edit => 'Ändra';

  @override
  String get editBlockedServers => 'redigera blockerade servrar';

  @override
  String get chatPermissions => 'Chatt-behörigheter';

  @override
  String get editDisplayname => 'Ändra visningsnamn';

  @override
  String get editRoomAliases => 'Redigera rum alias';

  @override
  String get editRoomAvatar => 'redigera rumsavatar';

  @override
  String get emoteExists => 'Dekalen existerar redan!';

  @override
  String get emoteInvalid => 'Ogiltig dekal-kod!';

  @override
  String get emoteKeyboardNoRecents =>
      'Nyligen använda emotes kommer dyka upp här…';

  @override
  String get globalChatId => 'Globalt chat-ID';

  @override
  String get accessAndVisibility => 'Tillgänglighet och synlighet';

  @override
  String get accessAndVisibilityDescription =>
      'Vem som är tillåten att gå med i chatten och hur chatten kan upptäckas.';

  @override
  String get customEmojisAndStickers => 'Egna emojis och klistermärken';

  @override
  String get customEmojisAndStickersBody =>
      'Lägg till eller dela egna emojis eller klistermärken som kan användas i alla chattar.';

  @override
  String get emoteShortcode => 'Dekal kod';

  @override
  String get emptyChat => 'Tom chatt';

  @override
  String get enableEmotesGlobally => 'Aktivera dekal-paket globalt';

  @override
  String get enableEncryption => 'Aktivera kryptering';

  @override
  String get enableEncryptionWarning =>
      'Du kommer inte ha fortsatt möjlighet till att inaktivera krypteringen. Är du säker?';

  @override
  String get encrypted => 'Krypterad';

  @override
  String get encryption => 'Kryptering';

  @override
  String get encryptionNotEnabled => 'Kryptering är ej aktiverad';

  @override
  String endedTheCall(String senderName) {
    return '$senderName avslutade samtalet';
  }

  @override
  String get enterAnEmailAddress => 'Ange en e-postaddress';

  @override
  String errorObtainingLocation(String error) {
    return 'Fel vid erhållande av plats: $error';
  }

  @override
  String get fontSize => 'Textstorlek';

  @override
  String get forward => 'Framåt';

  @override
  String get fromJoining => 'Från att gå med';

  @override
  String get fromTheInvitation => 'Från inbjudan';

  @override
  String get group => 'Grupp';

  @override
  String get chatDescription => 'Chattbeskrivning';

  @override
  String get chatDescriptionHasBeenChanged => 'Chattbeskrivningen ändrades';

  @override
  String get groupIsPublic => 'Gruppen är publik';

  @override
  String get groups => 'Grupper';

  @override
  String groupWith(String displayname) {
    return 'Gruppen med $displayname';
  }

  @override
  String get guestsAreForbidden => 'Gäster är förbjudna';

  @override
  String get guestsCanJoin => 'Gäster kan ansluta';

  @override
  String hasWithdrawnTheInvitationFor(String username, String targetName) {
    return '$username har tagit tillbaka inbjudan för $targetName';
  }

  @override
  String get help => 'Hjälp';

  @override
  String get hideRedactedMessages => 'Dölj tillbakatagna meddelanden';

  @override
  String get hideRedactedMessagesBody =>
      'Om någon tar tillbaka ett meddelande, kommer meddelandet inte längre vara synligt i chatten.';

  @override
  String get hideInvalidOrUnknownMessageFormats =>
      'Dölj ogiltiga eller okända meddelande-format';

  @override
  String get block => 'blockera';

  @override
  String get blockedUsers => 'Blockerade användare';

  @override
  String get blockListDescription =>
      'Du kan blockera användare som stör dig. Du kommer inte få några meddelanden eller rum-inbjudningar från användarna på din personliga blocklista.';

  @override
  String get blockUsername => 'Ignorera användarnamn';

  @override
  String get iHaveClickedOnLink => 'Jag har klickat på länken';

  @override
  String get incorrectPassphraseOrKey =>
      'Felaktig lösenordsfras eller åsterställningsnyckel';

  @override
  String get inviteContact => 'Bjud in kontakt';

  @override
  String inviteContactToGroup(String groupName) {
    return 'Bjud in kontakt till $groupName';
  }

  @override
  String get noChatDescriptionYet => 'Ingen chatt-beskrivning än.';

  @override
  String get tryAgain => 'Försök igen';

  @override
  String get invalidServerName => 'Ogiltigt servernamn';

  @override
  String get invited => 'Inbjuden';

  @override
  String get redactMessageDescription =>
      'Meddelandet kommer tas bort för alla medlemmar i denna konversation. Detta kan inte ångras.';

  @override
  String get optionalRedactReason =>
      '(Frivilligt) Anledning till att ta bort det här meddelandet…';

  @override
  String invitedUser(String username, String targetName) {
    return '📩 $username bjöd in $targetName';
  }

  @override
  String get invitedUsersOnly => 'Endast inbjudna användare';

  @override
  String inviteText(String username, String link) {
    return '$username bjöd in dig till FluffyChat.\n1. Besök fluffychat.im och installera appen\n2. Registrera dig eller logga in\n3. Öppna inbjudningslänk:\n $link';
  }

  @override
  String get isTyping => 'skriver…';

  @override
  String joinedTheChat(String username) {
    return '👋 $username anslöt till chatten';
  }

  @override
  String get joinRoom => 'Anslut till rum';

  @override
  String kicked(String username, String targetName) {
    return '👞 $username sparkade ut $targetName';
  }

  @override
  String kickedAndBanned(String username, String targetName) {
    return '🙅 $username sparkade och bannade $targetName';
  }

  @override
  String get kickFromChat => 'Sparka från chatt';

  @override
  String lastActiveAgo(String localizedTimeShort) {
    return 'Senast aktiv: $localizedTimeShort';
  }

  @override
  String get leave => 'Lämna';

  @override
  String get leftTheChat => 'Lämnade chatten';

  @override
  String get lightTheme => 'Ljust';

  @override
  String loadCountMoreParticipants(int count) {
    return 'Ladda $count mer deltagare';
  }

  @override
  String get dehydrate => 'Exportera sessionen och rensa enheten';

  @override
  String get dehydrateWarning =>
      'Denna åtgärd kan inte ångras. Försäkra dig om att backupen är i säkert förvar.';

  @override
  String get hydrate => 'Återställ från säkerhetskopia';

  @override
  String get loadingPleaseWait => 'Laddar... Var god vänta.';

  @override
  String get loadMore => 'Ladda mer…';

  @override
  String get locationDisabledNotice =>
      'Platstjänster är inaktiverade. Var god aktivera dom för att kunna dela din plats.';

  @override
  String get locationPermissionDeniedNotice =>
      'Plats åtkomst nekad. Var god godkän detta för att kunna dela din plats.';

  @override
  String get login => 'Logga in';

  @override
  String logInTo(String homeserver) {
    return 'Logga in till $homeserver';
  }

  @override
  String get logout => 'Logga ut';

  @override
  String get mention => 'Nämn';

  @override
  String get messages => 'Meddelanden';

  @override
  String get messagesStyle => 'Meddelanden:';

  @override
  String get moderator => 'Moderator';

  @override
  String get muteChat => 'Tysta chatt';

  @override
  String get newChat => 'Ny chatt';

  @override
  String get newMessageInFluffyChat => '💬 Nya meddelanden i FluffyChat';

  @override
  String get newVerificationRequest => 'Ny verifikationsbegäran!';

  @override
  String get next => 'Nästa';

  @override
  String get no => 'Nej';

  @override
  String get noConnectionToTheServer => 'Ingen anslutning till servern';

  @override
  String get noEmotesFound => 'Hittade inga dekaler. 😕';

  @override
  String get noEncryptionForPublicRooms =>
      'Du kan endast aktivera kryptering när rummet inte längre är publikt tillgängligt.';

  @override
  String get noGoogleServicesWarning =>
      'De ser ut som att du inte har google-tjänster på din telefon. Det är ett bra beslut för din integritet! För att få aviseringar i FluffyChat rekommenderar vi att använda https://microg.org/ eller https://unifiedpush.org/ .';

  @override
  String noMatrixServer(String server1, String server2) {
    return '$server1 är inte en matrix server, använd $server2 istället?';
  }

  @override
  String get shareInviteLink => 'Dela inbjudningslänk';

  @override
  String get scanQrCode => 'Skanna QR-kod';

  @override
  String get noPasswordRecoveryDescription =>
      'Du har inte lagt till något sätt för att återställa ditt lösenord än.';

  @override
  String get noPermission => 'Ingen behörighet';

  @override
  String get noRoomsFound => 'Hittade inga rum…';

  @override
  String get notifications => 'Aviseringar';

  @override
  String numUsersTyping(int count) {
    return '$count användare skriver…';
  }

  @override
  String get obtainingLocation => 'Erhåller plats…';

  @override
  String get ok => 'Ok';

  @override
  String get onlineKeyBackupEnabled => 'Online Nyckel-backup är aktiverad';

  @override
  String get oopsPushError => 'Oj! Tyvärr gick inte aviseringar att slå på.';

  @override
  String get oopsSomethingWentWrong => 'Hoppsan, något gick fel…';

  @override
  String get openAppToReadMessages => 'Öppna app för att lästa meddelanden';

  @override
  String get openCamera => 'Öppna kamera';

  @override
  String get oneClientLoggedOut => 'En av dina klienter har loggats ut';

  @override
  String get addAccount => 'Lägg till konto';

  @override
  String get editBundlesForAccount => 'Lägg till paket för detta konto';

  @override
  String get addToBundle => 'Utöka paket';

  @override
  String get removeFromBundle => 'Ta bort från paket';

  @override
  String get bundleName => 'Paketnamn';

  @override
  String get openInMaps => 'Öppna i karta';

  @override
  String get link => 'Länk';

  @override
  String get or => 'Eller';

  @override
  String get participant => 'Deltagare';

  @override
  String get passphraseOrKey => 'lösenord eller återställningsnyckel';

  @override
  String get password => 'Lösenord';

  @override
  String get passwordForgotten => 'Glömt lösenord';

  @override
  String get passwordHasBeenChanged => 'Lösenordet har ändrats';

  @override
  String get passwordRecoverySettings =>
      'Lösenordsåterställnings-inställningar';

  @override
  String get passwordRecovery => 'Återställ lösenord';

  @override
  String get pin => 'Nåla fast';

  @override
  String get pleaseChooseAPasscode => 'Ange ett lösenord';

  @override
  String get pleaseClickOnLink =>
      'Klicka på länken i e-postmeddelandet för att sedan fortsätta.';

  @override
  String get pleaseEnterYourPassword => 'Ange ditt lösenord';

  @override
  String get pleaseEnterYourPin => 'Ange din pin-kod';

  @override
  String get pleaseEnterYourUsername => 'Ange ditt användarnamn';

  @override
  String get pleaseFollowInstructionsOnWeb =>
      'Följ instruktionerna på hemsidan och tryck på nästa.';

  @override
  String get privacy => 'Integritet';

  @override
  String get publicRooms => 'Publika Rum';

  @override
  String get reason => 'Anledning';

  @override
  String redactedBy(String username) {
    return 'Borttaget av $username';
  }

  @override
  String redactedByBecause(String username, String reason) {
    return 'Borttaget av $username på grund av: ”$reason”';
  }

  @override
  String redactedAnEvent(String username) {
    return '$username redigerade en händelse';
  }

  @override
  String get redactMessage => 'Redigera meddelande';

  @override
  String get reject => 'Avböj';

  @override
  String rejectedTheInvitation(String username) {
    return '$username avböjde inbjudan';
  }

  @override
  String get removeAllOtherDevices => 'Ta bort alla andra enheter';

  @override
  String get unbanFromChat => 'Ta bort chatt-blockering';

  @override
  String get removeYourAvatar => 'Ta bort din avatar';

  @override
  String get replaceRoomWithNewerVersion => 'Ersätt rum med nyare version';

  @override
  String get reply => 'Svara';

  @override
  String get reportMessage => 'Rapportera meddelande';

  @override
  String get roomHasBeenUpgraded => 'Rummet har blivit uppgraderat';

  @override
  String sendingFilesDoNotExit(int count) {
    return 'Sending $count files... Please do not exit!';
  }

  @override
  String get roomVersion => 'Rum version';

  @override
  String get compressingVideo => 'Compressing video...';

  @override
  String get saveFile => 'Spara fil';

  @override
  String get search => 'Sök';

  @override
  String get security => 'Säkerhet';

  @override
  String get send => 'Skicka';

  @override
  String get sendAMessage => 'Skicka ett meddelande';

  @override
  String get sendAsText => 'Skicka som text';

  @override
  String get sendAudio => 'Skicka ljud';

  @override
  String get sendFile => 'Skicka fil';

  @override
  String get sendImage => 'Skicka bild';

  @override
  String sendImages(int count) {
    return 'Skicka $count bild';
  }

  @override
  String get sendMessages => 'Skickade meddelanden';

  @override
  String get sendVideo => 'Skicka video';

  @override
  String sentAFile(String username) {
    return '📁 $username skickade en fil';
  }

  @override
  String sentAnAudio(String username) {
    return '🎤 $username skickade ett ljudklipp';
  }

  @override
  String sentAPicture(String username) {
    return '🖼️ $username skickade en bild';
  }

  @override
  String sentASticker(String username) {
    return '😊 $username skickade ett klistermärke';
  }

  @override
  String sentAVideo(String username) {
    return '🎥 $username skickade en video';
  }

  @override
  String sentCallInformations(String senderName) {
    return '$senderName skickade samtalsinformation';
  }

  @override
  String get setAsCanonicalAlias => 'Sätt som primärt alias';

  @override
  String get setChatDescription => 'Ändra chattens beskrivning';

  @override
  String get setStatus => 'Ställ in status';

  @override
  String get settings => 'Inställningar';

  @override
  String get share => 'Dela';

  @override
  String sharedTheLocation(String username) {
    return '$username delade sin position';
  }

  @override
  String get shareLocation => 'Dela plats';

  @override
  String get skip => 'Hoppa över';

  @override
  String get sourceCode => 'Källkod';

  @override
  String get spaceIsPublic => 'Utrymme är publikt';

  @override
  String get spaceName => 'Utrymmes namn';

  @override
  String startedACall(String senderName) {
    return '$senderName startade ett samtal';
  }

  @override
  String get status => 'Status';

  @override
  String get statusExampleMessage => 'Hur mår du i dag?';

  @override
  String get submit => 'Skicka in';

  @override
  String get synchronizingPleaseWait => 'Synkroniserar… Var god vänta.';

  @override
  String synchronizingPleaseWaitCounter(String percentage) {
    return ' Synkroniserar… ($percentage%)';
  }

  @override
  String get systemTheme => 'System';

  @override
  String get theyDontMatch => 'Dom Matchar Inte';

  @override
  String get theyMatch => 'Dom Matchar';

  @override
  String get tooManyRequestsWarning =>
      'För många förfrågningar. Vänligen försök senare!';

  @override
  String get tryToSendAgain => 'Försök att skicka igen';

  @override
  String unbannedUser(String username, String targetName) {
    return '$username avbannade $targetName';
  }

  @override
  String get unblockDevice => 'Avblockera enhet';

  @override
  String get unknownDevice => 'Okänd enhet';

  @override
  String get unknownEncryptionAlgorithm => 'Okänd krypteringsalgoritm';

  @override
  String unknownEvent(String type) {
    return 'Okänd händelse \'$type\'';
  }

  @override
  String get unmuteChat => 'Slå på ljudet för chatten';

  @override
  String get unpin => 'Avnåla';

  @override
  String userAndOthersAreTyping(String username, int count) {
    return '$username och $count andra skriver…';
  }

  @override
  String userAndUserAreTyping(String username, String username2) {
    return '$username och $username2 skriver…';
  }

  @override
  String userIsTyping(String username) {
    return '$username skriver…';
  }

  @override
  String userLeftTheChat(String username) {
    return '🚪 $username lämnade chatten';
  }

  @override
  String userSentUnknownEvent(String username, String type) {
    return '$username skickade en $type händelse';
  }

  @override
  String get unverified => 'Ej verifierad';

  @override
  String get verified => 'Verifierad';

  @override
  String get verifyStart => 'Starta verifiering';

  @override
  String get verifySuccess => 'Du har lyckats verifiera!';

  @override
  String get verifyTitle => 'Verifiera andra konton';

  @override
  String get visibilityOfTheChatHistory => 'Chatt-historikens synlighet';

  @override
  String get visibleForAllParticipants => 'Synlig för alla deltagare';

  @override
  String get visibleForEveryone => 'Synlig för alla';

  @override
  String get voiceMessage => 'Röstmeddelande';

  @override
  String get waitingPartnerAcceptRequest =>
      'Väntar på att deltagaren accepterar begäran…';

  @override
  String get waitingPartnerEmoji =>
      'Väntar på att deltagaren accepterar emojien…';

  @override
  String get waitingPartnerNumbers =>
      'Väntar på att deltagaren accepterar nummer…';

  @override
  String get warning => 'Varning!';

  @override
  String get weSentYouAnEmail => 'Vi skickade dig ett e-postmeddelande';

  @override
  String get whoCanPerformWhichAction => 'Vem kan utföra vilken åtgärd';

  @override
  String get whoIsAllowedToJoinThisGroup =>
      'Vilka som är tilllåtna att ansluta till denna grupp';

  @override
  String get whyDoYouWantToReportThis => 'Varför vill du rapportera detta?';

  @override
  String get withTheseAddressesRecoveryDescription =>
      'Med dessa addresser kan du återställa ditt lösenord.';

  @override
  String get writeAMessage => 'Skriv ett meddelande…';

  @override
  String get yes => 'Ja';

  @override
  String get you => 'Du';

  @override
  String get youAreNoLongerParticipatingInThisChat =>
      'Du deltar inte längre i denna chatt';

  @override
  String get yourPublicKey => 'Din publika nyckel';

  @override
  String get messageInfo => 'Meddelandeinformation';

  @override
  String get time => 'Tid';

  @override
  String get sender => 'Avsändare';

  @override
  String get openGallery => 'Öppna galleri';

  @override
  String get removeFromSpace => 'Ta bort från utrymme';

  @override
  String get markAsRead => 'Markera som läst';

  @override
  String get reportUser => 'Rapportera användare';

  @override
  String reactedWith(String sender, String reaction) {
    return '$sender reagerade med $reaction';
  }

  @override
  String get pinMessage => 'Fäst i rum';

  @override
  String get confirmEventUnpin =>
      'Är du säker på att händelsen inte längre skall vara fastnålad?';

  @override
  String get emojis => 'Uttryckssymboler';

  @override
  String get unsupportedAndroidVersion =>
      'Inget stöd för denna version av Android';

  @override
  String get unsupportedAndroidVersionLong =>
      'Denna funktion kräver en senare version av Android.';

  @override
  String get youRejectedTheInvitation => 'Du avvisade inbjudan';

  @override
  String get youJoinedTheChat => 'Du gick med i chatten';

  @override
  String get youAcceptedTheInvitation => '👍 Du accepterade inbjudan';

  @override
  String youBannedUser(String user) {
    return 'Du förbjöd $user';
  }

  @override
  String youHaveWithdrawnTheInvitationFor(String user) {
    return 'Du har återkallat inbjudan till $user';
  }

  @override
  String youInvitedBy(String user) {
    return '📩 Du har blivit inbjuden av $user';
  }

  @override
  String youInvitedUser(String user) {
    return '📩 Du bjöd in $user';
  }

  @override
  String youKicked(String user) {
    return '👞 Du sparkade ut $user';
  }

  @override
  String youKickedAndBanned(String user) {
    return '🙅 Du sparkade ut och förbjöd $user';
  }

  @override
  String youUnbannedUser(String user) {
    return 'Du återkallade förbudet för $user';
  }

  @override
  String hasKnocked(String user) {
    return '$user har knackat';
  }

  @override
  String get usersMustKnock => 'Användare måste knacka';

  @override
  String get noOneCanJoin => 'Ingen kan gå med';

  @override
  String get knock => 'Knacka';

  @override
  String get users => 'Användare';

  @override
  String get storeInAndroidKeystore =>
      'Lagra i Androids nyckellagring (KeyStore)';

  @override
  String get storeInAppleKeyChain => 'Lagra i Apples nyckelkedja (KeyChain)';

  @override
  String get storeSecurlyOnThisDevice => 'Lagra säkert på denna enhet';

  @override
  String countFiles(int count) {
    return '$count filer';
  }

  @override
  String get user => 'Användare';

  @override
  String get custom => 'Anpassad';

  @override
  String get whyIsThisMessageEncrypted =>
      'Varför kan inte detta meddelande läsas?';

  @override
  String get noKeyForThisMessage =>
      'Detta kan hända om meddelandet skickades innan du loggade in på ditt konto i den här enheten.\n\nDet kan också vara så att avsändaren har blockerat din enhet eller att något gick fel med internetanslutningen.\n\nKan du läsa meddelandet i en annan session? I sådana fall kan du överföra meddelandet från den sessionen! Gå till Inställningar > Enhet och säkerställ att dina enheter har verifierat varandra. När du öppnar rummet nästa gång och båda sessionerna är i förgrunden, så kommer nycklarna att överföras automatiskt.\n\nVill du inte förlora nycklarna vid utloggning eller när du byter enhet? Säkerställ att du har aktiverat säkerhetskopiering för chatten i inställningarna.';

  @override
  String get newSpace => 'Nytt utrymme';

  @override
  String get doNotShowAgain => 'Visa inte igen';

  @override
  String wasDirectChatDisplayName(String oldDisplayName) {
    return 'Tom chatt (var $oldDisplayName)';
  }

  @override
  String get newSpaceDescription =>
      'Utrymmen möjliggör konsolidering av chattar och att bygga privata eller offentliga gemenskaper.';

  @override
  String get encryptThisChat => 'Kryptera denna chatt';

  @override
  String get disableEncryptionWarning =>
      'Av säkerhetsskäl kan du inte stänga av kryptering i en chatt där det tidigare aktiverats.';

  @override
  String get sorryThatsNotPossible => 'Det där är inte möjligt';

  @override
  String get reopenChat => 'Återöppna chatt';

  @override
  String get noBackupWarning =>
      'Varning! Om du inte aktiverar säkerhetskopiering av chattar så tappar du åtkomst till krypterade meddelanden. Det är rekommenderat att du aktiverar säkerhetskopiering innan du loggar ut.';

  @override
  String get noOtherDevicesFound => 'Inga andra enheter hittades';

  @override
  String fileIsTooBigForServer(String max) {
    return 'Gick inte att skicka! Servern stödjer endast bilagor upp till $max.';
  }

  @override
  String fileHasBeenSavedAt(String path) {
    return 'Filen har sparats i $path';
  }

  @override
  String get jumpToLastReadMessage => 'Hoppa till det senast lästa meddelandet';

  @override
  String get readUpToHere => 'Läs upp till hit';

  @override
  String get jump => 'Hoppa';

  @override
  String get openLinkInBrowser => 'Öppna länk i webbläsare';

  @override
  String get reportErrorDescription =>
      '😭 Åh nej. Något gick fel. Om du vill ian du rapportera denna bugg till utvecklarna.';

  @override
  String get report => 'rapportera';

  @override
  String get setColorTheme => 'Välj färgtema:';

  @override
  String get invite => 'Bjud in';

  @override
  String get inviteGroupChat => '📨 Gruppchattsinbjudan';

  @override
  String get invalidInput => 'Ogiltig input!';

  @override
  String wrongPinEntered(int seconds) {
    return 'Fel pin-kod inslagen! Försök igen om $seconds sekunder…';
  }

  @override
  String get pleaseEnterANumber => 'Vänligen ange ett nummer större än 0';

  @override
  String get archiveRoomDescription =>
      'Den här chatten kommer flyttas till arkivet. Andra användare kommer kunna se att du har lämnat chatten.';

  @override
  String get roomUpgradeDescription =>
      'Chatten kommer då att återskapas med den nya rumversionen. Alla medlemmar kommer bli påminda om att de måste byta till den nya chatten. Du kan läsa mer om rumversioner på https://spec.matrix.org/latest/rooms/';

  @override
  String get removeDevicesDescription =>
      'Du kommer att bli utloggad från den här enheten och kommer inte längre kunna få meddelanden.';

  @override
  String get banUserDescription =>
      'Användaren kommer bannlysas från chatten och kommer inte kunna gå med i chatten igen tills bannlysningen avslutas.';

  @override
  String get unbanUserDescription =>
      'Användaren kommer kunna gå med i chatten igen om den försöker.';

  @override
  String get kickUserDescription =>
      'Användaren sparkas ut ur chatten men bannlyses inte. I offentliga chattar kan användaren gå med igen när som helst.';

  @override
  String get makeAdminDescription =>
      'När du gör denna användare till administratör kommer du inte kunna ångra det eftersom de kommer ha samma behörigheter som du.';

  @override
  String get pushNotificationsNotAvailable =>
      'Aviseringar är inte tillgängligt';

  @override
  String get learnMore => 'Lär dig mer';

  @override
  String get yourGlobalUserIdIs => 'Ditt globala användar-ID är: ';

  @override
  String noUsersFoundWithQuery(String query) {
    return 'Tyvärr kunde ingen användare hittas med ”$query”. Vänligen kontrollera om du gjort ett stavfel.';
  }

  @override
  String get knocking => 'Knackar';

  @override
  String chatCanBeDiscoveredViaSearchOnServer(String server) {
    return 'Chatten kan upptäckas via sökfunktionen på $server';
  }

  @override
  String get searchChatsRooms => 'Sök efter #chattar, @användare…';

  @override
  String get nothingFound => 'Inget hittades…';

  @override
  String get groupName => 'Gruppnamn';

  @override
  String get createGroupAndInviteUsers =>
      'Skapa en grupp och bjud in användare';

  @override
  String get groupCanBeFoundViaSearch => 'Gruppen kan hittas genom sökning';

  @override
  String get wrongRecoveryKey =>
      'Tyvärr verkar detta inte vara den korrekta återställningsnyckeln.';

  @override
  String get commandHint_sendraw => 'Skicka rå json';

  @override
  String get databaseMigrationTitle => 'Databasen är optimerad';

  @override
  String get databaseMigrationBody =>
      'Var vänlig vänta. Detta kan ta en stund.';

  @override
  String get leaveEmptyToClearStatus => 'Lämna tom för att ta bort din status.';

  @override
  String get select => 'Ange val';

  @override
  String get searchForUsers => 'Sök efter @användare…';

  @override
  String get pleaseEnterYourCurrentPassword =>
      'Vänligen skriv ditt nuvarande lösenord';

  @override
  String get newPassword => 'Nytt lösenord';

  @override
  String get pleaseChooseAStrongPassword => 'Vänligen välj ett starkt lösenord';

  @override
  String get passwordsDoNotMatch => 'Lösenorden passar inte';

  @override
  String get passwordIsWrong => 'Det angivna lösenordet är fel';

  @override
  String get publicChatAddresses => 'Offentlig chatt-adress';

  @override
  String get createNewAddress => 'Skapa ny adress';

  @override
  String get joinSpace => 'Gå med i utrymme';

  @override
  String get publicSpaces => 'Offentliga utrymmen';

  @override
  String get addChatOrSubSpace => 'Lägg till chatt eller underutrymme';

  @override
  String get thisDevice => 'Denna enhet:';

  @override
  String get initAppError => 'Ett problem skedde när appen initierades';

  @override
  String searchIn(String chat) {
    return 'Sök i chatten \"$chat\"...';
  }

  @override
  String get searchMore => 'Sök mer...';

  @override
  String get gallery => 'Galleri';

  @override
  String get files => 'Filer';

  @override
  String sessionLostBody(String url, String error) {
    return 'Din session är förlorad. Vänligen rapportera detta fel till utvecklarna här: $url. Felmeddelandet är: $error';
  }

  @override
  String restoreSessionBody(String url, String error) {
    return 'Appen försöker nu få tillbaks din session från backupen. Vänligen rapportera detta problem till utvecklarna här: $url. Felmeddelandet är: $error';
  }

  @override
  String get sendReadReceipts => 'Skicka läskvitton';

  @override
  String get sendTypingNotificationsDescription =>
      'Andra deltagare i en diskussion kan se när du skriver.';

  @override
  String get sendReadReceiptsDescription =>
      'Andra deltagare i en diskussion kan se när du läst ett meddelande.';

  @override
  String get formattedMessages => 'Formaterade meddelanden';

  @override
  String get formattedMessagesDescription =>
      'Visa formaterat meddelandeinnehåll som fet stil med markdown.';

  @override
  String get verifyOtherUser => '🔐 Verifiera användaren';

  @override
  String get verifyOtherUserDescription =>
      'Om du verifierar en användare så kan du vara säker på vem du verkligen skriver till. 💪\n\nNär du påbörjar en verifiering så ser du och den andra användaren en popup-ruta i appen. I den rutan ser du ett antal tecken som du jämför med vad den andra användaren ser.\n\nDet bästa sättet att göra detta är att träffas fysiskt, eller genom att starta ett videosamtal. 👭';

  @override
  String get verifyOtherDevice => '🔐 Verifiera enhet';

  @override
  String get verifyOtherDeviceDescription =>
      'När du verifierar en enhet så kan era enheter utväxla nycklar, vilket förbättrar säkerheten. 💪 När du påbörjar en verifiering så ser du en popup-ruta på båda enheterna. I den rutan ser du ett antal tecken som du jämför med det som visas på den andra enheten. Det är bäst att ha båda enheterna till hands innan du påbörjar verifieringen. 🤳';

  @override
  String acceptedKeyVerification(String sender) {
    return '$sender accepterade nyckelverifieringen';
  }

  @override
  String canceledKeyVerification(String sender) {
    return '$sender avbröt nyckelverifieringen';
  }

  @override
  String completedKeyVerification(String sender) {
    return '$sender fullbordade nyckelverifieringen';
  }

  @override
  String isReadyForKeyVerification(String sender) {
    return '$sender är redo för nyckelverifiering';
  }

  @override
  String requestedKeyVerification(String sender) {
    return '$sender begärde nyckelverifiering';
  }

  @override
  String startedKeyVerification(String sender) {
    return '$sender påbörjade nyckelverifiering';
  }

  @override
  String get incomingMessages => 'Inkommande meddelanden';

  @override
  String get stickers => 'Klistermärken';

  @override
  String get discover => 'Upptäck';

  @override
  String get commandHint_ignore => 'Ignorera det givna matrix-ID:et';

  @override
  String get commandHint_unignore => 'Sluta ignorera det givna matrix-ID:et';

  @override
  String unreadChatsInApp(String appname, String unread) {
    return '$appname: $unread olästa chattar';
  }

  @override
  String get noDatabaseEncryption =>
      'Databaskryptering stöds inte på denna platform';

  @override
  String thereAreCountUsersBlocked(num count) {
    return 'Just nu är $count användare blockade.';
  }

  @override
  String goToSpace(Object space) {
    return 'Gå till utrymme:$space';
  }

  @override
  String get markAsUnread => 'Markera oläst';

  @override
  String userLevel(int level) {
    return '$level - Användare';
  }

  @override
  String moderatorLevel(int level) {
    return '$level - Moderator';
  }

  @override
  String adminLevel(int level) {
    return '$level - Admin';
  }

  @override
  String get changeGeneralChatSettings => 'Ändra allmäna chatt-inställningar';

  @override
  String get inviteOtherUsers => 'Bjud in andra användare till chatten';

  @override
  String get changeTheChatPermissions => 'Ändra chattbehörigheterna';

  @override
  String get changeTheVisibilityOfChatHistory =>
      'Ändra synligheten på chatt-historiken';

  @override
  String get changeTheCanonicalRoomAlias =>
      'Ändra den huvudsakliga offenliga chatt-adressen';

  @override
  String get sendRoomNotifications => 'Skicka en @rum notis';

  @override
  String get changeTheDescriptionOfTheGroup => 'Ändra beskrivningen på chatten';

  @override
  String get chatPermissionsDescription =>
      'Definiera vilket tillståndsnivå som krävs för vissa handlingar i chatten. Tillståndsnivåerna 0, 50 och 100 representerar ofta användare, moderatorer och admins, men vilken gradering som helst fungerar.';

  @override
  String updateInstalled(String version) {
    return '🎉 Uppdatering $version installerad!';
  }

  @override
  String get changelog => 'Ändringslogg';

  @override
  String updateAvailable(String version) {
    return 'Update $version available';
  }

  @override
  String get download => 'Download';

  @override
  String get sendCanceled => 'Skickande avbröts';

  @override
  String get loginWithMatrixId => 'Logga in med Matrix-ID';

  @override
  String get doesNotSeemToBeAValidHomeserver =>
      'Verkar inte vara en kompatibel hemserver. Fel URL?';

  @override
  String get calculatingFileSize => 'Beräknar filstorlek...';

  @override
  String get oneOfYourDevicesIsNotVerified =>
      'En av dina enheter är inte verifierade';

  @override
  String get noticeChatBackupDeviceVerification =>
      'Notis: När du ansluter alla dina enheter till chatt-backupen, är de automatiskt verifierade.';

  @override
  String get continueText => 'Fortsätt';

  @override
  String get blur => 'Blurra:';

  @override
  String get opacity => 'Opacitet:';

  @override
  String get setWallpaper => 'Ställ in bakgrundsbild';

  @override
  String get manageAccount => 'Hantera konto';

  @override
  String get noContactInformationProvided =>
      'Servern bistår inte med någon giltig kontaktinformation';

  @override
  String get contactServerAdmin => 'Kontakta server-admin';

  @override
  String get contactServerSecurity => 'Kontakta server-säkerheten';

  @override
  String get supportPage => 'Stödsida';

  @override
  String get serverInformation => 'Serverinformation:';

  @override
  String get name => 'Namn';

  @override
  String get version => 'Version';

  @override
  String get website => 'Hemsida';

  @override
  String get compress => 'Komprimera';

  @override
  String get boldText => 'Fetstilt';

  @override
  String get italicText => 'Kursiv';

  @override
  String get strikeThrough => 'Genomstryk';

  @override
  String get pleaseFillOut => 'Fyll i';

  @override
  String get invalidUrl => 'Ogiltig url';

  @override
  String get addLink => 'Lägg till länk';

  @override
  String get unableToJoinChat =>
      'Kunde inte gå med i chatten. Kanske har den andra parten redan stängt konversationen.';

  @override
  String get previous => 'Föregående';

  @override
  String get otherPartyNotLoggedIn =>
      'Den andra parten är för närvarande inte inloggad, och kan därför inte ta emot meddelanden!';

  @override
  String appWantsToUseForLogin(String server) {
    return 'Använd \'$server\' för att logga in';
  }

  @override
  String get appWantsToUseForLoginDescription =>
      'Du tillåter härmed appen och hemsidan att dela information om dig.';

  @override
  String get open => 'Öppna';

  @override
  String get waitingForServer => 'Väntar på server...';

  @override
  String get newChatRequest => '📩 Ny chatt förfrågan';

  @override
  String get contentNotificationSettings => 'Innehållsnotis-inställningar';

  @override
  String get generalNotificationSettings => 'Allmänna notis-inställningar';

  @override
  String get roomNotificationSettings => 'rumsnotis-inställningar';

  @override
  String get userSpecificNotificationSettings =>
      'Användarspecifika notis-inställningar';

  @override
  String get otherNotificationSettings => 'Andra notis-inställningar';

  @override
  String get notificationRuleContainsUserName => 'Innehåller Användarnamn';

  @override
  String get notificationRuleContainsUserNameDescription =>
      'Avisera användaren när ett meddelande innehåller deras användarnamn.';

  @override
  String get notificationRuleMaster => 'Tysta alla notiser';

  @override
  String get notificationRuleMasterDescription =>
      'Åsidosätter alla andra regler och tystar alla notiser.';

  @override
  String get notificationRuleSuppressNotices =>
      'Tysta automatiserade meddelanden';

  @override
  String get notificationRuleSuppressNoticesDescription =>
      'Tystar notiser från automatiserade klienter som robotar.';

  @override
  String get notificationRuleInviteForMe => 'Inbjudning till mig';

  @override
  String get notificationRuleInviteForMeDescription =>
      'Meddelar användaren när hen är inbjuden till ett rum.';

  @override
  String get notificationRuleMemberEvent => 'Medlemshändelse';

  @override
  String get notificationRuleMemberEventDescription =>
      'Tystar notiser för medlemshändelser.';

  @override
  String get notificationRuleIsUserMention => 'Användare nämns';

  @override
  String get notificationRuleIsUserMentionDescription =>
      'Meddelar användaren när hen är omnämnd i ett meddelande.';

  @override
  String get notificationRuleContainsDisplayName => 'Innehåller visningsnamn';

  @override
  String get notificationRuleContainsDisplayNameDescription =>
      'Meddelar användaren när ett meddelande innehåller hens visningsnamn.';

  @override
  String get notificationRuleIsRoomMention => 'Rum nämns';

  @override
  String get notificationRuleIsRoomMentionDescription =>
      'Meddelar användaren när ett rum omnämns.';

  @override
  String get notificationRuleRoomnotif => 'Rumsnotis';

  @override
  String get notificationRuleRoomnotifDescription =>
      'Meddelar användaren när ett meddelande innehåller \'@room\'.';

  @override
  String get notificationRuleTombstone => 'Gravsten';

  @override
  String get notificationRuleTombstoneDescription =>
      'Meddelar användaren om rums avaktiveringsmeddelanden.';

  @override
  String get notificationRuleReaction => 'Reaktion';

  @override
  String get notificationRuleReactionDescription =>
      'Tysta notiser för reaktioner.';

  @override
  String get notificationRuleRoomServerAcl => 'Rumserverns tillgångslista';

  @override
  String get notificationRuleRoomServerAclDescription =>
      'Tystar notiser från rumserverns tillgångslista (ACL).';

  @override
  String get notificationRuleSuppressEdits => 'Tysta ändringar';

  @override
  String get notificationRuleSuppressEditsDescription =>
      'Tystar notiser för redigerade meddelanden.';

  @override
  String get notificationRuleCall => 'Samtal';

  @override
  String get notificationRuleCallDescription =>
      'Meddelar användaren om samtal.';

  @override
  String get notificationRuleEncryptedRoomOneToOne =>
      'Krypterade rum en-till-en';

  @override
  String get notificationRuleEncryptedRoomOneToOneDescription =>
      'Meddelar användaren om meddelanden i krypterade en-till-en-rum.';

  @override
  String get notificationRuleRoomOneToOne => 'Rum en-till-en';

  @override
  String get notificationRuleRoomOneToOneDescription =>
      'Meddelar användaren om meddelanden i en-till-en-rum.';

  @override
  String get notificationRuleMessage => 'Meddelande';

  @override
  String get notificationRuleMessageDescription =>
      'Meddelar användaren om allmänna meddelanden.';

  @override
  String get notificationRuleEncrypted => 'Krypterade';

  @override
  String get notificationRuleEncryptedDescription =>
      'Meddelar användaren om meddelanden i krypterade rum.';

  @override
  String get notificationRuleJitsi => 'Jitsi';

  @override
  String get notificationRuleJitsiDescription =>
      'Meddelar användaren om Jitsi widget-händelser.';

  @override
  String get notificationRuleServerAcl => 'Tysta serverns åtkomstlista';

  @override
  String get notificationRuleServerAclDescription =>
      'Tystar notiser för händelser gällande serverns åtkomstlista.';

  @override
  String unknownPushRule(String rule) {
    return 'Okänd notisregel \'$rule\'';
  }

  @override
  String sentVoiceMessage(String sender, String duration) {
    return '🎙️ $duration - Röstmeddelande från $sender';
  }

  @override
  String get deletePushRuleCanNotBeUndone =>
      'Om du tar bort denna notisinställning kan det inte ångras.';

  @override
  String get more => 'Mer';

  @override
  String get shareKeysWith => 'Dela nycklar med...';

  @override
  String get shareKeysWithDescription =>
      'Vilka enheter borde litas på så att de kan läsa dina meddelanden i krypterade chattar?';

  @override
  String get allDevices => 'Alla enheter';

  @override
  String get crossVerifiedDevicesIfEnabled =>
      'Krossverifierade enheter om aktiverat';

  @override
  String get crossVerifiedDevices => 'Krossverifierade enheter';

  @override
  String get verifiedDevicesOnly => 'Endast verifierade enheter';

  @override
  String get takeAPhoto => 'Ta ett foto';

  @override
  String get recordAVideo => 'Spela in en video';

  @override
  String get optionalMessage => '(Valfritt) meddelande ...';

  @override
  String get notSupportedOnThisDevice => 'Stöds ej på denna enhet';

  @override
  String get enterNewChat => 'Gå med i ny chatt';

  @override
  String get approve => 'Godkänn';

  @override
  String get youHaveKnocked => 'Du har knackat på';

  @override
  String get pleaseWaitUntilInvited =>
      'Vänligen vänta tills någon från rummet bjuder in dig.';

  @override
  String get commandHint_logout => 'Logga ut från din nuvarande enhet';

  @override
  String get commandHint_logoutall => 'Logga ut från aktiva enheter';

  @override
  String get displayNavigationRail => 'Visa navigationsfält på mobil';

  @override
  String get customReaction => 'Anpassad reaktion';

  @override
  String get moreEvents => 'Fler händelser';

  @override
  String get showMore => 'Visa mer';

  @override
  String get showLess => 'Visa mindre';

  @override
  String get declineInvitation => 'Neka inbjudan';

  @override
  String get noMessagesYet => 'Inga meddelanden än';

  @override
  String get longPressToRecordVoiceMessage =>
      'Tryck långt för att spela in röstmeddelande.';

  @override
  String get pause => 'Pausa';

  @override
  String get resume => 'Fortsätt';

  @override
  String get removeFromSpaceDescription =>
      'Chatten tas bort från platsen men den syns fortfarande i din chattlista.';

  @override
  String countChats(int chats) {
    return '$chats chattar';
  }

  @override
  String spaceMemberOf(String spaces) {
    return 'Platsmedlem av $spaces';
  }

  @override
  String spaceMemberOfCanKnock(String spaces) {
    return 'Platsmedlem av $spaces kan knacka på';
  }

  @override
  String get startPoll => 'Starta omröstning';

  @override
  String get endPoll => 'Avsluta omröstning';

  @override
  String get answersVisible => 'Svar synliga';

  @override
  String get pollQuestion => 'Omröstningsfråga';

  @override
  String get answerOption => 'Svarsalternativ';

  @override
  String get addAnswerOption => 'Lägg till svarsalternativ';

  @override
  String get allowMultipleAnswers => 'Tillåt flera svar';

  @override
  String get pollHasBeenEnded => 'Omröstningen har avslutats';

  @override
  String countVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count röster',
      one: 'En röst',
    );
    return '$_temp0';
  }

  @override
  String get answersWillBeVisibleWhenPollHasEnded =>
      'Svar kommer synas när omröstningen har avslutats';

  @override
  String get replyInThread => 'Svara i tråd';

  @override
  String countReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count svar',
      one: 'Ett svar',
    );
    return '$_temp0';
  }

  @override
  String get thread => 'Tråd';

  @override
  String get backToMainChat => 'Tillbaka till huvudchatt';

  @override
  String get saveChanges => 'Spara ändringar';

  @override
  String get createSticker => 'Skapa sticker eller emoji';

  @override
  String get useAsSticker => 'Använd som sticker';

  @override
  String get useAsEmoji => 'Använd som emoji';

  @override
  String get stickerPackNameAlreadyExists => 'Stickerpaketets namn är upptaget';

  @override
  String get newStickerPack => 'Nytt stickerpaket';

  @override
  String get stickerPackName => 'Stickerpaketets namn';

  @override
  String get attribution => 'Attribution';

  @override
  String get skipChatBackup => 'Hoppa över säkerhetskopiering av chatten';

  @override
  String get skipChatBackupWarning =>
      'Är du säker? Att inte aktivera säkerhetskopiering av chattar kan du förlora tillgången till dina meddelanden om du byter enhet.';

  @override
  String get noMoreResultsFound => 'Inga fler resultat hittades';

  @override
  String chatSearchedUntil(String time) {
    return 'Sökte i chatten fram tills $time';
  }

  @override
  String get federationBaseUrl => 'Federation-bas-URL';

  @override
  String get clientWellKnownInformation => 'Information om klienten:';

  @override
  String get baseUrl => 'Bas-URL';

  @override
  String get identityServer => 'Identitetsserver:';

  @override
  String versionWithNumber(String version) {
    return 'Version: $version';
  }

  @override
  String get logs => 'Loggar';

  @override
  String get advancedConfigs => 'Avancerad konfiguration';

  @override
  String get advancedConfigurations => 'Avancerade konfigurationer';

  @override
  String get signIn => 'Logga in';

  @override
  String get createNewAccount => 'Skapa nytt konto';

  @override
  String get signUpGreeting =>
      'FluffyChat är decentraliserad! Välj en server där du vill skapa ditt konto och kom igång!';

  @override
  String get signInGreeting =>
      'Har du redan ett konto i Matrix? Välkommen tillbaka! Välj din hemserver och logga in.';

  @override
  String get theProcessWasCanceled => 'Processen blev avbruten.';

  @override
  String get join => 'Gå med';

  @override
  String get searchOrEnterHomeserverAddress =>
      'Sök eller ange hemserver-adress';

  @override
  String get matrixId => 'Matrix-ID';

  @override
  String get setPowerLevel => 'Ange styrkenivå';

  @override
  String get makeModerator => 'Gör till moderator';

  @override
  String get makeAdmin => 'Gör till admin';

  @override
  String get removeModeratorRights => 'Ta bort moderator-rättigheter';

  @override
  String get removeAdminRights => 'Ta bort admin-rättigheter';

  @override
  String get powerLevel => 'Styrkenivå';

  @override
  String get setPowerLevelDescription =>
      'Styrkenivåer avgör vad en medlem är tillåten att göra i rummet och är oftast mellan 0 till 100.';

  @override
  String get owner => 'Ägare';

  @override
  String get mute => 'Tysta';

  @override
  String get createNewChat => 'Skapa ny chatt';

  @override
  String get reset => 'Återställ';

  @override
  String get supportFluffyChat => 'Stöd FluffyChat';

  @override
  String get support => 'Stöd';

  @override
  String get setLowPriority => 'Sätt låg prioritet';

  @override
  String get unsetLowPriority => 'Ta bort låg prioritet';

  @override
  String get playSoundOnNotification => 'Spela ljud vid notis';

  @override
  String get addTag => 'Lägg till tagg';

  @override
  String get removeTag => 'Ta bort tagg';

  @override
  String get tagName => 'Taggnamn';

  @override
  String get createNewTag => 'Skapa ny tagg';

  @override
  String get hideRoomsInSpaces => 'Dölj rum som är i en plats';

  @override
  String get possibleByYou =>
      'Denna utgåva var endast möjlig tack vare ditt stöd. FluffyChat behålls gratis, öppen källkod, och helt gemenskapsdriven.';

  @override
  String get showThumbnailsInTimeline =>
      'Visa förhandsvisning av bilder och videor';

  @override
  String get appSubtitle => 'Säker [matrix]-kommunikation';

  @override
  String get appDescription =>
      'Kommunicera krypterat över det decentraliserade [matrix]-nätverket på ett enkelt och tillgängligt sätt för alla.';

  @override
  String get interactiveVerification => 'Interaktiv verifikation';

  @override
  String get interactiveVerificationDescription =>
      'Om ni är nära varandra eller kommunicerar genom en säker kanal kan nu verifiera alla enheter samtidigt genom att jämföra ett säkerhetsnummer eller emojis.';

  @override
  String countUnverifiedDevices(int count) {
    return '$count overifierade enheter i chatten.';
  }

  @override
  String get encryptedMessage => 'Krypterat meddelande';

  @override
  String get unencryptedMessage => 'Okrypterat meddelande';

  @override
  String get messageCanOnlyBeReadByUser =>
      'Ditt meddelande är totalsträckskrypterat och kan endast läsas av denna användare:';

  @override
  String get messageCanOnlyBeReadByUsers =>
      'Ditt meddelande är totalsträckskrypterat och kan endast läsas av följande användare:';

  @override
  String publicKey(String key) {
    return 'Offentlig nyckel: $key';
  }

  @override
  String get deviceIdentityKey => 'Enhetens identitetsnyckel';

  @override
  String get restoreBootstrapEmptyDevicesDescription =>
      'Vänligen ange ditt lösenfras eller återställnings nyckel för att verifiera denna enhet och få tillgång till din krypterade säkerhetskopiering.';

  @override
  String get restoreBootstrapDevicesDescription =>
      'Vänligen ta upp en av dina andra enheter för att verifiera denna session:';

  @override
  String get resetAccount => 'Återställ konto';

  @override
  String get restoreCryptoIdentity => 'Återställ krypto-identitet';

  @override
  String get resetCryptoIdentity => 'Nollställ krypto-identitet';

  @override
  String get setUpCryptoIdentity => 'Ställ in krypto-identitet';

  @override
  String get waitingForKeys =>
      'Väntar på nycklar... Vänligen behåll den andra enheten aktiv.';

  @override
  String get noKeysTransmitted =>
      'Inga nycklar överfördes. Vänligen försök igen.';

  @override
  String get unlock => 'Lås upp';

  @override
  String get openFile => 'Öppna fil';

  @override
  String get resetAccountWarning =>
      'När du återställer ditt konto blir du av med tillgången till dina gamla meddelanden för alltid. Alla dina nuvarande enheter kommer behöva verifiera igen. Gör bara detta om du inte har andra enheter kvar för att verifiera din session och du har blivit av med din återställningsnyckel och lösenfras!';

  @override
  String get newPassphraseDescription =>
      'FluffyChat använder helsträckskryptering. För att inte bli av med dina meddelanden, vänligen välj en stark lösenfras för att säkra din krypto-identitet och din krypterade säkerhetskopiering av meddelanden.';

  @override
  String get newPassphrase => 'Ny lösenfras';

  @override
  String get repeatPassphrase => 'Upprepa lösenfras';

  @override
  String get passphrasesMatch => 'Lösenfrasarna stämmer överens';

  @override
  String get passphraseLengthRequirement => 'Åtminstone 12 tecken långt.';

  @override
  String get passphraseUpperAndLowerCaseRequirement =>
      'Innehåller versaler och gemener.';

  @override
  String get passphraseSpecialCharactersRequirement =>
      'Innehåller specialtecken.';

  @override
  String get passphraseNumberRequirement => 'Innehåller ett nummer.';

  @override
  String get storeRecoveryKeyDescription =>
      'Vänligen anteckna din återställningsnyckel för att kunna återställa dina krypterade meddelanden och din krypto-identitet.';

  @override
  String get saveAsFile => 'Spara som fil';

  @override
  String get youAreReadyToStart => 'Du är redo att komma igång!';

  @override
  String get noUserKeyFound => 'Ingen användarnyckel hittat';

  @override
  String knownSince(String date) {
    return 'Känd sedan: $date';
  }

  @override
  String get unsignedDevice => 'Osignerad enhet';

  @override
  String get signedDevice => 'Signerad enhet';

  @override
  String get noCurve25519KeyFound => 'Ingen curve25519-nyckel hittad';

  @override
  String get messageNotDecryptable => 'Meddelande inte avkrypterbart';

  @override
  String get today => 'Idag';

  @override
  String get sending => 'Skickar';

  @override
  String get generatingThumbnail => 'Genererar förhandsvisning';

  @override
  String get encrypting => 'Krypterar';

  @override
  String get uploading => 'Laddar upp';

  @override
  String get edited => '(redigerad)';

  @override
  String get couldNotBeSent => 'Kunde inte skickas';

  @override
  String get yesterday => 'Igår';

  @override
  String get resetRecoveryKey => 'Återställ återställningsnyckel';

  @override
  String get pleaseEnter6Digits =>
      'Vänligen ange 6 siffror för att aktivera applåset.';

  @override
  String get disableAppLock => 'Avaktivera applås';

  @override
  String get disableAppLockAreYouSure =>
      'Är du säker på att du vill avaktivera applåset?';

  @override
  String get enableBiometrics => 'Aktivera biometrisk upplåsning';

  @override
  String get disableBiometrics => 'Avaktivera biometrisk upplåsning';

  @override
  String get biometricsDescription =>
      'Med biometrisk upplåsning kan du låsa upp appen med ditt ansikte eller fingeravtryck. Förmågorna beror på din enhet.';

  @override
  String get useAppLock => 'Använd applås';

  @override
  String get unlockWithBiometrics => 'Lås upp med biometrisk upplåsning';

  @override
  String get resetPin => 'Återställ pinkod';

  @override
  String forwardCountMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meddelanden',
      one: 'ett meddelande',
    );
    return 'Hoppa fram $_temp0?';
  }

  @override
  String get loadingMessages => 'Loading messages...';

  @override
  String get buildDoesNotSupportFirebase =>
      'This build does not support firebase cloud messaging.';

  @override
  String get unableToRegisterDeviceForFirebase =>
      'Unable to register device for firebase cloud messaging.';

  @override
  String get unifiedPushDistributors => 'Unified Push distributors:';

  @override
  String get doubleTapToReact => 'Double-tap to react';

  @override
  String get doubleTapToReactDescription =>
      'Double-tap a message to react instead of selecting text';

  @override
  String get doubleTapReaction => 'Double-tap reaction';

  @override
  String get shareCrashReports => 'Share crash reports';

  @override
  String get shareCrashReportsDescription =>
      'Automatically share crash reports with the developers?';

  @override
  String countActiveCallMembers(int count) {
    return '$count active call members';
  }

  @override
  String get enterCall => 'Enter call';

  @override
  String get videoCallsBetaWarning =>
      'Video calls are a beta feature. There might be bugs or unexpected behavior. We would be happy to hear about your feedback.';

  @override
  String get noDevicesFound => 'No devices found';

  @override
  String get incomingCall => 'Incoming call';

  @override
  String get videoCall => 'Video call';

  @override
  String get voiceCall => 'Voice call';

  @override
  String get missedCall => 'Missed call';

  @override
  String get callBack => 'Call back';

  @override
  String get hangUp => 'Hang up';

  @override
  String get waitingForParticipant => 'Waiting for participant...';

  @override
  String get decline => 'Decline';

  @override
  String get startCall => 'Start call';

  @override
  String get selectCamera => 'Select camera';

  @override
  String get selectMicrophone => 'Select microphone';

  @override
  String get selectSpeaker => 'Select speaker';

  @override
  String get toggleMicrophone => 'Toggle microphone';

  @override
  String get toggleCamera => 'Toggle camera';

  @override
  String get startScreensharing => 'Start screensharing';

  @override
  String get stopScreensharing => 'Stop screensharing';

  @override
  String get raiseHand => 'Raise hand';

  @override
  String get stopRaiseHand => 'Stop raise hand';

  @override
  String get preferSpeaker => 'Prefer speaker';

  @override
  String unexpectedErrorOccurded(String msg) {
    return 'Unfortunately, an unexpected error has occurred: $msg';
  }

  @override
  String incomingCallFrom(String user) {
    return 'Incoming call from $user';
  }

  @override
  String serverRespondedWithError(String error) {
    return 'The server has replied with an error message: $error';
  }

  @override
  String get sharedLocation => 'Shared location';

  @override
  String get pasteImage => 'Paste image';

  @override
  String get noImageInClipboard => 'No image in clipboard';

  @override
  String get doYouAlsoWantToBlock => 'Do you also want to block this user?';

  @override
  String get declineAndBlock => 'Decline and block';

  @override
  String senderHasInvitedYouToTheChat(String sender, String nameOrAlias) {
    return '$sender has invited you to the chat \'$nameOrAlias\'.';
  }

  @override
  String senderHasInvitedYouToTheSpace(String sender, String nameOrAlias) {
    return '$sender has invited you to the space \'$nameOrAlias\'.';
  }

  @override
  String senderMessage(String sender, String message) {
    return '$sender: $message';
  }
}
