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
    if ([self sharedUser]) {
        return YES;
    }
    return NO;
}

+(void)update_user_push_setting{
    
    [HttpClient GET:@"push_setting/global_push_settings" parameters:@{} success:^(id  _Nonnull json) {
        
        NSDictionary *dic = json[@"data"];
        UserEntity.sharedUser.push_setting_dic = dic;
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

@end
