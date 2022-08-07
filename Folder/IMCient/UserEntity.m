//
//  UserEntity.m
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "UserEntity.h"
#import <MJExtension.h>
#import "OkHttp.h"

@implementation UserEntity

static UserEntity *_sharedUser;

+(instancetype)sharedUser{
    
    if (_sharedUser == nil) {
        NSString *path = [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0] stringByAppendingPathComponent:@"User.archive"];
        
        if (@available(iOS 12, *)) {
            NSData *data = [NSData dataWithContentsOfFile:path];
            NSDictionary *dic = [NSKeyedUnarchiver unarchivedObjectOfClass:[NSDictionary class] fromData:data error:nil];
            if (dic.allKeys.count > 0) {
                _sharedUser = [UserEntity mj_objectWithKeyValues:dic];
            }
        } else {
            
            NSDictionary *dic = [NSKeyedUnarchiver unarchiveObjectWithFile:path];
            if (dic.allKeys.count > 0) {
                _sharedUser = [UserEntity mj_objectWithKeyValues:dic];
            }
        }
    }
    return _sharedUser;
}

+(BOOL)isLogin{
    if ([UserEntity sharedUser].user_id) {
        return YES;
    }
    return NO;
}

+(BOOL)logOut{
    _sharedUser = nil;
    
    NSString *path = [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0] stringByAppendingPathComponent:@"User.archive"];
    
    if (@available(iOS 12.0, *)) {
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject:@{} requiringSecureCoding:YES error:nil];
        [data writeToFile:path options:(NSDataWritingAtomic) error:nil];
    } else {
        [NSKeyedArchiver archiveRootObject:@{} toFile:path];
    }
    return YES;
}

+(void)update_user_push_setting{
    
    if ([self isLogin] == NO) {
        return;
    }
    [OkHttp GET:@"msg/get_global_push_settings" parameters:nil success:^(id  _Nonnull json) {
        
        NSDictionary *dic = json[@"data"];
        UserEntity.sharedUser.push_setting_dic = dic;
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

@end
