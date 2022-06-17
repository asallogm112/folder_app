//
//  AudioDecoder.h
//  Folder
//
//  Created by chen on 2022/5/30.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AudioDecoder : NSObject

-(instancetype)initWithBytes:(char *)bytes;

-(void)decode:(void *)audioData size:(uint16_t)size;

-(void)dispose;

-(instancetype)init NS_UNAVAILABLE;
+(instancetype)new  NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
