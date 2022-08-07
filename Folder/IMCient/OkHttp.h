//
//  OkHttp.h
//  Nearby
//
//  Created by chen on 2020/2/27.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AFNetworking.h>
#import "Toast.h"
#import <AliyunOSSiOS.h>

NS_ASSUME_NONNULL_BEGIN

@interface OkHttp : NSObject

+(void)GET:(NSString *)URLString parameters:(nullable id)parameters success:(void (^)(id json))success failure:(void (^)(id error))failure;

+(void)POST:(NSString *)URLString parameters:(nullable id)parameters success:(void (^)(id json))success failure:(void (^)(id error))failure;

//语音文件下载 *.caf (todo => use SDCache to deprecate this method)
+(void)DOWNLOAD:(NSString *)URLString parameters:(nullable id)parameters downloadURL:(NSURL *)downloadURL success:(void (^)(id json))success failure:( void (^)(id error))failure;

//web业务, 上传图片 batch upload images (deprecated to be removed)
+(void)uploadAssetImages:(NSArray *)photoArray directory:(NSString *)directory image_id:(NSString *)image_id success:(void (^)(NSArray *imageDicArray))success failure:(void (^)(id error))failure;
//web业务, 上传图片 batch upload images
+(void)uploadAssetImages:(NSArray *)photoArray directory:(NSString *)directory image_id:(NSString *)image_id progress:(nullable OSSNetworkingUploadProgressBlock)progress success:(void (^)(NSArray *imageDicArray))success failure:(void (^)(id error))failure;


//IM, upload image,video (deprecated to be removed)
+(void)uploadData:(NSData *)data file_format:(NSString *)file_format success:(void (^)(NSString *oss_uri))success failure:(void (^)(id error))failure;
+(void)uploadData:(NSData *)data file_format:(NSString *)file_format progress:(nullable OSSNetworkingUploadProgressBlock)progress success:(void (^)(NSString *oss_uri))success failure:(void (^)(id error))failure;

@end

NS_ASSUME_NONNULL_END
