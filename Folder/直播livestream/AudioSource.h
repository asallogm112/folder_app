//
//  AudioSource.h
//  Folder
//
//  Created by chen on 2022/5/18.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "AVFrame.h"

NS_ASSUME_NONNULL_BEGIN

@interface AudioSource : NSObject

@property (nonatomic, strong) id<AVFrameDelegate> delegate;

-(void)toggleRunning;
@end

NS_ASSUME_NONNULL_END
