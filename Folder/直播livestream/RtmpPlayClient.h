//
//  RtmpPlayClient.h
//  Folder
//
//  Created by chen on 2022/6/7.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class RtmpPlayClient;

@protocol RtmpClientDelegate <NSObject>

-(void)rtmpDidDisconnect:(RtmpPlayClient *)client;

@end

@interface RtmpPlayClient : NSObject

@property (nonatomic, weak) id<RtmpClientDelegate> delegate;

-(BOOL)startPlaying:(NSDictionary *)dic;
-(BOOL)stopPlaying;

@end

NS_ASSUME_NONNULL_END
