# Refiner Flutter SDK

This repository hosts the official Refiner Flutter SDK. Installing the SDK allows you to track user data in Refiner and launch in-app surveys within your Flutter app.

Refiner is a user feedback survey tool designed specifically to launch [in-app surveys](https://refiner.io/features/in-app-surveys/) in web and mobile applications. Get spot-on insights from your users with perfectly timed microsurveys.

With Refiner you can ask your users any question while they are using your Flutter app. Measure [customer satisfaction (CSAT)](https://refiner.io/solutions/csat/), [Net Promoter Score (NPS)](https://refiner.io/solutions/nps/), or [customer effort score (CES)](https://refiner.io/solutions/ces/), research what to built next or profile your users. Refiner supports all survey use cases and comes packed with expert-built templates that will get you started quickly.

Refiner integrates into your marketing & sales tech stack seamlessly. Our integrations allow you to sync survey response data in real time to third party tools, such as your CRM, email marketing automation platform, your backend API or data warehouse.  

Please find more information about how Refiner mobile app survey work in our [documentation](https://refiner.io/docs/kb/mobile-sdk/getting-started/).

## 1) Installation

### Requirements

- Flutter `>=3.24.0`
- Dart `>=3.5.0`
- iOS 13.0 or higher
- Android minSdk 21 or higher

- To use this plugin, add refiner_flutter as a dependency in your pubspec.yaml file.

  ![Pub Version (including pre-releases)](https://img.shields.io/pub/v/refiner_flutter)

```yaml
dependencies:
  refiner_flutter: ^[version]
```

### iOS

The iOS plugin supports both Swift Package Manager and CocoaPods. Pick whichever your app already
uses — you do not need both.

#### Swift Package Manager

Swift Package Manager requires Flutter 3.24 or higher. If it is not already enabled in your Flutter
installation, enable it once:

```bash
flutter config --enable-swift-package-manager
```

No further steps are needed. Flutter resolves `refiner_flutter` and its `RefinerSDK` dependency
automatically on the next build — there is no `pod install` to run.

#### CocoaPods

If Swift Package Manager is not enabled, Flutter falls back to CocoaPods. The native `RefinerSDK`
pod is no longer published to the CocoaPods trunk (trunk stops accepting new versions in December
2026), so point CocoaPods at the public GitHub repository by adding this line to your `ios/Podfile`,
inside the `Runner` target, using the `RefinerSDK` version this plugin depends on (see
`ios/refiner_flutter.podspec`):

```ruby
pod 'RefinerSDK', :git => 'https://github.com/refiner-io/mobile-sdk-ios.git', :tag => '2.3.0'
```

Then run the following in your `ios` directory:

```bash
pod install
```

CocoaPods remains supported for existing projects, but Swift Package Manager is the recommended
integration going forward.

## 2) Usage

Visit our [documentation](https://refiner.io/docs/kb/mobile-sdk/mobile-sdk-reference/) for more
information about how to use the SDK methods.

### Initialization & Configuration

Initialize the SDK in your application with the needed configuration parameters.

The second parameter is for activating a debug mode during development. If activated, the SDK will
log all interactions with the Refiner backend servers.

```dart
import 'package:refiner_flutter/refiner_flutter.dart';

await Refiner.initialize(projectId: 'PROJECT_ID', debugMode: false);
```

### Identify User

Call `Identify User` to create or update user traits in Refiner.

The first parameter is the unique identifier of your logged-in user.

The second parameter is an object of user traits. You can provide an empty object if you don't want
to send any user traits to your Refiner account.

```dart

var userTraits = {
  'email': 'hello@hello.com',
  'a_number': 123,
  'a_date': '2022-16-04 12:00:00'
};

await Refiner.identifyUser(userId: 'my-user-id', userTraits: userTraits);
```

#### Optional parameters

The third parameter is for setting the `locale` of a user. The expected format is a
two letter [ISO 639-1](https://en.wikipedia.org/wiki/List_of_ISO_639-1_codes) language code. When
provided, the locale code is used for launching surveys for specific languages, as well as launching
translated surveys. You can set the value to `null` if you are not using any language specific
features.

The fourth parameter is an [Identity Verification](https://refiner.io/docs/kb/settings/identity-verification/)
signature. We recommend to use a Identify Verification signature for increased security in a
production environment. For development purposes, you can set this value to `null`.

The fifth parameter allows you to change the data storage mode for userTraits from the default "append" mode to "replace". By default, traits are appended to the existing user record—this means previously stored data will persist even if it's not included in the current payload. When set to "replace", only the traits provided in the current payload are kept. Any previously stored traits that are not included will be removed from the user object in Refiner.

```dart
var userTraits = {
  'email': 'hello@hello.com',
  'a_number': 123,
  'a_date': '2022-16-04 12:00:00'
};

awaitRefiner.identifyUser(userId: 'my-user-id',userTraits: userTraits,locale: 'LOCALE',signature: 'SIGNATURE', "append");
```

### Set User

The `Set User` method acts as an alternative to the `Identify User` method described above. 

In contrast to the `Identify User` method, the `Set User` method does not immediately create a user object in your Refiner account. The provided user Id and traits are kept locally in your app and no data is communicated to our servers at first. Only when the user performs a meaningful action in your app (e.g. `Track Event` or `Track Screen` is executed) will a user object be created in Refiner. Provided user traits will be attached to the user object when a survey is shown.

The purpose of this alternative method is provide a way to identify users locally when the SDK is initialised but keep the number of tracked users in your Refiner account to a minimum.

```dart
var userTraits = {
  'email': 'hello@hello.com',
  'a_number': 123,
  'a_date': '2022-16-04 12:00:00'
};

await Refiner.setUser(userId: 'my-user-id', userTraits: userTraits, locale: 'LOCALE', signature: 'SIGNATURE');
```

### Set Anonymous Id

The `Set Anonymous Id` method allows you to set a anonymous user ID for users that are not logged-in. This is useful for tracking users who haven't signed up yet or for apps that don't require authentication.

When not called, Refiner will automatically generate and maintain a unique anonymous identifier for the user. This identifier persists across app sessions.

```dart
await Refiner.setAnonymousId(anonymousId: 'ANONYMOUS_ID');
```

### Set Locale

The `Set Locale` method allows you to set or update the locale for a user.

The expected format is a two letter [ISO 639-1](https://en.wikipedia.org/wiki/List_of_ISO_639-1_codes) language code.

```dart
await Refiner.setLocale(locale: 'en');
```

### Set Country

By default, Refiner works out a user's country from their IP address. Use `Set Country` to set the country yourself, for example when your app already knows it from the user's profile. Setting the country turns off the IP-based detection.

The expected format is a two letter [ISO 3166-1 alpha-2](https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2) country code.

Call `Set Country` before `Identify User`, so the country is sent from the first request on. The value is saved on the device and sent with every request.

```dart
await Refiner.setCountry(country: 'US');
```

### Set Color Scheme

By default (`RefinerColorScheme.auto`), surveys follow your app's light or dark appearance. That is the device setting, unless your app overrides it. Use `Set Color Scheme` to force a scheme, for example when your app has its own theme switch.

| Value | Behaviour |
|---|---|
| `RefinerColorScheme.auto` | Follows the app's light/dark appearance (default) |
| `RefinerColorScheme.light` | Always uses the light colors |
| `RefinerColorScheme.dark` | Always uses the dark colors |

You can call `Set Color Scheme` at any time, also before initialization. A survey that is already open switches to the new scheme right away. The setting is not saved between app launches, so call it again on every launch, for example where you initialize Refiner.

Dark mode colors are part of your survey design and are set in the Branding settings of a theme or survey. Surveys without dark mode colors are always shown with their light colors.

```dart
await Refiner.setColorScheme(colorScheme: RefinerColorScheme.dark);
```

### Track Event

`Track Event` lets you track user events. Tracked events can be used to create user segments and
target audiences in Refiner.

```dart
await Refiner.trackEvent('EVENT_NAME');
```

### Track Screen

`Track Screen` lets you to track screen that user is currently on. Screen information can be used to
launch surveys in specific areas of your app.

We recommend to track screens on which you might want to show a survey one day. There is no need to
systematically track all screens of your app.

```dart
await Refiner.trackScreen('SCREEN_NAME');
```

### Ping

Depending on your setup, you might want to initiate regular checks for surveys that are scheduled
for the current user. For example when you are using time based trigger events, or when a target
audience is based on user data received by our backend API.

The `Ping` method provides an easy way to perform such checks. You can call the `Ping` method at key
moments in a user's journey, such as when the app is re-opened, or when the user performs a specific
action.

```dart
await Refiner.ping();
```

### Show Form

If you use the Manual Trigger Event for your survey, you need to call `Show Form` whenever you want
to launch the survey.

```dart
await Refiner.showForm('FORM_UUID');
```

The second parameter is a boolean value to `force` the display of the survey and bypass all
targeting rules which were set in the Refiner dashboard. Setting the parameter to `true` can be
helpful when testing the SDK. In production, the parameter should be set to `false`.

```dart
await Refiner.showForm('FORM_UUID', force: true);
```

### Attach Contextual Data

Attach contextual data to the survey submissions with `addToResponse`. Set `null` to remove the
contextual data.

```dart
var contextualData = { 'some_data': 'hello', 'some_more_data': 'hello again'};
await Refiner.addToResponse(contextualData);
```

### Start user session

A new user session is automatically detected when a user returns to your application after at least one hour of inactivity. You can choose to manually start a new user session with the method shown below. You can call this method for example right after a user opens your app.

```dart
await Refiner.startSession();
```

### Reset User

Call `Reset User` to reset the user identifier previously set through `Identify User`. We recommend
calling this method when the user logs out from your app. It also clears data set with `addToResponse` and closes an open survey. To set data for the next user, call `addToResponse` after `resetUser`.

```dart
Refiner.resetUser();
```

### Disable & enable client

You can instruct the SDK to stop querying our servers and prevent any surveys from being displayed.

When ‘disable client’ is invoked, the SDK immediately stops any communication with the backend API and currently open surveys will be closed.

This allows you to programmatically suspend survey activity – for example, in critical areas of your app, during maintenance windows, or based on user consent preferences.

```dart
Refiner.disableClient();
```

The client remains disabled on the current device until it is explicitly re-enabled using the following command:

```dart
Refiner.enableClient();
```

### Set Project

Change the environment UUID during runtime, after the SDK has been initialised.

```dart
await Refiner.setProject('PROJECT_ID');
```

### Close Surveys

Close a survey programmatically without sending any information to the backend API with the `closeForm` method.

```dart
await Refiner.closeForm('FORM_UUID');
```

Close a survey programmatically and send a "dismissed at" timestamp to the backend server with the `dismissForm` method.

```dart
await Refiner.dismissForm('FORM_UUID');
```

### Register callback functions

Registering callback functions allows you to execute any code at specific moments in the lifecycle
of a survey. A popular use-case for callback functions is to redirect a user to a new screen once
they completed a survey.

`onBeforeShow` gets called right before a survey is supposed to be shown.

```dart
Refiner.addListener("onBeforeShow", (value) {
    print("***onBeforeShow***");
    print(value);
});
```

`onNavigation` gets called when the user moves through the survey

```dart
Refiner.addListener("onNavigation", (value) {
    print("***onNavigation***");
    print(value);
});
```

`onShow` gets called when a survey widget becomes visible to your user.

```dart
Refiner.addListener("onShow", (value) {
    print("***onShow***");
    print(value);
});
```

`onClose` gets called when the survey widgets disappears from the screen.

```dart
Refiner.addListener("onClose", (value) {
    print("***onClose***");
    print(value);
});  
```

`onDismiss` gets called when the user dismissed a survey by clicking on the “x” in the top right
corner.

```dart
Refiner.addListener("onDismiss", (value) {
    print("***onDismiss***");
    print(value);
}); 
```

`onComplete` gets called when the user completed (submitted) a survey.

```dart
Refiner.addListener('onComplete', (args) {
    print('onComplete');
    print(value);
});   
```

`onError` gets called when an error occurred.

```dart
Refiner.addListener('onError', (args) {
    print('onError');
    print(value);
});   
```
