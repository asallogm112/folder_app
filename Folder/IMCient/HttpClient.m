//
//  HttpClient.m
//  Nearby
//
//  Created by chen on 2020/2/27.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "HttpClient.h"
#import <AFNetworking.h>
#import "UserEntity.h"
#import "Utils.h"
#import <AliyunOSSiOS.h>
#import "AssetAlbumModel.h"
#import <SDWebImageWebPCoder/SDImageWebPCoder.h>


#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

@interface HttpClient()

@property (nonatomic, strong) AFHTTPSessionManager *manager;
@property (nonatomic, strong) OSSClient *oss_client;

@end

@implementation HttpClient

+(instancetype)sharedClient{
    static dispatch_once_t onceToken;
    static HttpClient *sharedClient;
    dispatch_once(&onceToken, ^{
        sharedClient = [[self alloc]init];
        [sharedClient commonInit];
    });
    return sharedClient;
}

-(void)commonInit{
    
    NSString *URLString = @"http://124.71.159.95:1111/"; //ecs
    URLString = @"http://192.168.1.100/";
    URLString = @"http://192.168.0.101/";
    
    if (TARGET_IPHONE_SIMULATOR) {
        URLString = @"http://127.0.0.1/";
    }
    
    AFHTTPSessionManager *manager = [[AFHTTPSessionManager alloc]initWithBaseURL:[NSURL URLWithString:URLString]];
    
    AFJSONRequestSerializer *jsonRequest = [AFJSONRequestSerializer serializer];
    jsonRequest.writingOptions = NSJSONWritingPrettyPrinted;
    jsonRequest.timeoutInterval = 15;
    manager.requestSerializer = jsonRequest;
     
    AFJSONResponseSerializer *jsonResponse = [[AFJSONResponseSerializer alloc]init];
    jsonResponse.readingOptions = NSJSONReadingMutableContainers;
    jsonResponse.removesKeysWithNullValues = YES;
    manager.responseSerializer = jsonResponse;
    
    self.manager = manager;
}
 
+(void)GET:(NSString *)URLString parameters:(id)parameters success:(void (^)(id json))success failure:(void (^)(NSError *error))failure{
    [[HttpClient sharedClient] sendRequestWithMethod:@"GET" URLString:URLString parameters:parameters uploadProgress:nil downloadProgress:nil success:success failure:failure];
}

+(void)POST:(NSString *)URLString parameters:(id)parameters success:(void (^)(id json))success failure:(void (^)(NSError *error))failure{
    [[HttpClient sharedClient] sendRequestWithMethod:@"POST" URLString:URLString parameters:parameters uploadProgress:nil downloadProgress:nil success:success failure:failure];
}

/// 下载语音,缓存本地,离线播放
+(void)DOWNLOAD:(NSString *)URLString parameters:(id)parameters downloadURL:(NSURL *)downloadURL success:(void (^)(id json))success failure:(void (^)(NSError *error))failure{
    [[HttpClient sharedClient] sendRequestWithMethod:@"POST" URLString:URLString parameters:parameters uploadProgress:nil downloadProgress:nil success:success failure:failure];
}
 
- (void)sendRequestWithMethod:(NSString *)method
                                       URLString:(NSString *)URLString
                                       parameters:(id)parameters
                                       uploadProgress:(void (^)(NSProgress *uploadProgress)) uploadProgress
                                       downloadProgress:(void (^)(NSProgress *downloadProgress)) downloadProgress
                                       success:(void (^)(id))success
                                       failure:(void (^)(NSError *))failure
{
    NSMutableDictionary *request_params = [NSMutableDictionary dictionaryWithDictionary:parameters];
    
    NSMutableDictionary *base_params = [NSMutableDictionary dictionary];
    [base_params setValue:[Utils token] forKey:@"token"];
    [base_params setValue:[Utils getDeviceID] forKey:@"device_id"];
    [base_params setValue:[UIDevice currentDevice].systemName forKey:@"os"];
    [base_params setValue:[UIDevice currentDevice].name forKey:@"phone_name"];
    [base_params setValue:[UIDevice currentDevice].model forKey:@"phone_model"];
    [base_params setValue:[UIDevice currentDevice].systemVersion forKey:@"os_version"];
    [base_params setValue:[NSBundle.mainBundle.infoDictionary objectForKey:@"CFBundleShortVersionString"]  forKey:@"app_version"];
    
    //timestamp
    [base_params setValue:@([[NSDate date] timeIntervalSince1970]) forKey:@"update_timestamp"];
    [request_params setValue:@([[NSDate date] timeIntervalSince1970]) forKey:@"update_timestamp"];
    
    [request_params addEntriesFromDictionary:base_params];
    
    if (UserEntity.sharedUser.user_id.length > 0) {
        [base_params setValue:UserEntity.sharedUser.user_id forKey:@"user_id"];
        [request_params setValue:UserEntity.sharedUser.user_id forKey:@"user_id"];
    }
     
    NSError *serializationError = nil;
    
    NSMutableURLRequest *request = [self.manager.requestSerializer requestWithMethod:method URLString:[[NSURL URLWithString:URLString relativeToURL:self.manager.baseURL] absoluteString] parameters:request_params error:&serializationError];
    if (serializationError) {
        if (failure) {
            failure(serializationError);
        }
        return;
    }
    
    NSURLSessionTask *dataTask = [self.manager dataTaskWithRequest:request
                          uploadProgress:uploadProgress
                        downloadProgress:downloadProgress
                       completionHandler:^(NSURLResponse *response, id json, NSError *error) {
        if (error) {
            [Toast showWithText:error.userInfo[NSLocalizedDescriptionKey] inView:nil];
            if (failure) {
                failure(error);
            }
        }else{
            UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
            UIViewController *vc = navi.visibleViewController;
            
            [Toast showWithText:json[@"msg"] inView:vc.view];
            
            if ([json[@"success"] boolValue] == YES) {
                if (success) {
                   success(json);
                }
            }else{
                if (failure){
                    failure(nil); //服务器出错 , error传nil,取msg值
                }
            }
        }
    }];
    
    [dataTask resume];
}


+(void)uploadImages:(NSArray *)photos directory:(NSString *)directory image_id:(NSString *)image_id success:(void (^)(NSArray * imageDicArray))success failure:(void (^)(NSError *error))failure{
    [[self sharedClient] uploadImages:photos directory:directory image_id:image_id success:success failure:failure];
}

-(void)uploadImages:(NSArray *)photos directory:(NSString *)directory image_id:(NSString *)image_id success:(void (^)(NSArray *imageDicArray))success failure:(void (^)(NSError *error))failure {
   
    if (photos.count == 0) {
        return;
    }
    OSSPutObjectRequest *putObject = [[OSSPutObjectRequest alloc]init];
    putObject.bucketName = @"folder-app";
    
    NSString *user_id = [Utils md5:UserEntity.sharedUser.user_id]; 
      
    NSMutableArray *imageDicArray = [NSMutableArray new];
    
    for (AssetPhotoModel *model in photos) {

        if ([model isKindOfClass:[AssetPhotoModel class]] == NO) {
            continue;
        }
        uint32_t random = arc4random_uniform(100 * 10000); //uint32_t >0 正数
        int timestamp = [[NSDate date] timeIntervalSince1970];
        NSString *filename = [NSString stringWithFormat:@"%d_%d",timestamp ,timestamp + random];
        
        //relative_url = web/user_id/filename.jpg
        NSString *relative_url = [NSString stringWithFormat:@"%@/%@/%@.jpg",directory,user_id,filename];
         
        //start
        NSMutableDictionary *imageJson = [NSMutableDictionary new];
        imageJson[@"image_id"] = image_id;
        imageJson[@"image_small"] = [NSString stringWithFormat:@"%@/small",relative_url];
        imageJson[@"image_large"] = [NSString stringWithFormat:@"%@/large",relative_url];
        imageJson[@"image_width"] = [NSString stringWithFormat:@"%.0f",model.bigImage.size.width];
        imageJson[@"image_height"] = [NSString stringWithFormat:@"%.0f",model.bigImage.size.height];
        [imageDicArray addObject:imageJson];
        //end
        
        NSData *uploadingData = [SDImageWebPCoder.sharedCoder encodedDataWithImage:model.bigImage format:(SDImageFormatWebP) options:@{}];
        
        uploadingData = [SDImageHEICCoder.sharedCoder encodedDataWithImage:model.bigImage format:0 options:@{}];
        
        putObject.objectKey = relative_url;
        putObject.uploadingData = uploadingData;
        
        OSSTask * putTask = [self.oss_client putObject:putObject];
         
        [putTask continueWithBlock:^id(OSSTask *task) {
            dispatch_async(dispatch_get_main_queue(), ^{
                
                if (task.error) {
                    if (failure) {
                        failure(task.error);
                    }
                    [Toast showWithText:task.error.userInfo[@"ErrorMessage"] ? : @"图片上传失败,请稍后重试" inView:nil];
                }else{
                    if (success) {
                        success(imageDicArray);
                    }
                }
            });
            return nil;
        }];
    }
}

+(void)uploadMedia:(NSData *)data file_format:(NSString *)file_format success:(void (^)(NSString *oss_relative_url))success failure:(void (^)(NSError *error))failure{
    
    [[self sharedClient] uploadMedia:data file_format:file_format success:success failure:failure];
}

-(void)uploadMedia:(NSData *)data file_format:(NSString *)file_format success:(void (^)(NSString *oss_relative_url))success failure:(void (^)(NSError *error))failure{
    
    OSSPutObjectRequest *putObject = [[OSSPutObjectRequest alloc]init];
    putObject.bucketName = @"folder-app";
    
    NSString *user_id = [Utils md5:UserEntity.sharedUser.user_id];
    
    uint32_t random = arc4random_uniform(10000 * 10000);
    int timestamp = [[NSDate date] timeIntervalSince1970];
    NSString *filename = [NSString stringWithFormat:@"%d_%d",timestamp ,timestamp + random];
    
    //URL:web/user_id/filename.jpg
    NSString *relative_url = [NSString stringWithFormat:@"im/%@/%@.%@",user_id,filename,file_format];
    putObject.uploadingData = data;
    putObject.objectKey = relative_url;
    
    OSSTask * putTask = [self.oss_client putObject:putObject];
    
    [putTask continueWithBlock:^id(OSSTask *task) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (task.error) {
                if (failure) {
                    failure(task.error);
                }
                [Toast showWithText:task.error.userInfo[@"ErrorMessage"] ? : @"上传失败,请稍后重试" inView:nil];
            }else{
                if (success) {
                    success(relative_url);
                }
            }
        });
        return nil;
    }];
}

-(OSSClient *)oss_client{
    if (_oss_client == nil) {
        OSSStsTokenCredentialProvider *provider = [[OSSStsTokenCredentialProvider alloc] initWithAccessKeyId:@"LTAI4FgdqMaN2A9SEuAXwtdV" secretKeyId:@"PC6iT8Rd8QkflZ3mOh40Is4AJ52m1z" securityToken:@""];
        _oss_client = [[OSSClient alloc]initWithEndpoint:@"oss-cn-shanghai.aliyuncs.com" credentialProvider:provider];
    }
    return _oss_client;
}
@end

#pragma clang diagnostic pop
