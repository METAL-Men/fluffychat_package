// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:ui';

import 'package:matrix/matrix_api_lite/model/event_types.dart';
import 'package:matrix/matrix_api_lite/utils/logs.dart';

abstract class AppConfig {
  static String _applicationName = 'METAL Connect';
  static String get applicationName => _applicationName;
  static String? _applicationWelcomeMessage;

  static String? get applicationWelcomeMessage => _applicationWelcomeMessage;
  static String _defaultHomeserver = 'matrix.metal.men';
  static String get defaultHomeserver => _defaultHomeserver;
  static const Color chatColor = primaryColor;
  static Color? colorSchemeSeed = primaryColor;
  static const double messageFontSize = 16.0;
  static const bool allowOtherHomeservers = true;
  static const bool enableRegistration = true;

  // METAL: iOS app group shared by Runner and the Notification Service
  // Extension (app ios/*.entitlements). Upstream hard-codes
  // group.im.fluffychat.app for the database and its keychain key; iOS
  // refuses a group the app is not entitled to, and startup stops.
  static const String iosAppGroupId = 'group.men.metal.connect';

  // METAL: Auth0's custom domain. Sign-in is Auth0 SSO through Synapse; on
  // web, logout also ends the browser's Auth0 session there.
  static const String auth0Domain = 'login.metal.men';

  static const double spaceBorderRadius = 11.0;

  static const Color primaryColor = Color(0xFFC61130);
  static const Color primaryColorLight = Color(0xFF1E1E1E);
  static const Color secondaryColor = Color(0xFF1E1E1E);
  static const String metalApiUrl =
      'https://us-central1-metal-men-8caa8.cloudfunctions.net/api';
  static const String metalMatrixApiToken =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpYXQiOjE3MDQyODMxOTN9.RMgimP1rVYQIfTb031ikk74Z5jtGCgYvw4HZm-CaA10';
  static String _privacyUrl = 'https://metal.men/privacy-policy';

  static String get privacyUrl => _privacyUrl;
  static const String website = 'https://fluffychat.im';
  static const String enablePushTutorial =
      'https://ko-fi.com/post/How-can-I-get-Push-Notifications-without-Google-N7Q825URG6?fromEditor=true';
  static const String encryptionTutorial =
      'https://ko-fi.com/post/How-to-use-end-to-end-encryption-in-FluffyChat-A5O725WDR5';
  static const String howDoIGetStickersTutorial =
      'https://ko-fi.com/post/How-to-add-a-sticker-pack-to-FluffyChat-N4N01OXATI';
  static const String appId = 'men.metal.connect';
  static const String appOpenUrlScheme = 'men.metal';
  static String _webBaseUrl = 'https://connect.metal.men';
  static String get webBaseUrl => _webBaseUrl;
  static const String appSsoUrlScheme = 'im.fluffychat.auth';
  // Identifies the notification activation callback on Windows. Never change!
  static const String windowsNotificationGuid =
      '4894dfda-c70a-4ebc-b139-acae55f3988d';

  static const String sourceCodeUrl =
      'https://github.com/krille-chan/fluffychat';
  static const String supportUrl = 'https://metal.men/connect-app-help';
  static const String changelogUrl = 'https://fluffychat.im/changelog/';
  static const String latestReleaseApiUrl =
      'https://api.github.com/repos/krille-chan/fluffychat/releases/latest';
  static const String helpUrl =
      'https://ko-fi.com/post/How-can-I-support-FluffyChat-J2G325WE6I';

  static const Set<String> defaultReactions = {'👍', '❤️', '😂', '😮', '😢'};

  static final Uri newIssueUrl = Uri(
    scheme: 'https',
    host: 'github.com',
    path: '/krille-chan/fluffychat/issues/new',
  );
  // TODO - remove these statics after confirming they are not used anymore -- start
  static bool showEmojiPicker = true;
  static bool renderHtml = true;
  static bool hideRedactedEvents = true;
  static bool hideUnknownEvents = true;
  static bool separateChatTypes = false;
  static bool autoplayImages = true;
  static bool sendTypingNotifications = true;
  static bool sendPublicReadReceipts = true;
  static bool canInviteUsers = false;
  static bool canAddAccounts = false;
  static bool canCreateNewSpace = false;
  static bool showPublicSpaces = false;
  static bool allowQRCode = false;
  static bool canEncrypt = false;
  static bool allowCalling = false;
  static bool showAbout = false;
  static bool swipeRightToLeftToReply = true;
  static bool? sendOnEnter;
  static bool showPresences = true;
  static bool displayNavigationRail = false;
  static bool experimentalVoip = false;
  static const bool hideTypingUsernames = false;
  static const String inviteLinkPrefix = 'https://matrix.to/#/';
  static const String deepLinkPrefix = 'men.metal://chat/';
  static const String schemePrefix = 'matrix:';
  static const String metalMembersHiveBox = 'metalMembers';
  static const String pushNotificationsChannelId = 'connect_push';
  static const String pushNotificationsAppId = 'men.metal.connect';
  static const String pushNotificationsGatewayUrl =
      'https://sygnal.metal.men/_matrix/push/v1/notify';
  static const String pushNotificationsPusherFormat = 'content';
  static const String emojiFontName = 'Noto Emoji';
  static const String emojiFontUrl =
      'https://github.com/googlefonts/noto-emoji/';
  static const double borderRadius = 18.0;
  static const double columnWidth = 360.0;
  static bool spellCheck = false;
  // TODO - remove these statics after confirming they are not used anymore -- end
  static final Uri homeserverList = Uri(
    scheme: 'https',
    host: 'raw.githubusercontent.com',
    path: 'krille-chan/fluffychat/refs/heads/main/recommended_homeservers.json',
  );

  static void loadFromJson(Map<String, dynamic> json) {
    if (json['chat_color'] != null) {
      try {
        colorSchemeSeed = Color(json['chat_color']);
      } catch (e) {
        Logs().w(
          'Invalid color in config.json! Please make sure to define the color in this format: "0xffdd0000"',
          e,
        );
      }
    }
    if (json['application_name'] is String) {
      _applicationName = json['application_name'];
    }
    if (json['application_welcome_message'] is String) {
      _applicationWelcomeMessage = json['application_welcome_message'];
    }
    if (json['default_homeserver'] is String) {
      _defaultHomeserver = json['default_homeserver'];
    }
    if (json['privacy_url'] is String) {
      _webBaseUrl = json['privacy_url'];
    }
    if (json['web_base_url'] is String) {
      _privacyUrl = json['web_base_url'];
    }
    if (json['render_html'] is bool) {
      renderHtml = json['render_html'];
    }
    if (json['hide_redacted_events'] is bool) {
      hideRedactedEvents = json['hide_redacted_events'];
    }
    if (json['hide_unknown_events'] is bool) {
      hideUnknownEvents = json['hide_unknown_events'];
    }
  }

  static List<String> getListOfEventsToHide() {
    final eventsToHide = <String>[];
    eventsToHide.addAll([
      EventTypes.RoomAvatar,
      EventTypes.RoomCanonicalAlias,
      EventTypes.RoomJoinRules,
      EventTypes.GuestAccess,
      EventTypes.RoomMember,
      EventTypes.RoomName,
      EventTypes.RoomPowerLevels,
      EventTypes.RoomTopic,
      EventTypes.RoomCreate,
      EventTypes.HistoryVisibility,
    ]);

    return eventsToHide;
  }

  static const metalConnectEventUrl = 'https://metal.men/events';
  static const metalConnectMessageBoardUrl = 'https://message.metal.men/';
  static const metalConnectMediaUrl = 'https://media.metal.men/';
  static const metalConnectPhotosUrl = 'https://metal.men/photos';
  static const metalConnectSpeakerSuggestionUrl =
      'https://metal.men/suggest-speaker';
  static const metalConnectProfileManagerUrl =
      'https://metal.men/profile-manager';
  static const metalTalksUrl = 'https://metal.men/daily';
  static const saturdaySessionUrl = 'https://metal.men/saturday';
  static const suggestMemberUrl = 'https://metal.men/suggest-member';
  static const metalConnectMemberDirectory =
      'https://metal.men/member-directory';
  static const metalNewsUrl = 'https://metal.men/news';
  static const apexiveUrl = 'https://apexive.com/';
  static const restrictedPaths = <String>['newspace'];
  static String defaultRoutePath = '/rooms';
  static String metalConnectRoutePath = '/metal-connect';
  static const metalClient = 'men.metal';

  static final Uri crashReportEndpoint = Uri(
    scheme: 'https',
    host: 'crash.fluffy.chat',
  );

  static const String mainIsolatePortName = 'main_isolate';
  static const String pushIsolatePortName = 'push_isolate';
  static const String pushHelperCrashReportKey = 'push_helper_crash_report';

  static const String vodozemacVersion = '0.9.0';
}
