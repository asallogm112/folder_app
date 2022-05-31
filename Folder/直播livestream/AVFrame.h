//
//  VideoFrame.h
//  Folder
//
//  Created by chen on 2022/5/17.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>

@class AVFrame;

NS_ASSUME_NONNULL_BEGIN

@protocol AVFrameDelegate <NSObject>

-(void)didEncodeAudio:(AVFrame *)frame;
-(void)didEncodeVideo:(AVFrame *)frame;

@end


@interface AVFrame : NSObject

@property (nonatomic, strong) NSData *data;
@property (nonatomic, strong) NSData *sps;
@property (nonatomic, strong) NSData *pps;

@property (nonatomic, assign) BOOL keyframe;
@property (nonatomic, assign) uint32_t timestamp;

@end

NS_ASSUME_NONNULL_END
