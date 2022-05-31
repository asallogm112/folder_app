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

-(void)decode:(void *)audioData size:(uint16_t)size;
@end

NS_ASSUME_NONNULL_END
