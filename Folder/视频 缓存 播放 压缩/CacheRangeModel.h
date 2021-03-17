//
//  CacheRangeModel.h
//  Folder
//
//  Created by chen on 2020/7/23.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CacheRangeModel : NSObject
@property (nonatomic, assign) BOOL isLocal;
@property (nonatomic, assign) NSRange range;
@end

NS_ASSUME_NONNULL_END
