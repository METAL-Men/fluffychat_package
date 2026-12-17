// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for METAL's configuration of the FluffyChat fork.
//
// These pin today's values (fork tag v1.9.0-rc1) so that an upstream merge
// cannot silently change a server address, a storage key or a feature switch.
// Row ids (CFG-n) refer to docs/testing/metal-test-map.md in the app repo.

import 'dart:ui';

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/utils/account_bundles.dart';
import 'package:fluffychat/utils/account_config.dart';
import 'package:fluffychat/utils/client_manager.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every `AppSettings` name and the SharedPreferences key it is stored under,
/// recorded from v1.9.0-rc1. Existing installs have values saved under these
/// keys, so a renamed or removed key loses a member's saved choice.
const recordedSettingKeys = <String, String>{
  'textMessageMaxLength': 'textMessageMaxLength',
  'messagePreviewMaxLines': 'chat.fluffy.message_preview_max_lines',
  'audioRecordingNumChannels': 'audioRecordingNumChannels',
  'audioRecordingAutoGain': 'audioRecordingAutoGain',
  'audioRecordingEchoCancel': 'audioRecordingEchoCancel',
  'audioRecordingNoiseSuppress': 'audioRecordingNoiseSuppress',
  'audioRecordingBitRate': 'audioRecordingBitRate',
  'audioRecordingSamplingRate': 'audioRecordingSamplingRate',
  'showNoGoogle': 'chat.fluffy.show_no_google',
  'unifiedPushRegistered': 'chat.fluffy.unifiedpush.registered',
  'unifiedPushEndpoint': 'chat.fluffy.unifiedpush.endpoint',
  'pushNotificationsGatewayUrl': 'pushNotificationsGatewayUrl',
  'pushNotificationsPusherFormat': 'pushNotificationsPusherFormat',
  'renderHtml': 'chat.fluffy.renderHtml',
  'fontSizeFactor': 'chat.fluffy.font_size_factor',
  'hideRedactedEvents': 'chat.fluffy.hideRedactedEvents',
  'hideUnknownEvents': 'chat.fluffy.hideUnknownEvents',
  'autoplayImages': 'chat.fluffy.autoplay_images',
  'sendTypingNotifications': 'chat.fluffy.send_typing_notifications',
  'sendPublicReadReceipts': 'chat.fluffy.send_public_read_receipts',
  'swipeRightToLeftToReply': 'chat.fluffy.swipeRightToLeftToReply',
  'sendOnEnter': 'chat.fluffy.send_on_enter',
  'displayNavigationRail': 'chat.fluffy.display_navigation_rail',
  'experimentalVoip': 'chat.fluffy.experimental_voip',
  'shareKeysWith': 'chat.fluffy.share_keys_with_2',
  'noEncryptionWarningShown': 'chat.fluffy.no_encryption_warning_shown',
  'displayChatDetailsColumn': 'chat.fluffy.display_chat_details_column',
  'applicationName': 'chat.fluffy.application_name',
  'defaultHomeserver': 'chat.fluffy.default_homeserver',
  'colorSchemeSeedInt': 'chat.fluffy.color_scheme_seed',
  'emojiSuggestionLocale': 'emoji_suggestion_locale',
  'enableSoftLogout': 'chat.fluffy.enable_soft_logout',
  'spellCheck': 'chat.metalconnect.spell_check',
  'enableMatrixNativeOIDC': 'chat.fluffy.enable_matrix_native_oidc',
  'presetHomeserver': 'chat.fluffy.preset_homeserver',
  'welcomeText': 'chat.fluffy.welcome_text',
  'website': 'chat.fluffy.website_url',
  'logoUrl': 'chat.fluffy.logo_url',
  'privacyPolicy': 'chat.fluffy.privacy_policy_url',
  'tos': 'chat.fluffy.tos_url',
  'sendTimelineEventTimeout': 'chat.fluffy.send_timeline_event_timeout',
  'webNotificationSound': 'chat.fluffy.web_notification_sound',
  'chatFilter': 'chat.fluffy.chat_filter',
  'hideRoomsInSpaces': 'chat.fluffy.hideRoomsInSpaces',
  'showThumbnailsInTimeline': 'chat.fluffy.showThumbnailsInTimeline',
  // Added by upstream v2.11.6 (fork merge of 2026-12-09).
  'doubleTapToReact': 'chat.fluffy.double_tap_to_react',
  'doubleTapReaction': 'chat.fluffy.double_tap_reaction',
  'benchmarksInLogs': 'chat.fluffy.benchmarks_in_logs',
  'autoSendErrorReports': 'chat.fluffy.auto_send_eror_reports',
  'knownErrorHashes': 'chat.fluffy.known_crash_hashes',
  'checkForUpdates': 'chat.fluffy.check_for_updates',
  'lastUpdateCheckDate': 'chat.fluffy.last_update_check_date',
  'fallbackLiveKitInstance': 'chat.fluffy.fallback_live_kit_instance',
};

void main() {
  group('server and push identity', () {
    test('CFG-1 default homeserver is matrix.metal.men', () {
      expect(AppConfig.defaultHomeserver, 'matrix.metal.men');
    });

    test('CFG-2 push gateway, app id, channel and pusher format', () {
      expect(AppConfig.pushNotificationsAppId, 'men.metal.connect');
      expect(AppConfig.appId, 'men.metal.connect');
      expect(AppConfig.pushNotificationsChannelId, 'connect_push');
      expect(
        AppSettings.pushNotificationsGatewayUrl.defaultValue,
        'https://sygnal.metal.men/_matrix/push/v1/notify',
      );
      expect(
        AppSettings.pushNotificationsPusherFormat.defaultValue,
        'event_id_only',
      );
    });
  });

  group('feature switches', () {
    test('CFG-5 encryption and calling are off', () {
      expect(AppConfig.canEncrypt, isFalse);
      expect(AppConfig.allowCalling, isFalse);
    });

    test('CFG-6 native OIDC login is off by default', () {
      expect(AppSettings.enableMatrixNativeOIDC.defaultValue, isFalse);
    });

    test('CFG-23 soft logout (refresh tokens) is off by default', () {
      // 2.8 never asked for refresh tokens. With them, two web tabs share one
      // session and race on the rotating token, and the loser is logged out.
      expect(AppSettings.enableSoftLogout.defaultValue, isFalse);
    });

    test('CFG-7 redacted events are hidden by default', () {
      expect(AppSettings.hideRedactedEvents.defaultValue, isTrue);
    });

    test('CFG-9 spell check setting: METAL key, off by default', () {
      expect(AppSettings.spellCheck.key, 'chat.metalconnect.spell_check');
      expect(AppSettings.spellCheck.defaultValue, isFalse);
    });

    test('CFG-18 hidden upstream features stay hidden', () {
      expect(AppConfig.canInviteUsers, isFalse);
      expect(AppConfig.canAddAccounts, isFalse);
      expect(AppConfig.canCreateNewSpace, isFalse);
      expect(AppConfig.showAbout, isFalse);
      expect(AppConfig.restrictedPaths, ['newspace']);
    });
  });

  group('links and branding', () {
    test('CFG-10 website and privacy policy setting defaults', () {
      expect(AppSettings.website.defaultValue, 'https://connect.metal.men');
      expect(
        AppSettings.privacyPolicy.defaultValue,
        'https://metal.men/privacy-policy',
      );
    });

    test('CFG-11 support, privacy and web base URLs', () {
      expect(AppConfig.supportUrl, 'https://metal.men/connect-app-help');
      expect(AppConfig.privacyUrl, 'https://metal.men/privacy-policy');
      expect(AppConfig.webBaseUrl, 'https://connect.metal.men');
    });

    test('CFG-12 primary colour is METAL red', () {
      expect(AppConfig.primaryColor, const Color(0xFFC61130));
    });

    test('CFG-14 link scheme, deep-link prefix and route paths', () {
      expect(AppConfig.appOpenUrlScheme, 'men.metal');
      expect(AppConfig.deepLinkPrefix, 'men.metal://chat/');
      expect(AppConfig.defaultRoutePath, '/rooms');
      expect(AppConfig.metalConnectRoutePath, '/metal-connect');
    });

    test('CFG-17 METAL page URLs and backend base URL', () {
      expect(AppConfig.metalConnectEventUrl, 'https://metal.men/events');
      expect(
        AppConfig.metalConnectMessageBoardUrl,
        'https://message.metal.men/',
      );
      expect(AppConfig.metalConnectMediaUrl, 'https://media.metal.men/');
      expect(AppConfig.metalConnectPhotosUrl, 'https://metal.men/photos');
      expect(
        AppConfig.metalConnectSpeakerSuggestionUrl,
        'https://metal.men/suggest-speaker',
      );
      expect(
        AppConfig.metalConnectProfileManagerUrl,
        'https://metal.men/profile-manager',
      );
      expect(AppConfig.metalTalksUrl, 'https://metal.men/daily');
      expect(AppConfig.saturdaySessionUrl, 'https://metal.men/saturday');
      expect(AppConfig.suggestMemberUrl, 'https://metal.men/suggest-member');
      expect(
        AppConfig.metalConnectMemberDirectory,
        'https://metal.men/member-directory',
      );
      expect(AppConfig.metalNewsUrl, 'https://metal.men/news');
      expect(AppConfig.apexiveUrl, 'https://apexive.com/');
      expect(
        AppConfig.metalApiUrl,
        'https://us-central1-metal-men-8caa8.cloudfunctions.net/api',
      );
    });

    test('CFG-17 backend API token is set', () {
      // Compared as a bool so a failure can never print the token.
      expect(AppConfig.metalMatrixApiToken.isNotEmpty, isTrue);
    });

    test('CFG-19 application name is METAL Connect', () {
      expect(AppConfig.applicationName, 'METAL Connect');
    });
  });

  group('double tap to react (upstream v2.11.6 default)', () {
    // METAL takes upstream's default: nothing in setting_keys.dart differs
    // from v2.11.6 for these two settings.
    test('CFG-20 setting keys and declared defaults', () {
      expect(
        AppSettings.doubleTapToReact.key,
        'chat.fluffy.double_tap_to_react',
      );
      expect(AppSettings.doubleTapToReact.defaultValue, isFalse);
      expect(
        AppSettings.doubleTapReaction.key,
        'chat.fluffy.double_tap_reaction',
      );
      expect(AppSettings.doubleTapReaction.defaultValue, '❤️');
    });

    test('CFG-20 first run turns it on for mobile and off elsewhere', () async {
      // AppSettings.init (setting_keys.dart, "doubleTapToReact" block) writes
      // the value only when none is stored, so a member's own choice is kept.
      // PlatformInfos.isMobile is false on the test host, so only the
      // desktop branch (off) runs here.
      SharedPreferences.setMockInitialValues({});
      final store = await AppSettings.init(loadWebConfigFile: false);
      expect(
        store.getBool(AppSettings.doubleTapToReact.key),
        PlatformInfos.isMobile,
      );
      expect(AppSettings.doubleTapToReact.value, PlatformInfos.isMobile);
    });
  });

  group('storage keys that existing installs depend on', () {
    test('CFG-15 client namespace and account-bundle keys', () {
      expect(AppConfig.metalClient, 'men.metal');
      expect(ClientManager.clientNamespace, 'men.metal.store.clients');
      expect(accountBundlesType, 'men.metal.account_bundles');
    });

    test('CFG-15 every recorded AppSettings key is still stored under '
        'the same name', () {
      final currentKeys = {
        for (final setting in AppSettings.values) setting.name: setting.key,
      };
      // A merge may add settings. It must not rename or drop a recorded one.
      for (final recorded in recordedSettingKeys.entries) {
        expect(
          currentKeys,
          containsPair(recorded.key, recorded.value),
          reason: 'AppSettings.${recorded.key} moved or was removed',
        );
      }
    });

    test('CFG-15 no two AppSettings share a storage key', () {
      final keys = AppSettings.values.map((setting) => setting.key).toList();
      expect(keys.toSet().length, keys.length);
    });

    test('applicationName setting default, which names stored data', () {
      // Feeds the session-backup secure-storage key (init_with_restore.dart)
      // and, through PlatformInfos.appDisplayName, the first client's name,
      // the device name and the pusher name: changing it would orphan
      // existing installs' data.
      expect(AppSettings.applicationName.defaultValue, 'FluffyChat');
    });

    test('defaultHomeserver setting default', () {
      // AppConfig.defaultHomeserver (CFG-1) is the METAL one. This setting is
      // read only by the fork's own sign-in page; the pin exists so that a
      // change is noticed.
      expect(AppSettings.defaultHomeserver.defaultValue, 'matrix.org');
    });

    test('CFG-16 account-data key and member cache box name', () {
      expect(
        ApplicationAccountConfigExtension.accountDataKey,
        'men.metal.account_config',
      );
      expect(AppConfig.metalMembersHiveBox, 'metalMembers');
    });
  });
}
