// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class L10nTr extends L10n {
  L10nTr([String locale = 'tr']) : super(locale);

  @override
  String get editImage => 'Görseli düzenle';

  @override
  String get rotateLeft => 'Sola döndür';

  @override
  String get rotateRight => 'Sağa döndür';

  @override
  String get mirror => 'Yansıt';

  @override
  String get save => 'Kaydet';

  @override
  String get draw => 'Çiz';

  @override
  String get undo => 'Geri';

  @override
  String get clear => 'Temizle';

  @override
  String get eraser => 'Silgi';

  @override
  String get crop => 'Kırpmak';

  @override
  String get repeatPassword => 'Parolayı tekrarlayın';

  @override
  String get notAnImage => 'Bir resim dosyası değil.';

  @override
  String get remove => 'Kaldır';

  @override
  String get importNow => 'Şimdi içe aktar';

  @override
  String get importEmojis => 'İfadeleri İçe Aktar';

  @override
  String get importFromZipFile => '.zip dosyasından içe aktar';

  @override
  String get exportEmotePack => 'İfade paketini .zip olarak dışa aktar';

  @override
  String get replace => 'Değiştir';

  @override
  String get about => 'Hakkında';

  @override
  String aboutHomeserver(String homeserver) {
    return '$homeserver Hakkında';
  }

  @override
  String get accept => 'Kabul et';

  @override
  String acceptedTheInvitation(String username) {
    return '👍 $username katılma davetini kabul etti';
  }

  @override
  String get account => 'Hesap';

  @override
  String get accountsAndSettings => 'Hesap ve ayarlar';

  @override
  String activatedEndToEndEncryption(String username) {
    return '🔐 $username uçtan uca şifrelemeyi etkinleştirdi';
  }

  @override
  String get addEmail => 'E-posta ekle';

  @override
  String get confirmMatrixId =>
      'Hesabınızı silmek için lütfen Matrix kimliğinizi doğrulayın.';

  @override
  String supposedMxid(String mxid) {
    return 'Bu $mxid olmalıdır';
  }

  @override
  String get addToSpace => 'Alana ekle';

  @override
  String get admin => 'Yönetici';

  @override
  String get alias => 'takma ad';

  @override
  String get all => 'Tümü';

  @override
  String get commandHint_roomupgrade =>
      'Bu odayı belirtilen oda sürümüne yükseltin';

  @override
  String get commandHint_googly => 'Şaşkın gözler gönder';

  @override
  String get commandHint_cuddle => 'Kucaklama gönder';

  @override
  String get commandHint_hug => 'Sarılma gönder';

  @override
  String googlyEyesContent(String senderName) {
    return '$senderName size şaşkın gözler gönderiyor';
  }

  @override
  String cuddleContent(String senderName) {
    return '$senderName sizi kucaklıyor';
  }

  @override
  String hugContent(String senderName) {
    return '$senderName size sarılıyor';
  }

  @override
  String answeredTheCall(String senderName) {
    return '$senderName aramayı yanıtladı';
  }

  @override
  String get anyoneCanJoin => 'Herkes katılabilir';

  @override
  String get appLock => 'Uygulama kilidi';

  @override
  String get appLockDescription =>
      'Kullanılmadığında PIN kodu ile uygulamayı kilitle';

  @override
  String get archive => 'Arşiv';

  @override
  String get areGuestsAllowedToJoin =>
      'Misafir kullanıcıların katılmasına izin veriliyor mu?';

  @override
  String get areYouSure => 'Emin misiniz?';

  @override
  String get discardEdits =>
      'Kaydedilmemiş değişiklikleriniz var. Düzenlemeleriniz atılsın mı?';

  @override
  String get areYouSureYouWantToLogout =>
      'Oturumu açmak istediğinizden emin misiniz?';

  @override
  String get askSSSSSign =>
      'Diğer kişiyi imzalayabilmek için lütfen güvenli depolama parolanızı veya kurtarma anahtarınızı girin.';

  @override
  String askVerificationRequest(String username) {
    return '$username kişisinden gelen bu doğrulama isteği kabul edilsin mi?';
  }

  @override
  String get autoplayImages =>
      'Canlandırmalı çıkartmaları ve ifadeleri otomatik olarak oynat';

  @override
  String badServerLoginTypesException(
    String serverVersions,
    String supportedVersions,
  ) {
    return 'Ana sunucu aşağıdaki oturum açma türlerini destekliyor:\n$serverVersions\nAncak bu uygulama yalnızca aşağıdakileri destekliyor:\n$supportedVersions';
  }

  @override
  String get sendTypingNotifications => 'Yazma bildirimleri gönder';

  @override
  String get swipeRightToLeftToReply => 'Yanıtlamak için sağdan sola kaydır';

  @override
  String get sendOnEnter => 'Enter tuşu ile gönder';

  @override
  String get noMoreChatsFound => 'Başka sohbet bulunamadı...';

  @override
  String get noChatsFoundHere =>
      'Burada henüz sohbet bulunamadı. Aşağıdaki düğmeyi kullanarak biriyle yeni bir sohbet başlatın. ⤵️';

  @override
  String get unread => 'Okunmadı';

  @override
  String get space => 'Alan';

  @override
  String get banFromChat => 'Sohbetten engelle';

  @override
  String get banned => 'Engellendi';

  @override
  String bannedUser(String username, String targetName) {
    return '$username, $targetName kişisini engelledi';
  }

  @override
  String get blockDevice => 'Aygıtı Engelle';

  @override
  String get blocked => 'Engellendi';

  @override
  String get cancel => 'İptal';

  @override
  String cantOpenUri(String uri) {
    return '$uri URI\'si açılamıyor';
  }

  @override
  String get changeDeviceName => 'Aygıt adını değiştir';

  @override
  String changedTheChatAvatar(String username) {
    return '$username sohbet avatarını değiştirdi';
  }

  @override
  String changedTheChatDescription(Object username) {
    return '$username sohbet açıklamasını değiştirdi';
  }

  @override
  String changedTheChatName(Object username) {
    return '$username sohbet adını değiştirdi';
  }

  @override
  String changedTheChatPermissions(String username) {
    return '$username sohbet izinlerini değiştirdi';
  }

  @override
  String changedTheDisplaynameTo(String username, String displayname) {
    return '$username görünen adını \'$displayname\' olarak değiştirdi';
  }

  @override
  String changedTheGuestAccessRules(String username) {
    return '$username misafir erişim kurallarını değiştirdi';
  }

  @override
  String changedTheGuestAccessRulesTo(String username, String rules) {
    return '$username misafir erişim kurallarını değiştirdi: $rules';
  }

  @override
  String changedTheHistoryVisibility(String username) {
    return '$username geçmiş görünürlüğünü değiştirdi';
  }

  @override
  String changedTheHistoryVisibilityTo(String username, String rules) {
    return '$username geçmiş görünürlüğünü değiştirdi: $rules';
  }

  @override
  String changedTheJoinRules(String username) {
    return '$username katılım kurallarını değiştirdi';
  }

  @override
  String changedTheJoinRulesTo(String username, String joinRules) {
    return '$username katılım kurallarını değiştirdi: $joinRules';
  }

  @override
  String changedTheProfileAvatar(String username) {
    return '$username avatarını değiştirdi';
  }

  @override
  String changedTheRoomAliases(String username) {
    return '$username oda takma adlarını değiştirdi';
  }

  @override
  String changedTheRoomInvitationLink(String username) {
    return '$username davet bağlantısını değiştirdi';
  }

  @override
  String get changePassword => 'Parolayı değiştir';

  @override
  String get changeTheHomeserver => 'Ana sunucuyu değiştir';

  @override
  String get changeTheme => 'Tarzınızı değiştirin';

  @override
  String get changeTheNameOfTheGroup => 'Grubun adını değiştir';

  @override
  String get changeYourAvatar => 'Avatarınızı değiştirin';

  @override
  String get channelCorruptedDecryptError => 'Şifreleme bozuldu';

  @override
  String get chat => 'Sohbet';

  @override
  String get chatBackup => 'Sohbet yedekleme';

  @override
  String get chatDetails => 'Sohbet ayrıntıları';

  @override
  String get chats => 'Sohbetler';

  @override
  String get chooseAStrongPassword => 'Güçlü bir parola seçin';

  @override
  String get clearArchive => 'Arşivi temizle';

  @override
  String get close => 'Kapat';

  @override
  String get commandHint_markasdm =>
      'Verilen Matrix kimliği için doğrudan mesaj odası olarak işaretle';

  @override
  String get commandHint_markasgroup => 'Grup olarak işaretle';

  @override
  String get commandHint_ban => 'Verilen kullanıcıyı bu odadan yasaklayın';

  @override
  String get commandHint_clearcache => 'Önbelleği temizleyin';

  @override
  String get commandHint_create =>
      'Boş bir grup sohbeti oluşturun\nŞifrelemeyi devre dışı bırakmak için --no-encryption kullanın';

  @override
  String get commandHint_discardsession => 'Oturumu silin';

  @override
  String get commandHint_dm =>
      'Doğrudan sohbet başlatın\nŞifrelemeyi devre dışı bırakmak için --no-encryption kullanın';

  @override
  String get commandHint_html => 'HTML biçimli metin gönderin';

  @override
  String get commandHint_invite => 'Verilen kullanıcıyı bu odaya davet edin';

  @override
  String get commandHint_join => 'Verilen odaya katılın';

  @override
  String get commandHint_kick => 'Verilen kullanıcıyı bu odadan kaldırın';

  @override
  String get commandHint_leave => 'Bu odadan ayrılın';

  @override
  String get commandHint_me => 'Kendinizi tanımlayın';

  @override
  String get commandHint_myroomavatar =>
      'Bu oda için resminizi ayarlayın (mxc-uri ile)';

  @override
  String get commandHint_myroomnick => 'Bu oda için görünen adınızı ayarlayın';

  @override
  String get commandHint_op =>
      'Verilen kullanıcının güç seviyesini ayarlayın (öntanımlı: 50)';

  @override
  String get commandHint_plain => 'Biçimlendirilmemiş metin gönderin';

  @override
  String get commandHint_react => 'Tepki olarak yanıt gönderin';

  @override
  String get commandHint_send => 'Metin gönderin';

  @override
  String get commandHint_unban =>
      'Verilen kullanıcının bu odadaki yasağını kaldırın';

  @override
  String get commandInvalid => 'Komut geçersiz';

  @override
  String commandMissing(String command) {
    return '$command bir komut değil.';
  }

  @override
  String get compareEmojiMatch => 'Lütfen emojileri karşılaştırın';

  @override
  String get compareNumbersMatch => 'Lütfen sayıları karşılaştırın';

  @override
  String get configureChat => 'Sohbeti yapılandır';

  @override
  String get contactHasBeenInvitedToTheGroup => 'Kişi gruba davet edildi';

  @override
  String get contentHasBeenReported =>
      'İçerik, sunucu yöneticilerine bildirildi';

  @override
  String get copiedToClipboard => 'Panoya kopyalandı';

  @override
  String get copy => 'Kopyala';

  @override
  String get copyToClipboard => 'Panoya kopyala';

  @override
  String couldNotDecryptMessage(String error) {
    return 'Mesajın şifresi çözülemedi: $error';
  }

  @override
  String get checkList => 'Kontrol listesi';

  @override
  String countParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count katılımcı',
      one: '1 katılımcı',
    );
    return '$_temp0';
  }

  @override
  String countInvited(int count) {
    return '$count davet edildi';
  }

  @override
  String get create => 'Oluştur';

  @override
  String createdTheChat(String username) {
    return '💬 $username sohbeti oluşturdu';
  }

  @override
  String get createGroup => 'Grup oluştur';

  @override
  String get createNewSpace => 'Yeni alan';

  @override
  String get currentlyActive => 'Şu anda etkin';

  @override
  String get darkTheme => 'Koyu';

  @override
  String dateAndTimeOfDay(String date, String timeOfDay) {
    return '$date, $timeOfDay';
  }

  @override
  String get deactivateAccountWarning =>
      'Bu, kullanıcı hesabınızı devre dışı bırakacak. Bu geri alınamaz! Emin misiniz?';

  @override
  String get defaultPermissionLevel =>
      'Yeni kullanıcılar içi öntanımlı izin seviyesi';

  @override
  String get delete => 'Sil';

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteMessage => 'Mesajı sil';

  @override
  String get devices => 'Aygıtlar';

  @override
  String get displaynameHasBeenChanged => 'Görünen ad değiştirildi';

  @override
  String get downloadFile => 'Dosyayı indir';

  @override
  String get edit => 'Düzenle';

  @override
  String get editBlockedServers => 'Engellenen sunucuları düzenle';

  @override
  String get chatPermissions => 'Sohbet izinleri';

  @override
  String get editDisplayname => 'Görünen adı düzenle';

  @override
  String get editRoomAliases => 'Oda takma adlarını düzenle';

  @override
  String get editRoomAvatar => 'Oda avatarını düzenle';

  @override
  String get emoteExists => 'İfade zaten var!';

  @override
  String get emoteInvalid => 'Geçersiz ifade kısa kodu!';

  @override
  String get emoteKeyboardNoRecents =>
      'Son kullanılan ifadeler burada görünecek...';

  @override
  String get globalChatId => 'Genel sohbet kimliği';

  @override
  String get accessAndVisibility => 'Erişim ve görünürlük';

  @override
  String get accessAndVisibilityDescription =>
      'Bu sohbete kimlerin katılmasına izin verilir ve sohbet nasıl keşfedilebilir.';

  @override
  String get customEmojisAndStickers => 'Özel emojiler ve çıkartmalar';

  @override
  String get customEmojisAndStickersBody =>
      'Herhangi bir sohbette kullanılabilecek özel emojiler veya çıkartmalar ekleyin veya paylaşın.';

  @override
  String get emoteShortcode => 'İfade kısa kodu';

  @override
  String get emptyChat => 'Boş sohbet';

  @override
  String get enableEmotesGlobally =>
      'İfade paketini küresel olarak etkinleştir';

  @override
  String get enableEncryption => 'Şifrelemeyi etkinleştir';

  @override
  String get enableEncryptionWarning =>
      'Artık şifrelemeyi devre dışı bırakamayacaksınız. Emin misiniz?';

  @override
  String get encrypted => 'Şifreli';

  @override
  String get encryption => 'Şifreleme';

  @override
  String get encryptionNotEnabled => 'Şifreleme etkinleştirilmedi';

  @override
  String endedTheCall(String senderName) {
    return '$senderName aramayı sonlandırdı';
  }

  @override
  String get enterAnEmailAddress => 'Bir e-posta adresi girin';

  @override
  String errorObtainingLocation(String error) {
    return 'Konum alınırken hata oluştu: $error';
  }

  @override
  String get fontSize => 'Yazı tipi boyutu';

  @override
  String get forward => 'İlet';

  @override
  String get fromJoining => 'Katılmadan';

  @override
  String get fromTheInvitation => 'Davetten';

  @override
  String get group => 'Grup';

  @override
  String get chatDescription => 'Sohbet açıklaması';

  @override
  String get chatDescriptionHasBeenChanged => 'Sohbet açıklaması değişti';

  @override
  String get groups => 'Gruplar';

  @override
  String groupWith(String displayname) {
    return '$displayname ile grup';
  }

  @override
  String get guestsAreForbidden => 'Misafirlere izin verilmiyor';

  @override
  String get guestsCanJoin => 'Misafirler katılabilir';

  @override
  String hasWithdrawnTheInvitationFor(String username, String targetName) {
    return '$username, $targetName için daveti geri çekti';
  }

  @override
  String get help => 'Yardım';

  @override
  String get hideRedactedMessages => 'Düzenlenen mesajları gizle';

  @override
  String get hideRedactedMessagesBody =>
      'Birisi bir mesajı düzenlerse, bu mesaj artık sohbette görünmeyecektir.';

  @override
  String get hideInvalidOrUnknownMessageFormats =>
      'Geçersiz veya bilinmeyen mesaj biçimlerini gizle';

  @override
  String get block => 'Engelle';

  @override
  String get blockedUsers => 'Engellenen kullanıcılar';

  @override
  String get blockListDescription =>
      'Sizi rahatsız eden kullanıcıları engelleyebilirsiniz. Kişisel engelleme listenizdeki kullanıcılardan herhangi bir mesaj veya oda daveti alamazsınız.';

  @override
  String get blockUsername => 'Kullanıcı adını görmezden gel';

  @override
  String get iHaveClickedOnLink => 'Bağlantıya tıkladım';

  @override
  String get incorrectPassphraseOrKey => 'Yanlış parola veya kurtarma anahtarı';

  @override
  String get inviteContact => 'Kişi davet et';

  @override
  String inviteContactToGroup(String groupName) {
    return 'Kişiyi $groupName grubuna davet et';
  }

  @override
  String get noChatDescriptionYet => 'Daha sohbet açıklaması oluşturulmadı.';

  @override
  String get tryAgain => 'Tekrar deneyin';

  @override
  String get invalidServerName => 'Geçersiz sunucu adı';

  @override
  String get invited => 'Davet edildi';

  @override
  String get redactMessageDescription =>
      'Bu mesaj bu görüşmedeki herkes için düzenlenecek. Bu işlem geri alınamaz.';

  @override
  String get optionalRedactReason =>
      '(İsteğe bağlı) Bu mesajı düzenleme nedeni…';

  @override
  String invitedUser(String username, String targetName) {
    return '📩 $username, $targetName kişisini davet etti';
  }

  @override
  String get invitedUsersOnly => 'Sadece davet edilen kullanıcılar';

  @override
  String inviteText(String username, String link) {
    return '$username sizi FluffyChat\'e davet etti.\n1. fluffychat.im adresini ziyaret edin ve uygulamayı kurun \n2. Kaydolun veya oturum açın \n3. Davet bağlantısını açın: \n $link';
  }

  @override
  String get isTyping => 'yazıyor';

  @override
  String joinedTheChat(String username) {
    return '👋 $username sohbete katıldı';
  }

  @override
  String get joinRoom => 'Odaya katıl';

  @override
  String kicked(String username, String targetName) {
    return '👞 $username, $targetName kişisini attı';
  }

  @override
  String kickedAndBanned(String username, String targetName) {
    return '🙅 $username, $targetName kişisini attı ve engelledi';
  }

  @override
  String get kickFromChat => 'Sohbetten at';

  @override
  String lastActiveAgo(String localizedTimeShort) {
    return 'Son görülen: $localizedTimeShort';
  }

  @override
  String get leave => 'Ayrıl';

  @override
  String get leftTheChat => 'Sohbetten ayrıldı';

  @override
  String get lightTheme => 'Açık';

  @override
  String loadCountMoreParticipants(int count) {
    return '$count katılımcı daha yükle';
  }

  @override
  String get dehydrate => 'Oturumu dışa aktar ve aygıtı sil';

  @override
  String get dehydrateWarning =>
      'Bu eylem geri alınamaz. Yedekleme dosyasını güvenli bir şekilde sakladığınızdan emin olun.';

  @override
  String get hydrate => 'Yedekleme dosyasından geri yükle';

  @override
  String get loadingPleaseWait => 'Yükleniyor… Lütfen bekleyin.';

  @override
  String get loadMore => 'Daha fazla yükle…';

  @override
  String get locationDisabledNotice =>
      'Konum hizmetleri devre dışı. Lütfen konumunuzu paylaşabilmek için etkinleştirin.';

  @override
  String get locationPermissionDeniedNotice =>
      'Konum izni reddedildi. Lütfen konumunuzu paylaşabilmek için izin verin.';

  @override
  String get login => 'Oturum aç';

  @override
  String logInTo(String homeserver) {
    return '$homeserver üzerinde oturum aç';
  }

  @override
  String get logout => 'Oturumu kapat';

  @override
  String get mention => 'Bahset';

  @override
  String get messages => 'Mesajlar';

  @override
  String get messagesStyle => 'Mesajlar:';

  @override
  String get moderator => 'Moderatör';

  @override
  String get muteChat => 'Sohbeti sessize al';

  @override
  String get newChat => 'Yeni sohbet';

  @override
  String get newMessageInFluffyChat => '💬 FluffyChat\'te yeni mesaj';

  @override
  String get newVerificationRequest => 'Yeni doğrulama isteği!';

  @override
  String get next => 'İleri';

  @override
  String get no => 'Hayır';

  @override
  String get noConnectionToTheServer => 'Sunucuyla bağlantı yok';

  @override
  String get noEmotesFound => 'İfade bulunamadı. 😕';

  @override
  String get noEncryptionForPublicRooms =>
      'Şifrelemeyi yalnızca oda artık herkese açık olmadığında etkinleştirebilirsiniz.';

  @override
  String get noGoogleServicesWarning =>
      'Görünüşe göre cihazınızda Firebase Cloud Messaging yok. Buna rağmen bildirim almaya devam etmek için ntfy yüklemenizi öneriyoruz. ntfy veya başka bir Unified Push sağlayıcısı ile anlık bildirimlerinizi güvenli bir şekilde alabilirsiniz. ntfy\'ı PlayStore veya F-Droid\'den indirebilirsiniz.';

  @override
  String noMatrixServer(String server1, String server2) {
    return '$server1 matrix sunucusu değil, onun yerine $server2 kullanılsın mı?';
  }

  @override
  String get shareInviteLink => 'Davet bağlantısını paylaş';

  @override
  String get scanQrCode => 'QR kodunu tarayın';

  @override
  String get noPasswordRecoveryDescription =>
      'Henüz parolanızı kurtarmak için bir yol eklemediniz.';

  @override
  String get noPermission => 'İzin yok';

  @override
  String get noRoomsFound => 'Oda bulunamadı…';

  @override
  String get notifications => 'Bildirimler';

  @override
  String numUsersTyping(int count) {
    return '$count kullanıcı yazıyor…';
  }

  @override
  String get obtainingLocation => 'Konum alınıyor…';

  @override
  String get ok => 'Tamam';

  @override
  String get onlineKeyBackupEnabled =>
      'Çevrim içi anahtar yedekleme etkinleştirildi';

  @override
  String get oopsPushError =>
      'Tüh! Maalesef anlık bildirimlerini ayarlarken bir hata oluştu.';

  @override
  String get oopsSomethingWentWrong => 'Tüh, bir şeyler yanlış gitti…';

  @override
  String get openAppToReadMessages => 'Mesajları okumak için uygulamayı aç';

  @override
  String get openCamera => 'Kamerayı aç';

  @override
  String get oneClientLoggedOut =>
      'İstemcilerinizden birinin oturumu kapatıldı';

  @override
  String get addAccount => 'Hesap ekle';

  @override
  String get editBundlesForAccount => 'Bu hesap için paketleri düzenle';

  @override
  String get addToBundle => 'Pakete ekle';

  @override
  String get removeFromBundle => 'Bu paketten kaldır';

  @override
  String get bundleName => 'Paket adı';

  @override
  String get openInMaps => 'Haritalarda aç';

  @override
  String get link => 'Bağlantı';

  @override
  String get or => 'Veya';

  @override
  String get participant => 'Katılımcı';

  @override
  String get passphraseOrKey => 'parola veya kurtarma anahtarı';

  @override
  String get password => 'Parola';

  @override
  String get passwordForgotten => 'Parola unutuldu';

  @override
  String get passwordHasBeenChanged => 'Parola değiştirildi';

  @override
  String get passwordRecoverySettings => 'Parola kurtarma ayarları';

  @override
  String get passwordRecovery => 'Parola kurtarma';

  @override
  String get pin => 'Sabitle';

  @override
  String get pleaseChooseAPasscode => 'Lütfen bir geçiş kodu seçin';

  @override
  String get pleaseClickOnLink =>
      'Lütfen e-postadaki bağlantıya tıklayın ve devam edin.';

  @override
  String get pleaseEnterYourPassword => 'Lütfen parolanızı girin';

  @override
  String get pleaseEnterYourPin => 'Lütfen PIN kodunuzu girin';

  @override
  String get pleaseEnterYourUsername => 'Lütfen kullanıcı adınızı girin';

  @override
  String get pleaseFollowInstructionsOnWeb =>
      'Lütfen web sitesindeki talimatları izleyin ve \"İleri\" düğmesine dokunun.';

  @override
  String get privacy => 'Gizlilik';

  @override
  String get publicRooms => 'Herkese Açık Odalar';

  @override
  String get reason => 'Neden';

  @override
  String redactedBy(String username) {
    return '$username tarafından düzenlendi';
  }

  @override
  String redactedByBecause(String username, String reason) {
    return '$username tarafından \"$reason\" nedeniyle düzenlendi';
  }

  @override
  String redactedAnEvent(String username) {
    return '$username bir etkinliği düzenledi';
  }

  @override
  String get redactMessage => 'Mesajı düzenle';

  @override
  String get reject => 'Reddet';

  @override
  String rejectedTheInvitation(String username) {
    return '$username daveti reddetti';
  }

  @override
  String get removeAllOtherDevices => 'Diğer tüm aygıtları kaldır';

  @override
  String get unbanFromChat => 'Sohbet engelini kaldır';

  @override
  String get removeYourAvatar => 'Avatarınızı kaldırın';

  @override
  String get replaceRoomWithNewerVersion => 'Odayı yeni sürümle değiştir';

  @override
  String get reply => 'Yanıtla';

  @override
  String get reportMessage => 'Mesajı bildir';

  @override
  String get roomHasBeenUpgraded => 'Oda yükseltildi';

  @override
  String sendingFilesDoNotExit(int count) {
    return '$count dosya gönderiliyor... Lütfen çıkmayın!';
  }

  @override
  String get roomVersion => 'Oda sürümü';

  @override
  String get compressingVideo => 'Video sıkıştırılıyor...';

  @override
  String get saveFile => 'Dosyayı kaydet';

  @override
  String get search => 'Ara';

  @override
  String get security => 'Güvenlik';

  @override
  String get send => 'Gönder';

  @override
  String get sendAMessage => 'Bir mesaj gönder';

  @override
  String get sendAsText => 'Metin olarak gönder';

  @override
  String get sendAudio => 'Ses gönder';

  @override
  String get sendFile => 'Dosya gönder';

  @override
  String get sendImage => 'Resim gönder';

  @override
  String sendImages(int count) {
    return '$count görsel gönder';
  }

  @override
  String get sendMessages => 'Mesajları gönder';

  @override
  String get sendVideo => 'Video gönder';

  @override
  String sentAFile(String username) {
    return '📁 $username bir dosya gönderdi';
  }

  @override
  String sentAnAudio(String username) {
    return '🎤 $username bir ses gönderdi';
  }

  @override
  String sentAPicture(String username) {
    return '🖼️ $username bir resim gönderdi';
  }

  @override
  String sentASticker(String username) {
    return '😊 $username bir çıkartma gönderdi';
  }

  @override
  String sentAVideo(String username) {
    return '🎥 $username bir video gönderdi';
  }

  @override
  String sentCallInformations(String senderName) {
    return '$senderName arama bilgilerini gönderdi';
  }

  @override
  String get setAsCanonicalAlias => 'Ana takma ad olarak ayarla';

  @override
  String get setChatDescription => 'Sohbet açıklamasını ayarla';

  @override
  String get setStatus => 'Durumu ayarla';

  @override
  String get settings => 'Ayarlar';

  @override
  String get share => 'Paylaş';

  @override
  String sharedTheLocation(String username) {
    return '$username konumunu paylaştı';
  }

  @override
  String get shareLocation => 'Konumu paylaş';

  @override
  String get skip => 'Atla';

  @override
  String get sourceCode => 'Kaynak kodları';

  @override
  String get spaceName => 'Alan adı';

  @override
  String startedACall(String senderName) {
    return '$senderName bir arama başlattı';
  }

  @override
  String get status => 'Durum';

  @override
  String get statusExampleMessage => 'Bugün nasılsınız?';

  @override
  String get submit => 'Gönder';

  @override
  String get synchronizingPleaseWait => 'Eşzamanlanıyor… Lütfen bekleyin.';

  @override
  String synchronizingPleaseWaitCounter(String percentage) {
    return ' Senkronize ediliyor… ($percentage%)';
  }

  @override
  String get systemTheme => 'Sistem';

  @override
  String get theyDontMatch => 'Eşleşmediler';

  @override
  String get theyMatch => 'Eşleştiler';

  @override
  String get tooManyRequestsWarning =>
      'Çok fazla istek. Lütfen daha sonra tekrar deneyin!';

  @override
  String get tryToSendAgain => 'Tekrar göndermeyi deneyin';

  @override
  String unbannedUser(String username, String targetName) {
    return '$username, $targetName kişisinin engelini kaldırdı';
  }

  @override
  String get unblockDevice => 'Aygıtın Engellemesini Kaldır';

  @override
  String get unknownEncryptionAlgorithm => 'Bilinmeyen şifreleme algoritması';

  @override
  String unknownEvent(String type) {
    return 'Bilinmeyen etkinlik \'$type\'';
  }

  @override
  String get unmuteChat => 'Sohbeti sessizden çıkar';

  @override
  String get unpin => 'Sabitlemeyi kaldır';

  @override
  String userAndOthersAreTyping(String username, int count) {
    return '$username ve $count diğer kişi yazıyor…';
  }

  @override
  String userAndUserAreTyping(String username, String username2) {
    return '$username ve $username2 yazıyor…';
  }

  @override
  String userIsTyping(String username) {
    return '$username yazıyor…';
  }

  @override
  String userLeftTheChat(String username) {
    return '🚪 $username sohbetten ayrıldı';
  }

  @override
  String userSentUnknownEvent(String username, String type) {
    return '$username bir $type etkinliği gönderdi';
  }

  @override
  String get unverified => 'Doğrulanmadı';

  @override
  String get verified => 'Doğrulandı';

  @override
  String get verifyStart => 'Doğrulamayı Başlat';

  @override
  String get verifySuccess => 'Başarıyla doğrulandı!';

  @override
  String get verifyTitle => 'Diğer hesap doğrulanıyor';

  @override
  String get visibilityOfTheChatHistory => 'Sohbet geçmişi görünürlüğü';

  @override
  String get visibleForAllParticipants => 'Tüm katılımcılar için görünür';

  @override
  String get visibleForEveryone => 'Herkes için görünür';

  @override
  String get voiceMessage => 'Sesli mesaj';

  @override
  String get waitingPartnerAcceptRequest =>
      'Ortağın isteği kabul etmesi bekleniyor…';

  @override
  String get waitingPartnerEmoji => 'Ortağın emojiyi kabul etmesi bekleniyor…';

  @override
  String get waitingPartnerNumbers =>
      'Ortağın numaraları kabul etmesi bekleniyor…';

  @override
  String get warning => 'Uyarı!';

  @override
  String get weSentYouAnEmail => 'Size bir e-posta gönderdik';

  @override
  String get whoCanPerformWhichAction => 'Kim hangi eylemi gerçekleştirebilir';

  @override
  String get whoIsAllowedToJoinThisGroup => 'Bu gruba kimler katılabilir';

  @override
  String get whyDoYouWantToReportThis => 'Bunu neden bildirmek istiyorsunuz?';

  @override
  String get withTheseAddressesRecoveryDescription =>
      'Bu adresler ile parolanızı kurtarabilirsiniz.';

  @override
  String get writeAMessage => 'Bir mesaj yaz…';

  @override
  String get yes => 'Evet';

  @override
  String get you => 'Sen';

  @override
  String get youAreNoLongerParticipatingInThisChat =>
      'Artık bu sohbette katılımcı değilsiniz';

  @override
  String get yourPublicKey => 'Ortak anahtarınız';

  @override
  String get messageInfo => 'Mesaj bilgileri';

  @override
  String get time => 'Zaman';

  @override
  String get sender => 'Gönderen';

  @override
  String get openGallery => 'Galeriyi aç';

  @override
  String get removeFromSpace => 'Alandan kaldır';

  @override
  String get markAsRead => 'Okundu olarak işaretle';

  @override
  String get reportUser => 'Kullanıcıyı bildir';

  @override
  String reactedWith(String sender, String reaction) {
    return '$sender, $reaction ile tepki verdi';
  }

  @override
  String get pinMessage => 'Odaya sabitle';

  @override
  String get confirmEventUnpin =>
      'Etkinliğin sabitlemesini kalıcı olarak kaldırmak istediğinizden emin misiniz?';

  @override
  String get emojis => 'Emojiler';

  @override
  String get unsupportedAndroidVersion => 'Desteklenmeyen Android sürümü';

  @override
  String get unsupportedAndroidVersionLong =>
      'Bu özellik daha yeni bir Android sürümü gerektiriyor. Lütfen güncellemelere veya LineageOS desteğine bakın.';

  @override
  String get youRejectedTheInvitation => 'Daveti reddettiniz';

  @override
  String get youJoinedTheChat => 'Sohbete katıldınız';

  @override
  String get youAcceptedTheInvitation => '👍 Daveti kabul ettiniz';

  @override
  String youBannedUser(String user) {
    return '$user kullanıcısını yasakladınız';
  }

  @override
  String youHaveWithdrawnTheInvitationFor(String user) {
    return '$user için daveti geri çektiniz';
  }

  @override
  String youInvitedBy(String user) {
    return '📩 $user tarafından davet edildiniz';
  }

  @override
  String youInvitedUser(String user) {
    return '📩 $user kullanıcısını davet ettiniz';
  }

  @override
  String youKicked(String user) {
    return '👞 $user kullanıcısını attınız';
  }

  @override
  String youKickedAndBanned(String user) {
    return '🙅 $user kullanıcısını attınız ve yasakladınız';
  }

  @override
  String youUnbannedUser(String user) {
    return '$user kullanıcısının yasağını kaldırdınız';
  }

  @override
  String hasKnocked(String user) {
    return '🚪 $user tıklattı';
  }

  @override
  String get usersMustKnock => 'Kullanıcılar tıklatmalı';

  @override
  String get noOneCanJoin => 'Kimse katılamaz';

  @override
  String get knock => 'Tıklat';

  @override
  String get users => 'Kullanıcılar';

  @override
  String get storeInAndroidKeystore => 'Android KeyStore\'da sakla';

  @override
  String get storeInAppleKeyChain => 'Apple KeyChain\'de sakla';

  @override
  String get storeSecurlyOnThisDevice => 'Bu aygıtta güvenli bir şekilde sakla';

  @override
  String countFiles(int count) {
    return '$count dosya';
  }

  @override
  String get user => 'Kullanıcı';

  @override
  String get custom => 'Özel';

  @override
  String get whyIsThisMessageEncrypted => 'Bu mesaj neden okunamıyor?';

  @override
  String get noKeyForThisMessage =>
      'Bu durum, mesaj siz bu aygıtta hesabınızda oturum açmadan önce gönderildiyse meydana gelebilir.\n\nGönderenin aygıtınızı engellemiş olması veya internet bağlantısında bir sorun olması da mümkündür.\n\nMesajı başka bir oturumda okuyabiliyor musunuz? O zaman mesajı oradan aktarabilirsiniz! Ayarlar > Aygıtlar bölümüne gidin ve aygıtlarınızın birbirini doğruladığından emin olun. Odayı bir sonraki sefer açtığınızda ve her iki oturum da ön planda olduğunda, anahtarlar otomatik olarak iletilecektir.\n\nOturumu kapatırken veya aygıt değiştirirken anahtarları kaybetmek istemiyor musunuz? Ayarlarda sohbet yedeklemesini etkinleştirdiğinizden emin olun.';

  @override
  String get newSpace => 'Yeni alan';

  @override
  String get doNotShowAgain => 'Tekrar gösterme';

  @override
  String wasDirectChatDisplayName(String oldDisplayName) {
    return 'Boş sohbet ($oldDisplayName idi)';
  }

  @override
  String get newSpaceDescription =>
      'Alanlar, sohbetlerinizi birleştirmenize ve özel veya genel topluluklar oluşturmanıza olanak tanır.';

  @override
  String get encryptThisChat => 'Bu sohbeti şifrele';

  @override
  String get disableEncryptionWarning =>
      'Güvenlik nedeniyle, daha önce etkinleştirildiği bir sohbette şifrelemeyi devre dışı bırakamazsınız.';

  @override
  String get sorryThatsNotPossible => 'Üzgünüm... bu mümkün değil';

  @override
  String get reopenChat => 'Sohbeti yeniden aç';

  @override
  String get noBackupWarning =>
      'Uyarı! Sohbet yedeklemesini etkinleştirmezseniz, şifrelenen mesajlarınıza erişiminizi kaybedersiniz. Oturumu kapatmadan önce sohbet yedeklemesini etkinleştirmeniz önemle tavsiye edilir.';

  @override
  String get noOtherDevicesFound => 'Başka aygıt bulunamadı';

  @override
  String fileIsTooBigForServer(String max) {
    return 'Gönderilemiyor! Sunucu yalnızca $max değerine kadar olan ekleri destekliyor.';
  }

  @override
  String fileHasBeenSavedAt(String path) {
    return 'Dosya $path konumuna kaydedildi';
  }

  @override
  String get jumpToLastReadMessage => 'Son okunan mesaja atla';

  @override
  String get readUpToHere => 'Buraya kadar oku';

  @override
  String get jump => 'Atla';

  @override
  String get openLinkInBrowser => 'Bağlantıyı tarayıcıda aç';

  @override
  String get reportErrorDescription =>
      '😭 Olamaz. Bir şeyler yanlış gitti. İsterseniz bu hatayı geliştiricilere bildirebilirsiniz.';

  @override
  String get report => 'bildir';

  @override
  String get setColorTheme => 'Renk temasını ayarla:';

  @override
  String get invite => 'Davet et';

  @override
  String get inviteGroupChat => '📨 Grup sohbetine davet et';

  @override
  String get invalidInput => 'Geçersiz giriş!';

  @override
  String wrongPinEntered(int seconds) {
    return 'Yanlış PIN girildi! $seconds saniye sonra tekrar deneyin...';
  }

  @override
  String get pleaseEnterANumber => 'Lütfen 0\'dan büyük bir sayı girin';

  @override
  String get archiveRoomDescription =>
      'Sohbet arşive taşınacak. Diğer kullanıcıları sohbeti terk ettiğinizi görebilecek.';

  @override
  String get roomUpgradeDescription =>
      'Sohbet daha sonra yeni oda sürümüyle yeniden oluşturulacak. Tüm katılımcılara yeni sohbete geçmeleri gerektiği bildirilecek. Oda sürümleri hakkında daha fazla bilgiyi https://spec.matrix.org/latest/rooms/ adresinde bulabilirsiniz';

  @override
  String get removeDevicesDescription =>
      'Bu aygıttan çıkış yapacaksınız ve artık mesaj alamayacaksınız.';

  @override
  String get banUserDescription =>
      'Kullanıcı sohbetten yasaklanacak ve yasağı kaldırılana kadar sohbete tekrar giremeyecek.';

  @override
  String get unbanUserDescription =>
      'Kullanıcı denerse sohbete tekrar girebilecektir.';

  @override
  String get kickUserDescription =>
      'Kullanıcı sohbetten atılır ancak yasaklanmaz. Herkese açık sohbetlerde kullanıcı istediği zaman yeniden katılabilir.';

  @override
  String get makeAdminDescription =>
      'Bu kullanıcıyı yönetici yaptıktan sonra, sizinle aynı izinlere sahip olacağı için bunu geri alamayabilirsiniz.';

  @override
  String get pushNotificationsNotAvailable =>
      'Anlık bildirimler kullanılamıyor';

  @override
  String get learnMore => 'Daha fazla bilgi';

  @override
  String get yourGlobalUserIdIs => 'Genel kullanıcı kimliğiniz: ';

  @override
  String noUsersFoundWithQuery(String query) {
    return 'Ne yazık ki \"$query\" ile kullanıcı bulunamadı. Lütfen bir yazım hatası yapıp yapmadığınızı kontrol edin.';
  }

  @override
  String get knocking => 'Tıklat';

  @override
  String chatCanBeDiscoveredViaSearchOnServer(String server) {
    return 'Sohbet $server üzerinde aranarak keşfedilebilir';
  }

  @override
  String get searchChatsRooms => '#sohbetler, @kullanıcılar arayın...';

  @override
  String get nothingFound => 'Hiçbir şey bulunamadı...';

  @override
  String get groupName => 'Grup ismi';

  @override
  String get wrongRecoveryKey =>
      'Üzgünüm... bu doğru kurtarma anahtarı gibi görünmüyor.';

  @override
  String get commandHint_sendraw => 'Ham JSON gönder';

  @override
  String get databaseMigrationTitle => 'Veri tabanı iyileştirildi';

  @override
  String get databaseMigrationBody =>
      'Lütfen bekleyin. Bu biraz zaman alabilir.';

  @override
  String get leaveEmptyToClearStatus =>
      'Durumunuzu temizlemek için boş bırakın.';

  @override
  String get select => 'Seç';

  @override
  String get searchForUsers => '@kullanıcıları ara...';

  @override
  String get pleaseEnterYourCurrentPassword =>
      'Lütfen geçerli parolanızı girin';

  @override
  String get newPassword => 'Yeni parola';

  @override
  String get pleaseChooseAStrongPassword => 'Lütfen güçlü bir parola seçin';

  @override
  String get passwordsDoNotMatch => 'Parolalar eşleşmiyor';

  @override
  String get passwordIsWrong => 'Girdiğiniz parola yanlış';

  @override
  String get publicChatAddresses => 'Herkese açık sohbet adresleri';

  @override
  String get createNewAddress => 'Yeni adres oluştur';

  @override
  String get joinSpace => 'Alana katıl';

  @override
  String get publicSpaces => 'Herkese açık alanlar';

  @override
  String get thisDevice => 'Bu aygıt:';

  @override
  String get initAppError => 'Uygulama başlatılırken bir hata oluştu';

  @override
  String searchIn(String chat) {
    return '\"$chat\" sohbeti içinde ara...';
  }

  @override
  String get searchMore => 'Daha fazla ara...';

  @override
  String get gallery => 'Galeri';

  @override
  String get files => 'Dosyalar';

  @override
  String sessionLostBody(String url, String error) {
    return 'Oturumunuz kayboldu. Lütfen bu hatayı $url adresinde geliştiricilere bildirin. Hata mesajı: $error';
  }

  @override
  String restoreSessionBody(String url, String error) {
    return 'Uygulama şimdi oturumunuzu yedekten geri yüklemeye çalışıyor. Lütfen bu hatayı $url adresinde geliştiricilere bildirin. Hata mesajı: $error';
  }

  @override
  String get sendReadReceipts => 'Okundu bilgisi gönder';

  @override
  String get sendTypingNotificationsDescription =>
      'Sohbetteki diğer katılımcılar yeni bir mesaj yazdığınızı görebilir.';

  @override
  String get sendReadReceiptsDescription =>
      'Sohbetteki diğer katılımcılar bir mesajı okuduğunuzu görebilir.';

  @override
  String get formattedMessages => 'Biçimlendirilen mesajlar';

  @override
  String get formattedMessagesDescription =>
      'Markdown kullanarak kalın metin gibi zengin mesaj içeriğini görüntüle.';

  @override
  String get verifyOtherUser => '🔐 Diğer kullanıcıyı doğrula';

  @override
  String get verifyOtherUserDescription =>
      'Başka bir kullanıcıyı doğrularsanız, gerçekten kime yazdığınızı bildiğinizden emin olabilirsiniz. 💪\n\nBir doğrulama başlattığınızda, siz ve diğer kullanıcı uygulamada bir açılır pencere görecektir. Orada birbirinizle karşılaştırmanız gereken bir dizi emoji veya sayı göreceksiniz.\n\nBunu yapmanın en iyi yolu buluşmak veya bir görüntülü arama başlatmaktır. 👭';

  @override
  String get verifyOtherDevice => '🔐 Diğer aygıtı doğrula';

  @override
  String get verifyOtherDeviceDescription =>
      'Başka bir aygıtı doğruladığınızda, bu aygıtlar anahtarları değiş tokuş ederek genel güvenliğinizi artırır. 💪 Bir doğrulama başlattığınızda, her iki aygıttaki uygulamada bir açılır pencere görünecektir. Orada birbirleriyle karşılaştırmanız gereken bir dizi emoji veya sayı göreceksiniz. Doğrulamaya başlamadan önce her iki aygıtın da elinizin altında olması en iyisidir. 🤳';

  @override
  String acceptedKeyVerification(String sender) {
    return '$sender anahtar doğrulamayı kabul etti';
  }

  @override
  String canceledKeyVerification(String sender) {
    return '$sender anahtar doğrulamayı iptal etti';
  }

  @override
  String completedKeyVerification(String sender) {
    return '$sender anahtar doğrulamayı tamamladı';
  }

  @override
  String isReadyForKeyVerification(String sender) {
    return '$sender anahtar doğrulama için hazır';
  }

  @override
  String requestedKeyVerification(String sender) {
    return '$sender anahtar doğrulama istedi';
  }

  @override
  String startedKeyVerification(String sender) {
    return '$sender anahtar doğrulama başlattı';
  }

  @override
  String get incomingMessages => 'Gelen mesajlar';

  @override
  String get stickers => 'Çıkartmalar';

  @override
  String get discover => 'Keşfet';

  @override
  String get commandHint_ignore => 'Verilen matrix kimliğini görmezden gel';

  @override
  String get commandHint_unignore =>
      'Verilen matrix kimliğini görmezden gelmeyi iptal et';

  @override
  String unreadChatsInApp(String appname, String unread) {
    return '$appname: $unread okunmayan sohbet';
  }

  @override
  String get noDatabaseEncryption =>
      'Veri tabanı şifrelemesi bu platformda desteklenmiyor';

  @override
  String thereAreCountUsersBlocked(num count) {
    return 'Şu anda $count engellenen kullanıcı var.';
  }

  @override
  String get markAsUnread => 'Okunmadı olarak işaretle';

  @override
  String userLevel(int level) {
    return '$level - Kullanıcı';
  }

  @override
  String moderatorLevel(int level) {
    return '$level - Moderatör';
  }

  @override
  String adminLevel(int level) {
    return '$level - Yönetici';
  }

  @override
  String get changeGeneralChatSettings => 'Genel sohbet ayarlarını değiştir';

  @override
  String get inviteOtherUsers => 'Diğer kullanıcıları bu sohbete davet et';

  @override
  String get changeTheChatPermissions => 'Sohbet izinlerini değiştir';

  @override
  String get changeTheVisibilityOfChatHistory =>
      'Sohbet geçmişinin görünürlüğünü değiştir';

  @override
  String get changeTheCanonicalRoomAlias =>
      'Ana herkese açık sohbet adresini değiştir';

  @override
  String get sendRoomNotifications => '@oda bildirimleri gönder';

  @override
  String get changeTheDescriptionOfTheGroup => 'Sohbetin açıklamasını değiştir';

  @override
  String get chatPermissionsDescription =>
      'Bu sohbette belirli eylemler için hangi güç düzeyinin gerekli olduğunu tanımlayın. 0, 50 ve 100 güç düzeyleri genellikle kullanıcıları, moderatörleri ve yöneticileri temsil eder, ancak herhangi bir derecelendirme mümkündür.';

  @override
  String updateInstalled(String version) {
    return '🎉 Güncelleme $version kuruldu!';
  }

  @override
  String get changelog => 'Değişiklik günlüğü';

  @override
  String updateAvailable(String version) {
    return '$version güncellemesi kullanılabilir';
  }

  @override
  String get download => 'İndir';

  @override
  String get sendCanceled => 'Gönderme iptal edildi';

  @override
  String get loginWithMatrixId => 'Matrix kimliği ile oturum aç';

  @override
  String get doesNotSeemToBeAValidHomeserver =>
      'Uyumlu bir ana sunucu gibi görünmüyor. Yanlış URL mi?';

  @override
  String get calculatingFileSize => 'Dosya boyutu hesaplanıyor...';

  @override
  String get oneOfYourDevicesIsNotVerified =>
      'Aygıtlarınızdan biri doğrulanmadı';

  @override
  String get noticeChatBackupDeviceVerification =>
      'Not: Tüm aygıtlarınızı sohbet yedeklemesine bağladığınızda, otomatik olarak doğrulanırlar.';

  @override
  String get continueText => 'Devam et';

  @override
  String get blur => 'Bulanıklık:';

  @override
  String get opacity => 'Şeffaflık:';

  @override
  String get setWallpaper => 'Duvar kağıdı seç';

  @override
  String get manageAccount => 'Hesabı yönet';

  @override
  String get noContactInformationProvided =>
      'Sunucu geçerli bir iletişim bilgisi sunmadı';

  @override
  String get contactServerAdmin => 'Sunucu yöneticisiyle iletişime geçin';

  @override
  String get contactServerSecurity => 'Sunucu güvenliğiyle iletişime geçin';

  @override
  String get supportPage => 'Destek sayfası';

  @override
  String get serverInformation => 'Sunucu bilgisi:';

  @override
  String get name => 'İsim';

  @override
  String get version => 'Versiyon';

  @override
  String get website => 'Web sitesi';

  @override
  String get compress => 'Sıkıştırma';

  @override
  String get boldText => 'Kalın metin';

  @override
  String get italicText => 'İtalik metin';

  @override
  String get strikeThrough => 'Üstü çizili';

  @override
  String get pleaseFillOut => 'Lütfen doldurun';

  @override
  String get invalidUrl => 'Geçersiz url';

  @override
  String get addLink => 'Link ekle';

  @override
  String get unableToJoinChat =>
      'Sohbete girilemiyor. Belki başka birileri konuşmayı kapatmış olabilir.';

  @override
  String get previous => 'Önceki';

  @override
  String get otherPartyNotLoggedIn =>
      'Karşı taraf şu anda oturum açmamış, bu yüzden ileti alamıyor!';

  @override
  String appWantsToUseForLogin(String server) {
    return 'Oturum açmak için \'$server\' kullan';
  }

  @override
  String get appWantsToUseForLoginDescription =>
      'Bu işlemle uygulamanın ve web sitesinin sizinle ilgili bilgileri paylaşmasına izin vermiş olursunuz.';

  @override
  String get open => 'Aç';

  @override
  String get waitingForServer => 'Sunucu bekleniyor...';

  @override
  String get newChatRequest => '📩 Yeni sohbet isteği';

  @override
  String get contentNotificationSettings => 'İçerik bildirim ayarları';

  @override
  String get generalNotificationSettings => 'Genel bildirim ayarları';

  @override
  String get roomNotificationSettings => 'Oda bildirim ayarları';

  @override
  String get userSpecificNotificationSettings =>
      'Kullanıcıya özel bildirim ayarları';

  @override
  String get otherNotificationSettings => 'Diğer bildirim ayarları';

  @override
  String get notificationRuleContainsUserName => 'Kullanıcı Adını İçerir';

  @override
  String get notificationRuleContainsUserNameDescription =>
      'Bir ileti kullanıcı adınızı içerdiğinde sizi bilgilendirir.';

  @override
  String get notificationRuleMaster => 'Tüm bildirimleri sessize al';

  @override
  String get notificationRuleMasterDescription =>
      'Diğer tüm kuralları geçersiz kılar ve tüm bildirimleri kapatır.';

  @override
  String get notificationRuleSuppressNotices => 'Otomatik İletileri Bastır';

  @override
  String get notificationRuleSuppressNoticesDescription =>
      'Botlar gibi otomatik istemcilerden gelen bildirimleri bastırır.';

  @override
  String get notificationRuleInviteForMe => 'Bana Gelen Davet';

  @override
  String get notificationRuleInviteForMeDescription =>
      'Bir odaya davet edildiğinizde sizi bilgilendirir.';

  @override
  String get notificationRuleMemberEvent => 'Üyelik Olayı';

  @override
  String get notificationRuleMemberEventDescription =>
      'Üyelik olaylarına ilişkin bildirimleri bastırır.';

  @override
  String get notificationRuleIsUserMention => 'Kullanıcıdan Bahsedilmesi';

  @override
  String get notificationRuleIsUserMentionDescription =>
      'Bir iletide sizden doğrudan bahsedildiğinde sizi bilgilendirir.';

  @override
  String get notificationRuleContainsDisplayName => 'Görünen Adı İçerir';

  @override
  String get notificationRuleContainsDisplayNameDescription =>
      'Bir ileti görünen adınızı içerdiğinde sizi bilgilendirir.';

  @override
  String get notificationRuleIsRoomMention => 'Odadan Bahsedilmesi';

  @override
  String get notificationRuleIsRoomMentionDescription =>
      'Bir odadan bahsedildiğinde sizi bilgilendirir.';

  @override
  String get notificationRuleRoomnotif => 'Oda Bildirimi';

  @override
  String get notificationRuleRoomnotifDescription =>
      'Bir ileti \'@room\' içerdiğinde sizi bilgilendirir.';

  @override
  String get notificationRuleTombstone => 'Kapatılan Oda';

  @override
  String get notificationRuleTombstoneDescription =>
      'Oda kapatma iletileri hakkında sizi bilgilendirir.';

  @override
  String get notificationRuleReaction => 'Tepki';

  @override
  String get notificationRuleReactionDescription =>
      'Tepkilere ilişkin bildirimleri bastırır.';

  @override
  String get notificationRuleRoomServerAcl => 'Oda Sunucusu ACL';

  @override
  String get notificationRuleRoomServerAclDescription =>
      'Oda sunucusu erişim denetim listelerine (ACL) ilişkin bildirimleri bastırır.';

  @override
  String get notificationRuleSuppressEdits => 'Düzenlemeleri Bastır';

  @override
  String get notificationRuleSuppressEditsDescription =>
      'Düzenlenen iletilere ilişkin bildirimleri bastırır.';

  @override
  String get notificationRuleCall => 'Arama';

  @override
  String get notificationRuleCallDescription =>
      'Aramalar hakkında sizi bilgilendirir.';

  @override
  String get notificationRuleEncryptedRoomOneToOne => 'Şifreli Bire Bir Oda';

  @override
  String get notificationRuleEncryptedRoomOneToOneDescription =>
      'Şifreli bire bir odalardaki iletiler hakkında sizi bilgilendirir.';

  @override
  String get notificationRuleRoomOneToOne => 'Bire Bir Oda';

  @override
  String get notificationRuleRoomOneToOneDescription =>
      'Bire bir odalardaki iletiler hakkında sizi bilgilendirir.';

  @override
  String get notificationRuleMessage => 'İleti';

  @override
  String get notificationRuleMessageDescription =>
      'Genel iletiler hakkında sizi bilgilendirir.';

  @override
  String get notificationRuleEncrypted => 'Şifreli';

  @override
  String get notificationRuleEncryptedDescription =>
      'Şifreli odalardaki iletiler hakkında sizi bilgilendirir.';

  @override
  String get notificationRuleJitsi => 'Jitsi';

  @override
  String get notificationRuleJitsiDescription =>
      'Jitsi araç olayları hakkında sizi bilgilendirir.';

  @override
  String get notificationRuleServerAcl => 'Sunucu ACL Olaylarını Bastır';

  @override
  String get notificationRuleServerAclDescription =>
      'Sunucu ACL olaylarına ilişkin bildirimleri bastırır.';

  @override
  String unknownPushRule(String rule) {
    return 'Bilinmeyen anlık bildirim kuralı \'$rule\'';
  }

  @override
  String sentVoiceMessage(String sender, String duration) {
    return '🎙️ $duration - $sender kişisinden sesli ileti';
  }

  @override
  String get deletePushRuleCanNotBeUndone =>
      'Bu bildirim ayarını silerseniz bu işlem geri alınamaz.';

  @override
  String get more => 'Daha fazla';

  @override
  String get shareKeysWith => 'Anahtarları şununla paylaş...';

  @override
  String get shareKeysWithDescription =>
      'Şifreli sohbetlerde iletilerinizi okuyabilmeleri için hangi cihazlara güvenilsin?';

  @override
  String get allDevices => 'Tüm cihazlar';

  @override
  String get crossVerifiedDevicesIfEnabled =>
      'Etkinse çapraz doğrulanmış cihazlar';

  @override
  String get crossVerifiedDevices => 'Çapraz doğrulanmış cihazlar';

  @override
  String get verifiedDevicesOnly => 'Yalnızca doğrulanmış cihazlar';

  @override
  String get takeAPhoto => 'Fotoğraf çek';

  @override
  String get recordAVideo => 'Video kaydet';

  @override
  String get optionalMessage => '(İsteğe bağlı) ileti...';

  @override
  String get notSupportedOnThisDevice => 'Bu cihazda desteklenmiyor';

  @override
  String get enterNewChat => 'Yeni sohbete gir';

  @override
  String get approve => 'Onayla';

  @override
  String get youHaveKnocked => 'Kapıyı çaldınız';

  @override
  String get pleaseWaitUntilInvited =>
      'Lütfen odadan biri sizi davet edene kadar bekleyin.';

  @override
  String get commandHint_logout => 'Geçerli cihazınızda oturumu kapatın';

  @override
  String get commandHint_logoutall => 'Tüm etkin cihazlarda oturumu kapatın';

  @override
  String get displayNavigationRail => 'Mobilde gezinme çubuğunu göster';

  @override
  String get customReaction => 'Özel tepki';

  @override
  String get moreEvents => 'Daha fazla olay';

  @override
  String get showMore => 'Daha fazla göster';

  @override
  String get showLess => 'Daha az göster';

  @override
  String get declineInvitation => 'Daveti reddet';

  @override
  String get noMessagesYet => 'Henüz ileti yok';

  @override
  String get longPressToRecordVoiceMessage =>
      'Sesli ileti kaydetmek için basılı tutun.';

  @override
  String get pause => 'Duraklat';

  @override
  String get resume => 'Sürdür';

  @override
  String get removeFromSpaceDescription =>
      'Sohbet alandan kaldırılacak ancak sohbet listenizde görünmeye devam edecek.';

  @override
  String countChats(int chats) {
    return '$chats sohbet';
  }

  @override
  String spaceMemberOf(String spaces) {
    return '$spaces alanının üyesi';
  }

  @override
  String spaceMemberOfCanKnock(String spaces) {
    return '$spaces alanının üyeleri kapıyı çalabilir';
  }

  @override
  String get startPoll => 'Anket başlat';

  @override
  String get endPoll => 'Anketi bitir';

  @override
  String get answersVisible => 'Yanıtlar görünür';

  @override
  String get pollQuestion => 'Anket sorusu';

  @override
  String get answerOption => 'Yanıt seçeneği';

  @override
  String get addAnswerOption => 'Yanıt seçeneği ekle';

  @override
  String get allowMultipleAnswers => 'Birden çok yanıta izin ver';

  @override
  String get pollHasBeenEnded => 'Anket sona erdi';

  @override
  String startedAPoll(String username) {
    return '$username started a poll';
  }

  @override
  String votedInAPoll(String username) {
    return '$username voted in a poll';
  }

  @override
  String countVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oy',
      one: 'Bir oy',
    );
    return '$_temp0';
  }

  @override
  String get answersWillBeVisibleWhenPollHasEnded =>
      'Yanıtlar anket sona erdiğinde görünür olacak';

  @override
  String get replyInThread => 'Konu dizisinde yanıtla';

  @override
  String countReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yanıt',
      one: 'Bir yanıt',
    );
    return '$_temp0';
  }

  @override
  String get thread => 'Konu dizisi';

  @override
  String get backToMainChat => 'Ana sohbete dön';

  @override
  String get saveChanges => 'Değişiklikleri kaydet';

  @override
  String get createSticker => 'Çıkartma veya emoji oluştur';

  @override
  String get useAsSticker => 'Çıkartma olarak kullan';

  @override
  String get useAsEmoji => 'Emoji olarak kullan';

  @override
  String get stickerPackNameAlreadyExists => 'Bu çıkartma paketi adı zaten var';

  @override
  String get newStickerPack => 'Yeni çıkartma paketi';

  @override
  String get stickerPackName => 'Çıkartma paketi adı';

  @override
  String get attribution => 'Atıf';

  @override
  String get skipChatBackup => 'Sohbet yedeklemesini atla';

  @override
  String get skipChatBackupWarning =>
      'Emin misiniz? Sohbet yedeklemesini etkinleştirmezseniz cihazınızı değiştirdiğinizde iletilerinize erişimi kaybedebilirsiniz.';

  @override
  String get noMoreResultsFound => 'Başka sonuç bulunamadı';

  @override
  String chatSearchedUntil(String time) {
    return 'Sohbet $time tarihine kadar arandı';
  }

  @override
  String get federationBaseUrl => 'Federasyon Temel Adresi';

  @override
  String get clientWellKnownInformation => 'Client-Well-Known Bilgileri:';

  @override
  String get baseUrl => 'Temel Adres';

  @override
  String get identityServer => 'Kimlik Sunucusu:';

  @override
  String versionWithNumber(String version) {
    return 'Sürüm: $version';
  }

  @override
  String get logs => 'Günlükler';

  @override
  String get advancedConfigs => 'Gelişmiş Yapılandırmalar';

  @override
  String get advancedConfigurations => 'Gelişmiş yapılandırmalar';

  @override
  String get signIn => 'Oturum aç';

  @override
  String get createNewAccount => 'Yeni hesap oluştur';

  @override
  String get signUpGreeting =>
      'FluffyChat merkeziyetsizdir! Hesabınızı oluşturmak istediğiniz bir sunucu seçin ve başlayalım!';

  @override
  String get signInGreeting =>
      'Matrix\'te zaten bir hesabınız var mı? Tekrar hoş geldiniz! Ana sunucunuzu seçin ve oturum açın.';

  @override
  String get theProcessWasCanceled => 'İşlem iptal edildi.';

  @override
  String get searchOrEnterHomeserverAddress =>
      'Ana sunucu adresini arayın veya girin';

  @override
  String get matrixId => 'Matrix kimliği';

  @override
  String get setPowerLevel => 'Yetki düzeyini ayarla';

  @override
  String get makeModerator => 'Moderatör yap';

  @override
  String get makeAdmin => 'Yönetici yap';

  @override
  String get removeModeratorRights => 'Moderatör yetkilerini kaldır';

  @override
  String get removeAdminRights => 'Yönetici yetkilerini kaldır';

  @override
  String get powerLevel => 'Yetki düzeyi';

  @override
  String get setPowerLevelDescription =>
      'Yetki düzeyleri bir üyenin bu odada neler yapabileceğini belirler ve genellikle 0 ile 100 arasında değişir.';

  @override
  String get owner => 'Sahip';

  @override
  String get mute => 'Sessize al';

  @override
  String get createNewChat => 'Yeni sohbet oluştur';

  @override
  String get reset => 'Sıfırla';

  @override
  String get supportFluffyChat => 'FluffyChat\'i destekle';

  @override
  String get support => 'Destek';

  @override
  String get setLowPriority => 'Düşük öncelikli yap';

  @override
  String get unsetLowPriority => 'Düşük önceliği kaldır';

  @override
  String get playSoundOnNotification => 'Bildirimde ses çal';

  @override
  String get addTag => 'Etiket ekle';

  @override
  String get removeTag => 'Etiketi kaldır';

  @override
  String get tagName => 'Etiket adı';

  @override
  String get createNewTag => 'Yeni etiket oluştur';

  @override
  String get hideRoomsInSpaces => 'Bir alanda bulunan odaları gizle';

  @override
  String get possibleByYou =>
      'Bu sürüm yalnızca sizin desteğinizle mümkün oldu. FluffyChat ücretsiz, açık kaynaklı ve tamamen topluluk odaklı olmaya devam ediyor.';

  @override
  String get showThumbnailsInTimeline =>
      'Görsellerin ve videoların küçük resimlerini göster';

  @override
  String get appSubtitle => 'Güvenli [matrix] İletişimi';

  @override
  String get appDescription =>
      'Merkeziyetsiz [matrix] ağı üzerinden, herkes için kolay ve erişilebilir biçimde şifreli iletişim kurun.';

  @override
  String get interactiveVerification => 'Etkileşimli doğrulama';

  @override
  String get interactiveVerificationDescription =>
      'Yan yanaysanız veya güvenli bir kanal üzerinden iletişim kuruyorsanız, bir güvenlik numarasını veya emojileri karşılaştırarak tüm cihazları tek seferde doğrulayabilirsiniz.';

  @override
  String countUnverifiedDevices(int count) {
    return 'Sohbette $count doğrulanmamış cihaz var.';
  }

  @override
  String get encryptedMessage => 'Şifreli ileti';

  @override
  String get unencryptedMessage => 'Şifrelenmemiş ileti';

  @override
  String get messageCanOnlyBeReadByUser =>
      'İletiniz uçtan uca şifrelidir ve yalnızca şu kullanıcı tarafından okunabilir:';

  @override
  String get messageCanOnlyBeReadByUsers =>
      'İletiniz uçtan uca şifrelidir ve yalnızca şu kullanıcılar tarafından okunabilir:';

  @override
  String publicKey(String key) {
    return 'Açık anahtar: $key';
  }

  @override
  String get deviceIdentityKey => 'Cihaz kimlik anahtarı';

  @override
  String get restoreBootstrapEmptyDevicesDescription =>
      'Bu cihazı doğrulamak ve şifreli ileti yedeğinize erişmek için lütfen parolanızı veya kurtarma anahtarınızı girin.';

  @override
  String get restoreBootstrapDevicesDescription =>
      'Bu oturumu doğrulamak için lütfen diğer cihazlarınızdan birini seçin:';

  @override
  String get resetAccount => 'Hesabı sıfırla';

  @override
  String get restoreCryptoIdentity => 'Kripto Kimliğini Geri Yükle';

  @override
  String get resetCryptoIdentity => 'Kripto Kimliğini Sıfırla';

  @override
  String get setUpCryptoIdentity => 'Kripto Kimliğini Kur';

  @override
  String get waitingForKeys =>
      'Anahtarlar bekleniyor... Lütfen diğer cihazı etkin tutun.';

  @override
  String get noKeysTransmitted =>
      'Hiçbir anahtar aktarılmadı. Lütfen yeniden deneyin.';

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get openFile => 'Dosyayı aç';

  @override
  String get resetAccountWarning =>
      'Hesabınızı sıfırladığınızda eski iletilerinize erişiminizi kalıcı olarak kaybedersiniz. Mevcut tüm cihazlarınızın yeniden doğrulanması gerekir. Bu işlemi yalnızca oturumunuzu doğrulayacak başka cihazınız kalmadıysa ve kurtarma anahtarınızı ile parolanızı kaybettiyseniz yapın!';

  @override
  String get newPassphraseDescription =>
      'FluffyChat uçtan uca şifreleme kullanır. İletilerinizi kaybetmemek için lütfen kripto kimliğinizi ve şifreli ileti yedeğinizi korumak üzere güçlü bir parola seçin.';

  @override
  String get newPassphrase => 'Yeni parola';

  @override
  String get repeatPassphrase => 'Parolayı yinele';

  @override
  String get passphrasesMatch => 'Parolalar eşleşiyor';

  @override
  String get passphraseLengthRequirement => 'En az 12 karakter uzunluğunda.';

  @override
  String get passphraseUpperAndLowerCaseRequirement =>
      'Büyük ve küçük harf içeriyor.';

  @override
  String get passphraseSpecialCharactersRequirement =>
      'Özel karakter içeriyor.';

  @override
  String get passphraseNumberRequirement => 'Bir rakam içeriyor.';

  @override
  String get storeRecoveryKeyDescription =>
      'Şifreli iletilerinizi ve kripto kimliğinizi geri yükleyebilmek için lütfen kurtarma anahtarınızı not edin.';

  @override
  String get saveAsFile => 'Dosya olarak kaydet';

  @override
  String get youAreReadyToStart => 'Başlamaya hazırsınız!';

  @override
  String get noUserKeyFound => 'Kullanıcı anahtarı bulunamadı';

  @override
  String knownSince(String date) {
    return 'Şu tarihten beri biliniyor: $date';
  }

  @override
  String get unsignedDevice => 'İmzalanmamış cihaz';

  @override
  String get signedDevice => 'İmzalanmış cihaz';

  @override
  String get noCurve25519KeyFound => 'curve25519 anahtarı bulunamadı';

  @override
  String get messageNotDecryptable => 'İletinin şifresi çözülemiyor';

  @override
  String get today => 'Bugün';

  @override
  String get sending => 'Gönderiliyor';

  @override
  String get generatingThumbnail => 'Küçük resim oluşturuluyor';

  @override
  String get encrypting => 'Şifreleniyor';

  @override
  String get uploading => 'Yükleniyor';

  @override
  String get edited => '(düzenlendi)';

  @override
  String get couldNotBeSent => 'Gönderilemedi';

  @override
  String get yesterday => 'Dün';

  @override
  String get resetRecoveryKey => 'Kurtarma anahtarını sıfırla';

  @override
  String get pleaseEnter6Digits =>
      'Uygulama kilidini etkinleştirmek için lütfen 6 haneli bir sayı girin.';

  @override
  String get disableAppLock => 'Uygulama kilidini devre dışı bırak';

  @override
  String get disableAppLockAreYouSure =>
      'Uygulama kilidini devre dışı bırakmak istediğinizden emin misiniz?';

  @override
  String get enableBiometrics => 'Biyometrik kimlik doğrulamayı etkinleştir';

  @override
  String get disableBiometrics =>
      'Biyometrik kimlik doğrulamayı devre dışı bırak';

  @override
  String get biometricsDescription =>
      'Biyometrik kimlik doğrulamayla uygulamanın kilidini yüzünüz veya parmak izinizle açabilirsiniz. Olanaklar cihazınıza bağlıdır.';

  @override
  String get useAppLock => 'Uygulama kilidini kullan';

  @override
  String get unlockWithBiometrics => 'Biyometrik kimlik doğrulamayla kilidi aç';

  @override
  String get resetPin => 'PIN\'i sıfırla';

  @override
  String forwardCountMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ileti',
      one: 'Bir ileti',
    );
    return '$_temp0 iletilsin mi?';
  }

  @override
  String get loadingMessages => 'İletiler yükleniyor...';

  @override
  String get buildDoesNotSupportFirebase =>
      'Bu derleme Firebase Cloud Messaging\'i desteklemiyor.';

  @override
  String get unableToRegisterDeviceForFirebase =>
      'Cihaz Firebase Cloud Messaging için kaydedilemiyor.';

  @override
  String get unifiedPushDistributors => 'Unified Push dağıtıcıları:';

  @override
  String get doubleTapToReact => 'Tepki vermek için iki kez dokun';

  @override
  String get doubleTapToReactDescription =>
      'Metin seçmek yerine tepki vermek için bir iletiye iki kez dokunun';

  @override
  String get doubleTapReaction => 'İki kez dokunma tepkisi';

  @override
  String get shareCrashReports => 'Çökme raporlarını paylaş';

  @override
  String get shareCrashReportsDescription =>
      'Çökme raporları geliştiricilerle otomatik olarak paylaşılsın mı?';

  @override
  String countActiveCallMembers(int count) {
    return '$count etkin arama katılımcısı';
  }

  @override
  String get enterCall => 'Aramaya katıl';

  @override
  String get videoCallsBetaWarning =>
      'Görüntülü aramalar beta aşamasında bir özelliktir. Hatalar veya beklenmedik davranışlar olabilir. Geri bildiriminizi duymaktan memnuniyet duyarız.';

  @override
  String get noDevicesFound => 'Cihaz bulunamadı';

  @override
  String get incomingCall => 'Gelen arama';

  @override
  String get videoCall => 'Görüntülü arama';

  @override
  String get voiceCall => 'Sesli arama';

  @override
  String get missedCall => 'Cevapsız arama';

  @override
  String get callBack => 'Geri ara';

  @override
  String get hangUp => 'Aramayı sonlandır';

  @override
  String get waitingForParticipant => 'Katılımcı bekleniyor...';

  @override
  String get decline => 'Reddet';

  @override
  String get startCall => 'Arama başlat';

  @override
  String get selectCamera => 'Kamera seç';

  @override
  String get selectMicrophone => 'Mikrofon seç';

  @override
  String get selectSpeaker => 'Hoparlör seç';

  @override
  String get toggleMicrophone => 'Mikrofonu aç/kapat';

  @override
  String get toggleCamera => 'Kamerayı aç/kapat';

  @override
  String get startScreensharing => 'Ekran paylaşımını başlat';

  @override
  String get stopScreensharing => 'Ekran paylaşımını durdur';

  @override
  String get raiseHand => 'El kaldır';

  @override
  String get stopRaiseHand => 'Eli indir';

  @override
  String get preferSpeaker => 'Hoparlörü tercih et';

  @override
  String unexpectedErrorOccurded(String msg) {
    return 'Ne yazık ki beklenmeyen bir hata oluştu: $msg';
  }

  @override
  String incomingCallFrom(String user) {
    return '$user kişisinden gelen arama';
  }

  @override
  String serverRespondedWithError(String error) {
    return 'Sunucu bir hata iletisiyle yanıt verdi: $error';
  }

  @override
  String get sharedLocation => 'Paylaşılan konum';

  @override
  String get pasteImage => 'Görsel yapıştır';

  @override
  String get noImageInClipboard => 'Panoda görsel yok';

  @override
  String get doYouAlsoWantToBlock =>
      'Bu kullanıcıyı da engellemek istiyor musunuz?';

  @override
  String get declineAndBlock => 'Reddet ve engelle';

  @override
  String senderHasInvitedYouToTheChat(String sender, String nameOrAlias) {
    return '$sender sizi \'$nameOrAlias\' sohbetine davet etti.';
  }

  @override
  String senderHasInvitedYouToTheSpace(String sender, String nameOrAlias) {
    return '$sender sizi \'$nameOrAlias\' alanına davet etti.';
  }

  @override
  String senderMessage(String sender, String message) {
    return '$sender: $message';
  }

  @override
  String get add => 'Add';

  @override
  String willBeCreatedInSpace(String space) {
    return 'Will be created in space $space.';
  }

  @override
  String get newGroup => 'New group';

  @override
  String get spoiler => 'Spoiler';

  @override
  String get groupNameHint => 'Cupcake fan club';
}
