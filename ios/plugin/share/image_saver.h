//
//  image_saver.h
//  share
//
//  Created by Kyoz on 11/07/2023.
//

#ifndef image_saver_h
#define image_saver_h

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

#include "share.h"

// The view controller that is on top of the screen, nil if there is no window
UIViewController *get_top_view_controller();

@interface ImageSaver: NSObject

+(void)saveImage:(const String &)path;

@end

#endif /* image_saver_h */
