//
//  UserEntity.m
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "UserEntity.h"
#import <MJExtension.h>
#import "HttpClient.h"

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
    if ([UserEntity sharedUser].user_id) {
        return YES;
    }
    return NO;
}

+(void)update_user_push_setting{
    
    if ([self isLogin] == NO) {
        return;
    }
    [HttpClient GET:@"msg/get_global_push_settings" parameters:nil success:^(id  _Nonnull json) {
        
        NSDictionary *dic = json[@"data"];
        UserEntity.sharedUser.push_setting_dic = dic;
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

@end
