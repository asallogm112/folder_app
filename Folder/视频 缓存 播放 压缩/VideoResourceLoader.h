//
//  VideoResourceLoader.h
//  Folder
//
//  Created by chen on 2020/7/11.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>


NS_ASSUME_NONNULL_BEGIN

@interface VideoResourceLoader : NSObject

-(AVPlayerItem *)playerItemWithURL:(NSURL *)URL;

@end

NS_ASSUME_NONNULL_END
