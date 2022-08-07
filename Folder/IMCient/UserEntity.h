//
//  UserEntity.h
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface UserEntity : NSObject

@property (nonatomic, strong) NSString *user_id; 

@property (nonatomic, strong) NSString *password;

@property (nonatomic, strong) NSString *nickname;

@property (nonatomic, strong) NSString *phone;

@property (nonatomic, assign) NSInteger gender;

@property (nonatomic, strong) NSDate *birthday;

@property (nonatomic, strong) NSString *city;

@property (nonatomic, strong) NSString *city_id;

@property (nonatomic, strong) NSString *job;

@property (nonatomic, strong) NSString *signature;

@property (nonatomic, strong) NSString *open_id;

@property (nonatomic, strong) NSString *device_id;

@property (nonatomic, strong) NSString *os;

@property (nonatomic, strong) NSString *register_ip;
  
@property (nonatomic, strong) NSString *push_token;

@property (nonatomic, strong) NSDictionary *avatar;

@property (nonatomic, strong) NSDictionary *push_setting_dic;

@property (nonatomic, strong) NSDate *create_time;

@property (nonatomic, strong) NSDate *update_time;

+(instancetype)sharedUser;

+(BOOL)isLogin;

+(BOOL)logOut;

+(void)update_user_push_setting;

+ (instancetype)new  NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
