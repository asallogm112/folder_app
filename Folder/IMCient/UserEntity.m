//
//  UserEntity.m
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "UserEntity.h"
#import <MJExtension.h>


@implementation UserEntity

static UserEntity *_sharedUser;

+(instancetype)sharedUser{
    
    if (_sharedUser == nil) {
        NSString *path = [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0] stringByAppendingPathComponent:@"User.archive"];
        NSDictionary *user = [NSKeyedUnarchiver unarchiveObjectWithFile:path];
        _sharedUser = [UserEntity mj_objectWithKeyValues:user];
    }
    return _sharedUser;
}


+(BOOL)isLogin{
    if ([self sharedUser]) {
        return YES;
    }
    return NO;
}

@end
