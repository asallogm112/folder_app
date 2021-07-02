//
//  VideoExport.h
//  Folder
//
//  Created by chen on 2020/7/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface VideoExport : NSObject

+ (void)exportVideoWithURL:(NSURL *)videoURL completion:(void (^)(NSURL *outputURL))completion;

@end

NS_ASSUME_NONNULL_END
