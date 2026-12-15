# Changelog

## 1.11.1

iOS New Architecture: Fixed Fullstory property updates not being applied to views that inherit `handleCommand:args:` from `RCTViewComponentView`.

Fixed a Swift Package Manager build issue by dropping the `FOLLY_NO_CONFIG` define from the SPM target.

## 1.11.0

Added Swift Package Manager Support

Fixed a bug on iOS New Architecture where removing a Fullstory property was never forwarded to native, leaving the view with a stale prop.

Improved the Android Expo Config Plugin

## 1.10.3

Updated the minimum supported React Native peer dependency version to `0.83.0`.

## 1.10.2

Android: Fixed a crash on the New Architecture where a FullStory session-ready callback could fire against a destroyed TurboModule after the React host was torn down.

Android and iOS: Replaced the TurboModule event emitter with DeviceEventEmitter, fixing compatibility on 32-bit devices and enabling the `onReady` callback on the Old Architecture.

## 1.10.1

Android: Fixed a crash that occurred on the New Architecture when a FullStory session became ready before the TurboModule event emitter was initialized.

## 1.10.0

iOS New Architecture: replaced ref rewriting with applyFSPropertiesToInstance, a new function invoked directly by the Fullstory babel plugin's Fabric commit-phase hook.

## 1.9.0

Add a new `onReady` API for new architecture. See [docs](https://developer.fullstory.com/mobile/react-native/fullcapture/callbacks-and-delegates/) for details.

## 1.8.2

Fixed a bug where Fullstory attribute changes on rerenders were ignored.
Batch Fullstory attribute updates into a single native command call.
Provide API subs for unsupported platforms.

## 1.8.1

Enhanced performance of attribute detection on iOS.

## 1.8.0

iOS: Dynamically swizzle view commands to RCTViewComponentView subclasses.
Android: replace jcenter() with mavenCentral().

## 1.7.8

Add `infoPlistPath` as an Expo configuration. Add additional Swizzled classes for `handleCommand`.

## 1.7.7

Optimize ref wrapping on New Architecture for iOS. Update Fullstory babel dependencies.

## 1.7.6

Update Fullstory babel dependencies.

## 1.7.5

Add TypeScript support for React 19.

## 1.7.4

Add memory access protection for the onReady API on iOS.

## 1.7.3

Fixed an issue with New Architecture detection in React Native 77+.

## 1.7.2

Android: run click handler on UI thread.
Android: do not log Pages API errors if Fullstory is disabled.
iOS: fix a bug in React Native Navigation page detection that sometimes led to crashes.

## 1.7.1

Updated README.

## 1.7.0

Add Android click support for React Native 74.
Add additional configuration options for Expo.

## 1.6.3

Support additional iOS configurations on Expo.

## 1.6.2

Fixed an inline require issue for React Native versions <=`0.73.x` on New Architecture.

## 1.6.1

Fixed an unresolved module issue in the React Native `0.74.0` support code.
Fixed the `host` Expo configuration for newer Fullstory SDK versions.

## 1.6.0

Add support for React Native `0.74.0` for iOS.

## 1.5.0

Add support for 'Select Entire Screen' for React Navigation & React Native Navigation.

## 1.4.2

Place the `handleCommand` check under the `DEBUG_FS_RN_FABRIC_THIRD_PARTY` preprocessor variable to avoid runtime crashes experienced by some projects.

## 1.4.1

Updated the minimum version for the Fullstory `@fullstory/babel-plugin-react-native` babel plugin to `1.1.0` for New Architecture support.

## 1.4.0

Added support for the [React Native New Architecture](https://reactnative.dev/docs/the-new-architecture/landing-page) (this includes support for Fabric and Turbo Native Modules). Refer to the [New Architecture](https://help.fullstory.com/hc/en-us/articles/360052419133-Getting-Started-with-Fullstory-React-Native-Capture#01HHCXMMZQ970DRWFA0XC03ER4) section of the Fullstory React Native Getting Started guide for more information about minimum SDK and plugin versions.

## 1.3.0

Add support for Fullstory Pages API.
Set up tsconfig and update TypeScript types.

## 1.2.1

Fix Android Turbomodule backward compatability with RN versions `<=0.64`.

## 1.2.0

Add support for Turbo Native Modules with backward compatibility.
Fix expo `recordOnStart` config.
Update gradle configs.

## 1.1.2

Updated the minimum version for the Fullstory `@fullstory/babel-plugin-react-native` babel plugin to `1.0.3` to fix attributes in RN 71.
Add dependency overrides to fix `npm audit` warnings.

## 1.1.1

Fixed issues with TypeScript types. Thanks [devon94](https://github.com/devon94) for reporting and supplying a fix.

## 1.1.0

Added support for [Expo Managed Workflows](https://docs.expo.dev/introduction/managed-vs-bare/).

## 1.0.7

Added `FS.resetIdleTimer` to the TypeScript types.

## 1.0.6

Added support for calling `FS.resetIdleTimer`. This release now requires a minimum Fullstory plugin version of `1.14.0`.

## 1.0.5

Updated the minimum version for the Fullstory `@fullstory/babel-plugin-react-native` babel plugin to 1.0.2, to better work around metro server issues.

## 1.0.4

Updated the minimum versions for the Fullstory babel plugins. Added a Typescript declaration for the Fullstory base attributes. Added Typescript declarations for the Fullstory API.

## 1.0.3

Added the ability to invoke the `log` API from within React Native. See more information [here](https://help.fullstory.com/hc/en-us/articles/360052419133-Getting-Started-with-Fullstory-React-Native-Recording#01FM34C43RGW28NMC8PDWC7EZB)

## 1.0.2

Changed how the peer dependency for React Native is declared to better handle strict dependency checking

## 1.0.1

Link to a newer version of @fullstory/babel-plugin-annotate-react in order to fix React.Fragment and provide unimodules support

## 1.0.0

1.0.0 release!

## 0.9.4

Added support for the `onReady` method
Added support for `fsAttribute`, `fsTagName`, `data-component`, `data-element`, and `data-source-file`
Move the NativeProps hooking to this plug-in

## 0.9.3

Added README information about the private beta
Require at least `react-native` version `0.61.0`

## 0.9.2

Require at least version `0.9.2` of `@fullstory/babel-plugin-react-native`

## 0.9.1

README update

## 0.9.0

Initial Release
