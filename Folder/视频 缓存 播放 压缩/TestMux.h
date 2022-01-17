//
//  TestMux.h
//  Folder
//
//  Created by chen on 2021/11/3.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <VideoToolbox/VideoToolbox.h>

NS_ASSUME_NONNULL_BEGIN

@interface TestMux : NSObject

-(void)encode:(CMSampleBufferRef)sampleBuffer;
-(void)finish;
@end

NS_ASSUME_NONNULL_END
