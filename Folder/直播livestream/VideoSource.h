//
//  VideoSource.h
//  Folder
//
//  Created by chen on 2022/5/17.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "AVFrame.h"

@class UIView;

NS_ASSUME_NONNULL_BEGIN

@interface VideoSource : NSObject

@property (nonatomic, weak) id<AVFrameDelegate> delegate;

-(instancetype)initWithView:(UIView *)view;
-(void)toggleRunning;


-(instancetype)init NS_UNAVAILABLE;
+(instancetype)new  NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
