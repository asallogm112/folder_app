//
//  HttpClient.h
//  Nearby
//
//  Created by chen on 2020/2/27.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AFNetworking.h>
#import "Toast.h"

NS_ASSUME_NONNULL_BEGIN

@interface HttpClient : NSObject
@property (nonatomic, assign) bool is_at_home;

+(void)GET:(NSString *)URLString parameters:(nullable id)parameters success:(void (^)(id json))success failure:(void (^)(NSError *error))failure;

+(void)POST:(NSString *)URLString parameters:(nullable id)parameters success:(void (^)(id json))success failure:(void (^)(NSError *error))failure;

//语音文件下载 *.caf (todo => use SDCache to deprecate this method)
+(void)DOWNLOAD:(NSString *)URLString parameters:(nullable id)parameters downloadURL:(NSURL *)downloadURL success:(void (^)(id json))success failure:( void (^)(NSError *error))failure;

//web业务, 上传图片 batch upload images
+(void)uploadAssetImages:(NSArray *)photoArray directory:(NSString *)directory image_id:(NSString *)image_id success:(void (^)(NSArray *imageDicArray))success failure:(void (^)(NSError *error))failure;

//IM, upload image,video
+(void)uploadData:(NSData *)data file_format:(NSString *)file_format success:(void (^)(NSString *oss_uri))success failure:(void (^)(NSError *error))failure;

//+(void)JSON:(NSString *)URLString parameters:(nullable id)parameters success:(void (^)(id json))success failure:(void (^)(NSError *error))failure;
@end

NS_ASSUME_NONNULL_END
