//
//  VideoDownloader.h
//  Folder
//
//  Created by chen on 2020/7/21.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import "VideoCache.h"
#import <MobileCoreServices/MobileCoreServices.h>

NS_ASSUME_NONNULL_BEGIN

@interface VideoDownloader : NSObject

@property (nonatomic, strong) AVAssetResourceLoadingRequest *loadingRequest;
@property (nonatomic, strong) VideoCache *videoCache;
-(void)download;
-(void)cancel;

@end

NS_ASSUME_NONNULL_END
