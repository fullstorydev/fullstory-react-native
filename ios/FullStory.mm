#import "FullStory.h"

#import <objc/runtime.h>

#import <React/RCTView.h>
#import <React/RCTViewManager.h>
#import <React/RCTComponentData.h>
#import <React/RCTLog.h>

#import "FSReactSwizzle.h"

@implementation FullStory {
    NSMutableArray<RCTPromiseResolveBlock> *onReadyPromises;
}

- (instancetype)init {
    self = [super initWithDisabledObservation];
    if (self) {
        FS.delegate = self;
        onReadyPromises = [NSMutableArray new];
    }
    return self;
}

NSString *const PagesAPIError = @"Unable to access native FullStory pages API and call %@. Pages API will not function correctly. Make sure that your plugin is at least version 1.41; if the issue persists, please contact FullStory Support.";

RCT_EXPORT_MODULE()

- (NSArray<NSString *> *)supportedEvents {
    return @[@"fsOnSessionStarted"];
}

RCT_EXPORT_METHOD(anonymize)
{
  dispatch_async(dispatch_get_main_queue(), ^{
        [FS anonymize];
    });
}

RCT_EXPORT_METHOD(identify:(NSString *)uid userVars: (NSDictionary *)userVars)
{
  dispatch_async(dispatch_get_main_queue(), ^{
        [FS identify:uid userVars:userVars];
    });
}

RCT_EXPORT_METHOD(setUserVars:(NSDictionary *)userVars)
{
  dispatch_async(dispatch_get_main_queue(), ^{
        [FS setUserVars:userVars];
    });
}

- (void) getCurrentSession:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  dispatch_async(dispatch_get_main_queue(), ^{
        resolve(FS.currentSession);
    });
}

RCT_REMAP_METHOD(getCurrentSession, getCurrentSessionWithResolver:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject)
{
  [self getCurrentSession:resolve reject:reject];
}

- (void) getCurrentSessionURL:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  dispatch_async(dispatch_get_main_queue(), ^{
        resolve(FS.currentSessionURL);
    });
}

RCT_REMAP_METHOD(getCurrentSessionURL, getCurrentSessionURLWithResolver:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject)
{
  [self getCurrentSessionURL:resolve reject:reject];
}

RCT_EXPORT_METHOD(consent:(BOOL)consented)
{
  dispatch_async(dispatch_get_main_queue(), ^{
        [FS consent:consented];
    });
}

RCT_EXPORT_METHOD(event:(NSString *)name eventProperties:(NSDictionary *)properties)
{
  dispatch_async(dispatch_get_main_queue(), ^{
        [FS event:name properties:properties];
    });
}

RCT_EXPORT_METHOD(shutdown)
{
  dispatch_async(dispatch_get_main_queue(), ^{
        [FS shutdown];
    });
}

RCT_EXPORT_METHOD(restart)
{
  dispatch_async(dispatch_get_main_queue(), ^{
        [FS restart];
    });
}

RCT_EXPORT_METHOD(log:(nonnull NSNumber *)level str:(NSString *)str)
{
    // React Native LogLevels:
    // Log    = 0, // Clamps to Debug on iOS
    // Debug  = 1,
    // Info   = 2, // Default
    // Warn   = 3,
    // Error  = 4,
    // Assert = 5, // Clamps to Error on Android
    FSEventLogLevel levelValue;
    switch (level.intValue) {
        case 0:
        case 1:
            levelValue = FSLOG_DEBUG;
            break;
        case 3:
            levelValue = FSLOG_WARNING;
            break;
        case 4:
            levelValue = FSLOG_ERROR;
            break;
        case 5:
            levelValue = FSLOG_ASSERT;
            break;
        case 2:
        default:
            // default to INFO
            levelValue = FSLOG_INFO;
        break;
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        [FS logWithLevel:levelValue message:str];
    });
}

RCT_EXPORT_METHOD(resetIdleTimer)
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [FS resetIdleTimer];
    });
}

RCT_EXPORT_METHOD(startPage:(NSString *)nonce pageName:(NSString *)pageName pageProperties:(NSDictionary *)pageProperties)
{
    if (![FS respondsToSelector:@selector(_pageViewWithNonce:name:properties:)]) {
        RCTLogError(PagesAPIError, @"startPage");
    } else {
        NSUUID *uuid = [[NSUUID alloc] initWithUUIDString:nonce];

        dispatch_async(dispatch_get_main_queue(), ^{
            [FS _pageViewWithNonce:uuid name:pageName properties:pageProperties];
        });
    }
}

RCT_EXPORT_METHOD(endPage:(NSString *)nonce)
{
    if (![FS respondsToSelector:@selector(_endPageWithNonce:)]) {
        RCTLogError(PagesAPIError, @"endPage");
    } else {
        NSUUID *uuid = [[NSUUID alloc] initWithUUIDString:nonce];

        dispatch_async(dispatch_get_main_queue(), ^{
            [FS _endPageWithNonce:uuid];
        });
    }
}

RCT_EXPORT_METHOD(updatePage:(NSString *)nonce pageProperties:(NSDictionary *)pageProperties)
{
    if (![FS respondsToSelector:@selector(_updatePageWithNonce:properties:)]) {
        RCTLogError(PagesAPIError, @"updatePage");
    } else {
        NSUUID *uuid = [[NSUUID alloc] initWithUUIDString:nonce];

        dispatch_async(dispatch_get_main_queue(), ^{
            [FS _updatePageWithNonce:uuid properties:pageProperties];
        });
    }
}

// Resolves and clears all pending onReady promises.
// Must be called within @synchronized(self).
- (void) resolveOnReadyPromisesWithURL:(NSString *)sessionUrl {
    if (onReadyPromises.count > 0) {
        NSMutableDictionary *dict = [NSMutableDictionary new];
        dict[@"replayStartUrl"] = sessionUrl;
        dict[@"replayNowUrl"] = [FS currentSessionURL: true] ?: @"";
        dict[@"sessionId"] = FS.currentSession ?: @"";
        for (RCTPromiseResolveBlock p in onReadyPromises) {
            p(dict);
        }
        [onReadyPromises removeAllObjects];
    }
}

- (void) fullstoryDidStartSession:(NSString *)sessionUrl {
    @synchronized (self) {
        [self resolveOnReadyPromisesWithURL:sessionUrl];
    }

    [self sendEventWithName:@"fsOnSessionStarted" body:@{
        @"replayStartUrl": sessionUrl,
        @"replayNowUrl": [FS currentSessionURL: true] ?: @"",
        @"sessionId": FS.currentSession ?: @"",
    }];
}

- (void) onReady:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
    @synchronized (self) {
        [onReadyPromises addObject:[resolve copy]];

        if (FS.currentSessionURL) {
            // If we already have a session running, resolve all pending promises directly
            [self resolveOnReadyPromisesWithURL:FS.currentSessionURL];
        }
    }
}

RCT_REMAP_METHOD(onReady, onReadyWithResolver:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject)
{
    [self onReady:resolve reject:reject];
}

#ifdef RCT_NEW_ARCH_ENABLED
- (void)log:(double)logLevel message:(NSString *)message {
    NSNumber* _Nonnull level = [NSNumber numberWithInt:logLevel];

    [self log:level str:message];
}

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
    (const facebook::react::ObjCTurboModule::InitParams &)params
{
    return std::make_shared<facebook::react::NativeFullStorySpecJSI>(params);
}
#endif
@end

@implementation FullStoryPrivate

RCT_EXPORT_MODULE()

#ifdef RCT_NEW_ARCH_ENABLED
// Android-only method - no-op on iOS
- (void)onFSPressForward:(double)tag
            isLongPress:(BOOL)isLongPress
         hasPressHandler:(BOOL)hasPressHandler
     hasLongPressHandler:(BOOL)hasLongPressHandler {
}

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
    (const facebook::react::ObjCTurboModule::InitParams &)params
{
    return std::make_shared<facebook::react::NativeFullStoryPrivateSpecJSI>(params);
}
#endif
@end

static const char *_rctview_previous_attributes_key = "associated_object_rctview_previous_attributes_key";

static void set_fsClass(id json, RCTView *view) {
    NSArray <NSString *>* classes = [(NSString *)json componentsSeparatedByString: @","];
    [FS removeAllClasses:view];
    [FS addClasses:view classNames:classes];
}

static void set_fsTagName(id json, RCTView *view) {
   [FS setTagName:view tagName:(NSString *)json];
}

static void set_dataComponent(id json, RCTView *view) {
   [FS setAttribute:view attributeName:@"data-component" attributeValue:(NSString *)json];
}

static void set_dataElement(id json, RCTView *view) {
    [FS setAttribute:view attributeName:@"data-element" attributeValue:(NSString *)json];
}

static void set_dataSourceFile(id json, RCTView *view) {
    [FS setAttribute:view attributeName:@"data-source-file" attributeValue:(NSString *)json];
}

static void set_fsAttribute(id json, RCTView *view) {
    if (!view)
        return;

    NSDictionary *newAttrs = (NSDictionary *)json;

    /* Clear up all the old attributes first, if they exist. */
    NSSet *oldAttrs = objc_getAssociatedObject(view, _rctview_previous_attributes_key);
    if (oldAttrs) {
        for (NSString *attr in oldAttrs) {
            [FS removeAttribute:view attributeName:attr];
        }
    }

    /* Load in the new attributes. */
    NSMutableSet *newAttrSet = [NSMutableSet new];
    if (newAttrs) {
        for (NSString *attr in newAttrs) {
            [FS setAttribute:view attributeName:attr attributeValue:(NSString *)newAttrs[attr]];
            [newAttrSet addObject:attr];
        }
    }

    /* And set them up for cleanup next time. */
    objc_setAssociatedObject(view, _rctview_previous_attributes_key, newAttrSet, OBJC_ASSOCIATION_RETAIN);
}


@implementation RCTViewManager (FullStory)

+ (NSArray<NSString *> *) propConfig_fsClass {
    return @[@"NSString *", @"__custom__"];
}

- (void) set_fsClass:(id)json forView:(RCTView*)view withDefaultView:(RCTView *)defaultView {
    set_fsClass(json, view);
}

+ (NSArray<NSString *> *) propConfig_dataComponent {
    return @[@"NSString *", @"__custom__"];
}

- (void) set_dataComponent:(id)json forView:(RCTView*)view withDefaultView:(RCTView *)defaultView {
    [FS setAttribute:view attributeName:@"data-component" attributeValue:(NSString *)json];
}

+ (NSArray<NSString *> *) propConfig_dataElement {
    return @[@"NSString *", @"__custom__"];
}

- (void) set_dataElement:(id)json forView:(RCTView*)view withDefaultView:(RCTView *)defaultView {
    [FS setAttribute:view attributeName:@"data-element" attributeValue:(NSString *)json];
}

+ (NSArray<NSString *> *) propConfig_dataSourceFile {
    return @[@"NSString *", @"__custom__"];
}

- (void) set_dataSourceFile:(id)json forView:(RCTView*)view withDefaultView:(RCTView *)defaultView {
    [FS setAttribute:view attributeName:@"data-source-file" attributeValue:(NSString *)json];
}

+ (NSArray<NSString *> *) propConfig_fsTagName {
    return @[@"NSString *", @"__custom__"];
}

- (void) set_fsTagName:(id)json forView:(RCTView*)view withDefaultView:(RCTView *)defaultView {
    set_fsTagName(json, view);
}

+ (NSArray<NSString *> *) propConfig_fsAttribute {
    return @[@"NSDictionary *", @"__custom__"];
}

- (void) set_fsAttribute:(id)json forView:(RCTView*)view withDefaultView:(RCTView *)defaultView {
    set_fsAttribute(json, view);
}
@end

@interface FSReactSwizzleBootstrap : NSObject
@end

static const char *_fs_handleCommand_swizzled_key = "fs_handleCommand_swizzled";

// Helper function to perform the swizzle dynamically for any class
static void swizzle_handleCommand_for_class(Class cls) {
    // Check if already swizzled using associated object on the Class
    NSNumber *alreadySwizzled = objc_getAssociatedObject(cls, _fs_handleCommand_swizzled_key);
    if (alreadySwizzled && [alreadySwizzled boolValue]) {
        return;
    }

    #pragma clang diagnostic push
    #pragma clang diagnostic ignored "-Wundeclared-selector"
    SEL handleCommandSel = @selector(handleCommand:args:);
    #pragma clang diagnostic pop
    Method originalMethod = class_getInstanceMethod(cls, handleCommandSel);
    
    if (!originalMethod) {
#ifdef DEBUG
        const char* className = class_getName(cls);
        NSLog(@"FullStory: RCTViewComponentView subclass %s cannot receive FullStory commands; FullStory attributes on such views may not function correctly.", className);
#endif
        return; // Class doesn't implement handleCommand:args:
    }
       
    // Capture original implementation in block closure (similar to SWIZZLED_METHOD)
    IMP originalIMP = method_getImplementation(originalMethod);
    
    // Create new implementation
    IMP newIMP = imp_implementationWithBlock(^void(id self, const NSString *commandName, const NSArray *args) {
        if ([commandName isEqualToString:@"setBatchProperties"]) {
            NSUInteger commandCount = 0;
            // Batched properties command - applies all properties in a single call
            // to reduce race conditions with React Native's rendering scheduler.
            // A key that is present with NSNull means the prop was removed and must be cleared.
            NSDictionary *props = args[0];
            id value;
            if ((value = props[@"fsAttribute"])) {
                // set_fsAttribute removes the previously-set attributes before applying new ones,
                // so passing nil clears them.
                set_fsAttribute(value == [NSNull null] ? nil : value, self);
                commandCount++;
            }
            if ((value = props[@"fsClass"])) {
                if (value == [NSNull null]) {
                    [FS removeAllClasses:self];
                } else {
                    set_fsClass(value, self);
                }
                commandCount++;
            }
            if ((value = props[@"fsTagName"])) {
                set_fsTagName(value == [NSNull null] ? nil : value, self);
                commandCount++;
            }
            if ((value = props[@"dataElement"])) {
                if (value == [NSNull null]) {
                    [FS removeAttribute:self attributeName:@"data-element"];
                } else {
                    set_dataElement(value, self);
                }
                commandCount++;
            }
            if ((value = props[@"dataSourceFile"])) {
                if (value == [NSNull null]) {
                    [FS removeAttribute:self attributeName:@"data-source-file"];
                } else {
                    set_dataSourceFile(value, self);
                }
                commandCount++;
            }
            if ((value = props[@"dataComponent"])) {
                if (value == [NSNull null]) {
                    [FS removeAttribute:self attributeName:@"data-component"];
                } else {
                    set_dataComponent(value, self);
                }
                commandCount++;
            }
            if (props.count != commandCount) {
                NSLog(@"FullStory: WARNING: Unrecognized command found in batch property command keys %@", [props allKeys]);
            }
        } else {
            // Call original implementation for any other commands
            ((void (*)(id, SEL, const NSString *, const NSArray *))originalIMP)(self, handleCommandSel, commandName, args);
        }
    });
    
    method_setImplementation(originalMethod, newIMP);
    
    // Mark as swizzled
    objc_setAssociatedObject(cls, _fs_handleCommand_swizzled_key, @YES, OBJC_ASSOCIATION_RETAIN);
    
#ifdef DEBUG
    const char* className = class_getName(cls);
    NSLog(@"FullStory: Successfully swizzled handleCommand for %s", className);
#endif
}

@implementation FSReactSwizzleBootstrap
+ (void) load {
    /* class_copyMethodList in RCTComponentData's lookup of NativeProps
     * can't see the propConfigs that we create in the superclass.  So
     * we swizzle that to inject our NativeProps directly in there, so
     * UniModules knows to pass them through.
     */
    SWIZZLE_BEGIN_INSTANCE(RCTComponentData, @selector(viewConfig), NSDictionary *) {
        NSDictionary<NSString *, id> *r = SWIZZLED_METHOD();
        r[@"propTypes"][@"fsClass"] = @"NSString *";
        r[@"propTypes"][@"dataComponent"] = @"NSString *";
        r[@"propTypes"][@"dataElement"] = @"NSString *";
        r[@"propTypes"][@"dataSourceFile"] = @"NSString *";
        r[@"propTypes"][@"fsTagName"] = @"NSString *";
        r[@"propTypes"][@"fsAttribute"] = @"NSDictionary *";
        return r;
    } SWIZZLE_END;

    // Hook into RCTViewComponentView's +initialize to swizzle subclasses lazily
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Class viewComponentView = NSClassFromString(@"RCTViewComponentView");
        if (!viewComponentView) {
            NSLog(@"FullStory: RCTViewComponentView not found, cannot set up lazy swizzling");
            return;
        }
        
        // RCTViewComponentView defines handleCommand:args: itself, and most views (View, Text,
        // Image, ...) inherit it. Swizzle it explicitly.
        swizzle_handleCommand_for_class(viewComponentView);

        // Check if RCTViewComponentView has its own +initialize method
        Method initializeMethod = class_getClassMethod(viewComponentView, @selector(initialize));
        Method parentInitializeMethod = class_getClassMethod(class_getSuperclass(viewComponentView), @selector(initialize));
        
        // Only proceed if RCTViewComponentView has its own +initialize, or we can safely add one
        BOOL hasOwnInitialize = (initializeMethod && initializeMethod != parentInitializeMethod);
        IMP originalInitializeIMP = hasOwnInitialize ? method_getImplementation(initializeMethod) : NULL;
        
        IMP newInitializeIMP = imp_implementationWithBlock(^(Class cls) {
            // Call original initialize first if RCTViewComponentView had its own
            if (originalInitializeIMP) {
                ((void(*)(Class, SEL))originalInitializeIMP)(cls, @selector(initialize));
            }
            
            // Swizzle any descendant of RCTViewComponentView that defines handleCommand:args:
            // itself. Skipping inherited implementations avoids re-wrapping a method that its
            // superclass's own +initialize already swizzled.
            if (cls != viewComponentView && [cls isSubclassOfClass:viewComponentView]) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wundeclared-selector"
                SEL handleCommandSel = @selector(handleCommand:args:);
#pragma clang diagnostic pop
                Method handleMethod = class_getInstanceMethod(cls, handleCommandSel);
                Method superHandleMethod = class_getInstanceMethod(class_getSuperclass(cls), handleCommandSel);

                if (handleMethod && handleMethod != superHandleMethod) {
                    swizzle_handleCommand_for_class(cls);
                }
            }
        });
        
        if (hasOwnInitialize) {
            // Replace RCTViewComponentView's own +initialize
            method_setImplementation(initializeMethod, newInitializeIMP);
        } else {
            // Add +initialize method specifically to RCTViewComponentView
            class_addMethod(object_getClass(viewComponentView), @selector(initialize), newInitializeIMP, "v@:");
        }
        
#ifdef DEBUG
        NSLog(@"FullStory: Set up lazy swizzling for RCTViewComponentView subclasses");
#endif
    });

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
#pragma clang diagnostic ignored "-Wundeclared-selector"
    SWIZZLE_BEGIN_INSTANCE(RNNComponentViewController, @selector(renderReactViewIfNeeded), void) {
        SWIZZLED_METHOD();
        
        UIViewController *viewController = self;
        if ([self respondsToSelector:@selector(layoutInfo)]) {
            id layoutInfo = [self performSelector:@selector(layoutInfo)];
            // accessing the view controller's view directly will load the view if it isn't already,
            // which can cause an infinite loop as RNNComponentViewController's loadView calls the
            // function we're swizzling here
            RCTView *view = (RCTView *)[viewController viewIfLoaded];
            if (!view && [self respondsToSelector:@selector(reactView)]) {
                // the view controller's init also creates reactView as a child of the main view
                RCTView *reactView = [self performSelector:@selector(reactView)];
                if (reactView)
                    view = (RCTView *)reactView.superview;
            }
            if (view && [layoutInfo respondsToSelector:@selector(name)]) {
                set_fsAttribute(@{@"screen-name": [layoutInfo name]}, view);
            }
        } else {
            NSLog(@"RNNComponentViewController cannot communicate screen names to FullStory. Navigation events and screen selectors may not function correctly.");
        }
    } SWIZZLE_END;
#pragma clang pop
}
@end
