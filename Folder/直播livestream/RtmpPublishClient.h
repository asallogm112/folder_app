//
//  RtmpPublishClient.h
//  Folder
//
//  Created by chen on 2022/5/19.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class AVFrame;

@interface RtmpPublishClient : NSObject

-(instancetype)initWithHost:(NSString *)host;

-(BOOL)connect_to_rtmp;
-(void)disconnect;

-(void)sendAudio:(AVFrame *)frame;
-(void)sendVideo:(AVFrame *)frame;

+(instancetype)new  NS_UNAVAILABLE;
-(instancetype)init NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
