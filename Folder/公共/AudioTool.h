//
//  AudioTool.h
//  NettyTest
//
//  Created by chen on 2020/1/6.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h> 

NS_ASSUME_NONNULL_BEGIN

@class AVPlayer;

@interface AudioTool : NSObject

@property (nonatomic, strong) AVPlayer *player;
@property (nonatomic,strong,nullable) NSURL *currentAudioURL;

+(instancetype)instance;
-(void)makeAudioSentAndReceivedSound;

//deprecated
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
