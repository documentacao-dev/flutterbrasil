// Copyright 2026, the Flutter authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:site_shared/components/layout/banner.dart' show BannerContent;
import 'package:site_shared/layouts.dart';

import '../components/layout/banner.dart';
import '../components/layout/footer.dart';
import '../components/layout/header.dart';
import '../components/pages/consultants_cookie_snack.dart';
import '../utils/asset_utils.dart';
import '../utils/data_utils.dart';

/// Base layout for pages on `flutter.dev`.
class DefaultLayout extends DashLayout {
  const DefaultLayout();

  @override
  Pattern get name => 'default';

  @override
  String get siteHost => 'flutter.dev';

  @override
  String get iconUrl => '/images/favicon.png';

  @override
  String get iconUrlApple => '/images/favicon.png';

  @override
  String get twitterSiteTag => '@flutterdev';

  @override
  String get twitterDefaultImageUrl => '/images/flutter-logo-sharing.png';

  @override
  String get tagManagerId => 'GTM-ND4LWWZ';

  /// CSS classes to include on the document `<body>` element by default.
  List<String> get defaultBodyTags => const [];

  @override
  List<String> get defaultBodyClasses => defaultBodyTags;

  @override
  bool get supportsDarkMode => false;

  @override
  bool get includeSkipToMain => false;

  @override
  bool get includeGtmNoscript => false;

  @override
  bool get omitDefaultTwitterImage => true;

  @override
  String get cookieNotificationCategory => '2A';

  @override
  String? get googleSiteVerification =>
      'HFqxhSbf9YA_0rBglNLzDiWnrHiK_w4cqDh2YD2GEY4';

  /// Additional font stylesheet URLs required by this layout.
  List<String> get additionalFontUrls => const [];

  @override
  List<String> get fontUrls => [
    'https://fonts.googleapis.com/css2?family=Google+Sans+Flex:opsz,wght@6..120,400..700&family=Google+Sans+Code:ital,wght@0,400..700;1,400..700&display=swap',
    ...additionalFontUrls,
  ];

  @override
  String get stylesUrl => '/main.css';

  @override
  String resolveAssetUrl(BuildContext context, String url) =>
      context.asset(url);

  @override
  Component buildLayout(Page page, Component child) {
    final pageData = page.data.page;
    final title = (pageData['title'] as String?)?.trim() ?? '';
    final description = (pageData['description'] as String?)?.trim() ?? '';

    if (title.isEmpty) {
      throw Exception('Page at ${page.path} can\'t have an empty title.');
    }
    if (description.isEmpty) {
      throw Exception('Page at ${page.path} can\'t have an empty description.');
    }
    if (pageData['socialImage'] case final Object socialImage
        when socialImage is! String || socialImage.isEmpty) {
      throw Exception(
        'Page at ${page.path} has an invalid "socialImage". '
        'Must be a non-empty string if provided.',
      );
    }

    return super.buildLayout(page, child);
  }

  @override
  Component buildBody(Page page, Component child) {
    return Builder(
      builder: (context) {
        final banner = context.decodeJsonObject(
          'banner',
          BannerContent.fromMap,
        );

<<<<<<< pt
        return Document(
          title: documentTitle,
          head: [
            link(rel: 'icon', href: context.asset('/images/favicon.png')),
            link(
              rel: 'apple-touch-icon',
              href: context.asset('/images/favicon.png'),
            ),

            meta(name: 'description', content: description),
            if (noIndex) const meta(name: 'robots', content: 'noindex'),
            if (canonicalUrl != null)
              link(rel: 'canonical', href: canonicalUrl),
            meta(
              name: 'twitter:card',
              content: socialImage != null ? 'summary_large_image' : 'summary',
            ),
            const meta(name: 'twitter:site', content: '@flutterdev'),
            meta(name: 'twitter:title', content: title),
            meta(name: 'twitter:description', content: description),
            if (socialImage != null)
              meta(name: 'twitter:image', content: socialImageUrl),
            if (socialImageAlt != null)
              meta(name: 'twitter:image:alt', content: socialImageAlt),

            meta(attributes: const {'property': 'og:title'}, content: title),
            meta(
              attributes: const {'property': 'og:description'},
              content: description,
            ),
            meta(
              attributes: const {'property': 'og:url'},
              content: socialPageUrl,
            ),
            meta(
              attributes: const {'property': 'og:image'},
              content: socialImageUrl,
            ),
            if (socialImageAlt != null)
              meta(
                attributes: const {'property': 'og:image:alt'},
                content: socialImageAlt,
              ),

            // Preload font and other script sources.
            const link(rel: 'preconnect', href: 'https://fonts.googleapis.com'),
            const link(
              rel: 'preconnect',
              href: 'https://fonts.gstatic.com',
              attributes: {'crossorigin': ''},
            ),
            const link(rel: 'preconnect', href: 'https://www.gstatic.com'),

            // Set up site fonts and icons.
            const link(
              href: 'https://fonts.googleapis.com/css2?family=Google+Sans+Flex:opsz,wght@6..120,400..700&family=Google+Sans+Code:ital,wght@0,400..700;1,400..700&display=swap',
              rel: 'stylesheet',
            ),
            const link(
              href:
                  'https://fonts.googleapis.com/css2?'
                  'family=Material+Symbols+Rounded:'
                  'opsz,wght,FILL,GRAD@20..48,400,0..1,0'
                  '&display=block',
              rel: 'stylesheet',
            ),
            for (final font in additionalFontUrls)
              link(rel: 'stylesheet', href: font),

            const script(
              src: 'https://cdn.jsdelivr.net/npm/@justinribeiro/lite-youtube@1.8.2/lite-youtube.js',
              attributes: {
                'type': 'module',
                'integrity':
                    'sha256-Jy0j0fUMJ2T3WxSEs2WjHLrS+3DlO7S9DItQtP55FII=',
                'crossorigin': 'anonymous',
                'referrerpolicy': 'no-referrer',
              },
            ),

            // Set site styles.
            link(
              href: cacheBustedBuildAssetUrl('/main.css'),
              rel: 'stylesheet',
            ),
          ],
          lang: 'en',
          body: .fragment([
            if ([
                  ...defaultBodyTags,
                  if (page.data.page['bodyTags'] case final String pageBodyTags)
                    ...pageBodyTags.split(' '),
                ]
                case final bodyTags when bodyTags.isNotEmpty)
              Document.body(
                attributes: {'class': bodyTags.join(' ')},
              ),
            // The theme setting logic should remain before other scripts to
            // avoid a flash of the initial theme on load.
            if (supportsDarkMode) themeInitScript,
            Header(
              pageUrl: page.url,
              supportsDarkMode: supportsDarkMode,
              contrastLogoSrc: context.asset('/images/flutter-logo-white.svg'),
              defaultLogoSrc: context.asset('/images/flutter-logo.svg'),
              darkLogoSrc: context.asset('/images/flutter-logo-dark.svg'),
              banner: banner,
            ),
            child,
            const Footer(),
            if (page.url.contains('consultants'))
              const ConsultantsCookieSnack(),
          ]),
        );
||||||| base_en
        return Document(
          title: documentTitle,
          head: [
            link(rel: 'icon', href: context.asset('/images/favicon.png')),
            link(
              rel: 'apple-touch-icon',
              href: context.asset('/images/favicon.png'),
            ),

            meta(name: 'description', content: description),
            if (noIndex) const meta(name: 'robots', content: 'noindex'),
            if (canonicalUrl != null)
              link(rel: 'canonical', href: canonicalUrl),
            meta(
              name: 'twitter:card',
              content: socialImage != null ? 'summary_large_image' : 'summary',
            ),
            const meta(name: 'twitter:site', content: '@flutterdev'),
            meta(name: 'twitter:title', content: title),
            meta(name: 'twitter:description', content: description),
            if (socialImage != null)
              meta(name: 'twitter:image', content: socialImageUrl),
            if (socialImageAlt != null)
              meta(name: 'twitter:image:alt', content: socialImageAlt),

            meta(attributes: const {'property': 'og:title'}, content: title),
            meta(
              attributes: const {'property': 'og:description'},
              content: description,
            ),
            meta(
              attributes: const {'property': 'og:url'},
              content: socialPageUrl,
            ),
            meta(
              attributes: const {'property': 'og:image'},
              content: socialImageUrl,
            ),
            if (socialImageAlt != null)
              meta(
                attributes: const {'property': 'og:image:alt'},
                content: socialImageAlt,
              ),

            if (kGenerateMode)
              const meta(
                name: 'google-site-verification',
                content: 'HFqxhSbf9YA_0rBglNLzDiWnrHiK_w4cqDh2YD2GEY4',
              ),

            // Preload font and other script sources.
            const link(rel: 'preconnect', href: 'https://fonts.googleapis.com'),
            const link(
              rel: 'preconnect',
              href: 'https://fonts.gstatic.com',
              attributes: {'crossorigin': ''},
            ),
            const link(rel: 'preconnect', href: 'https://www.gstatic.com'),

            // Set up site fonts and icons.
            const link(
              href: 'https://fonts.googleapis.com/css2?family=Google+Sans+Flex:opsz,wght@6..120,400..700&family=Google+Sans+Code:ital,wght@0,400..700;1,400..700&display=swap',
              rel: 'stylesheet',
            ),
            const link(
              href:
                  'https://fonts.googleapis.com/css2?'
                  'family=Material+Symbols+Rounded:'
                  'opsz,wght,FILL,GRAD@20..48,400,0..1,0'
                  '&display=block',
              rel: 'stylesheet',
            ),
            for (final font in additionalFontUrls)
              link(rel: 'stylesheet', href: font),

            const script(
              src: 'https://cdn.jsdelivr.net/npm/@justinribeiro/lite-youtube@1.8.2/lite-youtube.js',
              attributes: {
                'type': 'module',
                'integrity':
                    'sha256-Jy0j0fUMJ2T3WxSEs2WjHLrS+3DlO7S9DItQtP55FII=',
                'crossorigin': 'anonymous',
                'referrerpolicy': 'no-referrer',
              },
            ),

            // Load the managed cookie banner styles before our theme overrides.
            const link(
              rel: 'stylesheet',
              href:
                  'https://www.gstatic.com/glue/cookienotificationbar/'
                  'cookienotificationbar.min.css',
            ),

            // Set site styles.
            link(
              href: cacheBustedBuildAssetUrl('/main.css'),
              rel: 'stylesheet',
            ),

            // Initialize GTM after the cookie banner indicates.
            // If changing or removing the cookie banner setup,
            // ensure this setup is updated as well.
            if (kGenerateMode)
              const script(
                content: '''
                  window.dataLayer = window.dataLayer || [];
                  function glueCookieNotificationBarLoaded() {
                    (function(w,d,s,l,i){w[l]=w[l]||[];w[l].push({'gtm.start':
                    new Date().getTime(),event:'gtm.js'});var f=d.getElementsByTagName(s)[0],
                    j=d.createElement(s),dl=l!='dataLayer'?'&l='+l:'';j.async=true;j.src=
                    'https://www.googletagmanager.com/gtm.js?id='+i+dl;f.parentNode.insertBefore(j,f);
                    })(window,document,'script','dataLayer','GTM-ND4LWWZ');
                  }
                ''',
              ),

            // The managed cookie script handles
            // regional visibility and dismissal.
            // If you change or remove this script,
            // revisit GTM initialization above.
            // Google could also update this script independently
            // requiring changes to our GTM setup.
            const script(
              src:
                  'https://www.gstatic.com/glue/cookienotificationbar/'
                  'cookienotificationbar.min.js',
              attributes: {
                'data-glue-cookie-notification-bar-category': '2A',
                'data-glue-cookie-notification-bar-site-id': 'flutter.dev',
              },
              defer: true,
            ),
          ],
          lang: 'en',
          body: .fragment([
            if ([
                  ...defaultBodyTags,
                  if (page.data.page['bodyTags'] case final String pageBodyTags)
                    ...pageBodyTags.split(' '),
                ]
                case final bodyTags when bodyTags.isNotEmpty)
              Document.body(
                attributes: {'class': bodyTags.join(' ')},
              ),
            // The theme setting logic should remain before other scripts to
            // avoid a flash of the initial theme on load.
            if (supportsDarkMode) themeInitScript,
            Header(
              pageUrl: page.url,
              supportsDarkMode: supportsDarkMode,
              contrastLogoSrc: context.asset('/images/flutter-logo-white.svg'),
              defaultLogoSrc: context.asset('/images/flutter-logo.svg'),
              darkLogoSrc: context.asset('/images/flutter-logo-dark.svg'),
              banner: banner,
            ),
            child,
            const Footer(),
            if (page.url.contains('consultants'))
              const ConsultantsCookieSnack(),
          ]),
        );
=======
        return .fragment([
          Header(
            pageUrl: page.url,
            supportsDarkMode: supportsDarkMode,
            contrastLogoSrc: context.asset('/images/flutter-logo-white.svg'),
            defaultLogoSrc: context.asset('/images/flutter-logo.svg'),
            darkLogoSrc: context.asset('/images/flutter-logo-dark.svg'),
            banner: Banner(banner: banner),
          ),
          child,
          const Footer(),
          if (page.url.contains('consultants')) const ConsultantsCookieSnack(),
        ]);
>>>>>>> new_en
      },
    );
  }
}
