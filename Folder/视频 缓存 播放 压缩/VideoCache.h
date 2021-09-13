//
//  VideoCache.h
//  Folder
//
//  Created by chen on 2020/7/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface VideoCache : NSObject 

-(instancetype)initWithURL:(NSString *)videoURL;

-(void)addData:(NSData *)data location:(long long)location;

-(NSData *)dataFromOffset:(long long)offset length:(long long)length;

-(void)addAttributes:(NSDictionary *)attributes;

-(NSDictionary *)fileAttributes;

-(NSMutableArray *)filterCachedRange:(NSRange)range;

-(void)clearAllCache;
@end

NS_ASSUME_NONNULL_END
