//
//  share.m
//  share
//
//  Created by Kyoz on 11/07/2023.
//

#ifdef VERSION_4_0
#include "core/object/class_db.h"
#else
#include "core/class_db.h"
#endif

#import <UIKit/UIKit.h>

#include "share.h"
#include "image_saver.h"

Share *Share::instance = NULL;

static NSString *to_ns_string(const String &text) {
    NSString *result = [NSString stringWithUTF8String:text.utf8().get_data()];
    return result != nil ? result : @"";
}

static void present_share_sheet(NSArray *items, NSString *title, NSString *subject) {
    // UI must run on the main thread
    dispatch_async(dispatch_get_main_queue(), ^{
        UIViewController *controller = get_top_view_controller();

        if (controller == nil) {
            NSLog(@"[GodotShare] Could not find rootViewController!");
            if (Share::get_singleton()) {
                Share::get_singleton()->emit_signal("share_error", "ERROR_UNKNOWN");
            }
            return;
        }

        UIActivityViewController *avc = [[UIActivityViewController alloc] initWithActivityItems:items applicationActivities:nil];

        // Used by some apps, like Mail, Notes...
        if (subject.length > 0) {
            [avc setValue:subject forKey:@"subject"];
        }

        if (title.length > 0 && ![title isEqualToString:subject]) {
            [avc setValue:title forKey:@"title"];
        }

        // iPad needs a popover (or it will crash), show it at the center of the screen
        if (UIDevice.currentDevice.userInterfaceIdiom != UIUserInterfaceIdiomPhone) {
            avc.modalPresentationStyle = UIModalPresentationPopover;
            avc.popoverPresentationController.sourceView = controller.view;
            avc.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(controller.view.bounds), CGRectGetMidY(controller.view.bounds), 0, 0);
            avc.popoverPresentationController.permittedArrowDirections = UIPopoverArrowDirection(0);
        }

        [controller presentViewController:avc animated:YES completion:nil];
    });
}

Share::Share() {
    instance = this;
    NSLog(@"initialize share");
}

Share::~Share() {
    if (instance == this) {
        instance = NULL;
    }
    NSLog(@"deinitialize share");
}

Share *Share::get_singleton() {
    return instance;
};


void Share::_bind_methods() {
    ADD_SIGNAL(MethodInfo("share_error", PropertyInfo(Variant::STRING, "error_code")));
    ADD_SIGNAL(MethodInfo("saved_to_gallery"));

    ClassDB::bind_method("shareText", &Share::shareText);
    ClassDB::bind_method("shareImage", &Share::shareImage);
    ClassDB::bind_method("saveImageToGallery", &Share::saveImageToGallery);
}

void Share::shareText(const String &title, const String &subject, const String &content) {
    NSLog(@"[GodotShare] called shareText()");

    present_share_sheet(@[to_ns_string(content)], to_ns_string(title), to_ns_string(subject));
}

void Share::shareImage(const String &image_path, const String &title, const String &subject, const String &content) {
    NSLog(@"[GodotShare] called shareImage()");

    NSString *imagePath = to_ns_string(image_path);
    UIImage *image = [UIImage imageWithContentsOfFile:imagePath];

    if (image == nil) {
        NSLog(@"[GodotShare] Image is NIL at path: %@", imagePath);
        emit_signal("share_error", "ERROR_IMAGE_FILE");
        return;
    }

    present_share_sheet(@[to_ns_string(content), image], to_ns_string(title), to_ns_string(subject));
}

void Share::saveImageToGallery(const String &image_path) {
    NSLog(@"[GodotShare] called saveImageToGallery()");

    [ImageSaver saveImage:image_path];
}

