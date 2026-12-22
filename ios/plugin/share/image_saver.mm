//
//  image_saver.m
//  share
//
//  Created by Kyoz on 11/07/2023.
//

#import <UIKit/UIKit.h>

#ifdef VERSION_4_0
#include "core/object/class_db.h"
#else
#include "core/class_db.h"
#endif

#include "image_saver.h"

UIViewController *get_top_view_controller() {
    UIWindow *window = nil;

    // Godot 4.6+ doesn't set the window of the app delegate anymore, so find it in the scenes
    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if (![scene isKindOfClass:[UIWindowScene class]]) {
                continue;
            }

            UIWindow *sceneWindow = ((UIWindowScene *)scene).windows.firstObject;
            if (sceneWindow == nil) {
                continue;
            }

            window = sceneWindow;
            if (scene.activationState == UISceneActivationStateForegroundActive) {
                break;
            }
        }
    }

    if (window == nil) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        window = [UIApplication sharedApplication].keyWindow;
#pragma clang diagnostic pop
    }

    // Can't present on a controller that is already presenting another one
    UIViewController *controller = window.rootViewController;
    while (controller.presentedViewController != nil) {
        controller = controller.presentedViewController;
    }

    return controller;
}

@implementation ImageSaver

+ (void) saveImage: (const String &) path {
  NSString * imagePath = [NSString stringWithUTF8String:path.utf8().get_data()];

  UIImage *image = [UIImage imageWithContentsOfFile:imagePath];

  if (image == nil) {
      NSLog(@"[GodotShare] Can't load image at path: %@", imagePath);
      [self finishWithSuccess:NO];
      return;
  }

  UIImageWriteToSavedPhotosAlbum(image, self, @selector(image:didFinishSavingWithError:contextInfo:), nil);
}

+ (void) finishWithSuccess: (BOOL) success {
  Share *share = Share::get_singleton();
  if (share == NULL) {
      return;
  }

  if (success) {
      share->emit_signal("saved_to_gallery");
  } else {
      share->emit_signal("share_error", "ERROR_SAVE_TO_GALLERY");
  }
}

+ (void) image: (UIImage *) image didFinishSavingWithError: (NSError *) error contextInfo: (void *) contextInfo {
  // Godot signals and UI must run on the main thread
  dispatch_async(dispatch_get_main_queue(), ^{
      [self finishWithSuccess:error == nil];

      if (error != nil) {
          [self showPermissionAlert:error];
      }
  });
}

+ (void) showPermissionAlert: (NSError *) error {
      NSLog(@"Error during saving image: %@", error);
      UIAlertController * alert = [UIAlertController
                                   alertControllerWithTitle:@"Permission required"
                                   message:@"The app need Add Only permission to add image to your gallery?"
                                   preferredStyle:UIAlertControllerStyleAlert];
      
      
      UIAlertAction* yesButton = [UIAlertAction
                                  actionWithTitle:@"Yes"
                                  style:UIAlertActionStyleDefault
                                  handler:^(UIAlertAction * action) {
            [[UIApplication sharedApplication]
             openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString]
             options:[[NSDictionary alloc] init]
             completionHandler:^(BOOL success) {
            }];

      }];
      
      UIAlertAction* noButton = [UIAlertAction
                                 actionWithTitle:@"No"
                                 style:UIAlertActionStyleDefault
                                 handler:^(UIAlertAction * action) {
          // Do nothing
      }];
      
      [alert addAction:noButton];
      [alert addAction:yesButton];

      [get_top_view_controller() presentViewController:alert animated:YES completion:nil];
}

@end
