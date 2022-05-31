//
//  VideoDecoder.h
//  Folder
//
//  Created by chen on 2022/5/30.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVKit/AVKit.h>


NS_ASSUME_NONNULL_BEGIN

@protocol VideoDecoderDelegate <NSObject>

-(void)didDecodeFrame:(CMSampleBufferRef)sample;

@end

@interface VideoDecoder : NSObject
@property (nonatomic, weak) id<VideoDecoderDelegate> delegate;

-(instancetype)initWithData:(const uint8_t * __nonnull const * __nonnull)data size:(size_t *)size;

-(void)decode:(void *)data size:(size_t)size;

-(instancetype)init NS_UNAVAILABLE;
+(instancetype)new  NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
