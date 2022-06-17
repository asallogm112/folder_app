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

-(void)didDecodeFrame:(CMSampleBufferRef)sampleBuffer;

@end

@interface VideoDecoder : NSObject

@property (nonatomic, weak) id<VideoDecoderDelegate> delegate;

-(instancetype)initWithBytes:(char *)bytes;

-(void)decode:(void *)data size:(size_t)size;

-(void)dispose;

-(instancetype)init NS_UNAVAILABLE;
+(instancetype)new  NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
