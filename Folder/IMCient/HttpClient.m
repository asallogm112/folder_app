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

@property (nonatomic, strong) OSSClient *oss_client;
@property (nonatomic, strong) AFHTTPSessionManager *manager;
@property (nonatomic, strong) NSDateFormatter *date_formatter;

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

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.is_at_home = 1;
    }
    return self;
}

-(void)commonInit{
    
    NSString *URLString = @"http://124.71.159.95:1111/"; //aliyun ecs
    URLString = @"http://192.168.1.30/"; //company
    if (self.is_at_home) {
        URLString = @"http://192.168.0.101/"; //home
    }
    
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

// 下载语音,缓存本地,离线播放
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
    [base_params setValue:[Utils createToken] forKey:@"token"];
    [base_params setValue:[Utils getDeviceID] forKey:@"device_id"];
    [base_params setValue:[UIDevice currentDevice].systemName forKey:@"os"];
    [base_params setValue:[UIDevice currentDevice].name forKey:@"phone_name"];
    [base_params setValue:[UIDevice currentDevice].model forKey:@"phone_model"];
    [base_params setValue:[UIDevice currentDevice].systemVersion forKey:@"os_version"];
    [base_params setValue:[NSBundle.mainBundle.infoDictionary objectForKey:@"CFBundleShortVersionString"]  forKey:@"app_version"];
    
    //timestamp
    NSNumber *timestamp = [NSNumber numberWithInt:[[NSDate date] timeIntervalSince1970]];
    
    [base_params setValue:timestamp forKey:@"update_timestamp"];
    [base_params setValue:timestamp forKey:@"create_timestamp"];
    
    [request_params setValue:timestamp forKey:@"update_timestamp"];
    [request_params setValue:timestamp forKey:@"create_timestamp"];
        
    if (UserEntity.sharedUser.user_id.length > 0) {
        [base_params setValue:UserEntity.sharedUser.user_id forKey:@"user_id"];
        [request_params setValue:UserEntity.sharedUser.user_id forKey:@"user_id"];
    }
    [request_params addEntriesFromDictionary:base_params];
     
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
        if (error != nil) {
            [Toast showWithText:error.userInfo[NSLocalizedDescriptionKey] inView:nil];
            if (failure) {
                failure(error);
            }
        }else{
            UIWindow *keyWindow = (id)UIApplication.sharedApplication.keyWindow;
            
            [Toast showWithText:json[@"msg"] inView:keyWindow];
            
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


+(void)uploadAssetImages:(NSArray *)photoArray directory:(NSString *)directory image_id:(NSString *)image_id success:(void (^)(NSArray * imageDicArray))success failure:(void (^)(NSError *error))failure{
    [[self sharedClient] uploadAssetImages:photoArray directory:directory image_id:image_id success:success failure:failure];
}

-(void)uploadAssetImages:(NSArray *)photoArray directory:(NSString *)directory image_id:(NSString *)image_id success:(void (^)(NSArray *imageDicArray))success failure:(void (^)(NSError *error))failure {
   
    if (photoArray.count == 0) {
        return;
    }
    OSSPutObjectRequest *putRequest = [[OSSPutObjectRequest alloc]init];
    putRequest.bucketName = @"folder-app";
    
    NSString *user_id = UserEntity.sharedUser.user_id;
      
    NSMutableArray *imageDicArray = [NSMutableArray new];
    
    NSNumber *timestamp = [NSNumber numberWithInt:[[NSDate date] timeIntervalSince1970]];

    for (AssetPhotoModel *model in photoArray) {

        if ([model isKindOfClass:[AssetPhotoModel class]] == NO) {
            continue;
        }
        NSString *filename = [NSString stringWithFormat:@"%@_%@",[self.date_formatter stringFromDate:[NSDate date]], [Utils randomStringId]];
        
        //oss_uri = web/user_id/filename.jpg
        NSString *oss_uri = [NSString stringWithFormat:@"%@/%@/%@.jpg",directory,user_id,filename];
        
        //json start
        NSMutableDictionary *image_dic = [NSMutableDictionary new];
        image_dic[@"user_id"] = user_id;
        image_dic[@"image_id"] = image_id;
        image_dic[@"image_uri"] = oss_uri;
        image_dic[@"create_timestamp"] = timestamp;
        image_dic[@"image_width"] = [NSString stringWithFormat:@"%.0f",model.bigImage.size.width];
        image_dic[@"image_height"] = [NSString stringWithFormat:@"%.0f",model.bigImage.size.height];
        [imageDicArray addObject:image_dic];
        //end json
        
        //sys_compress_size: 689056 , webp_compress_size: 321260, ratio: 2:1
        NSData *uploadingData = UIImageJPEGRepresentation(model.bigImage, 1);
        
        putRequest.objectKey = oss_uri;
        putRequest.uploadingData = uploadingData;
        
        OSSTask * putTask = [self.oss_client putObject:putRequest];
         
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

+(void)uploadData:(NSData *)data file_format:(NSString *)file_format success:(void (^)(NSString *oss_uri))success failure:(void (^)(NSError *error))failure{
    
    [[self sharedClient] uploadData:data file_format:file_format success:success failure:failure];
}

-(void)uploadData:(NSData *)data file_format:(NSString *)file_format success:(void (^)(NSString *oss_uri))success failure:(void (^)(NSError *error))failure{
    
    OSSPutObjectRequest *putRequest = [[OSSPutObjectRequest alloc]init];
    putRequest.bucketName = @"folder-app";
    
    NSString *filename = [NSString stringWithFormat:@"%@_%@",[self.date_formatter stringFromDate:[NSDate date]], [Utils randomStringId]];
    
    NSString *user_id = [Utils md5:UserEntity.sharedUser.user_id];
    
    //URL:web/user_id/filename.jpg
    NSString *oss_uri = [NSString stringWithFormat:@"im/%@/%@.%@",user_id,filename,file_format];
    putRequest.uploadingData = data;
    putRequest.objectKey = oss_uri;
    
    OSSTask * putTask = [self.oss_client putObject:putRequest];
    
    [putTask continueWithBlock:^id(OSSTask *task) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (task.error) {
                if (failure) {
                    failure(task.error);
                }
                [Toast showWithText:task.error.userInfo[@"ErrorMessage"] ? : @"上传失败,请稍后重试" inView:nil];
            }else{
                if (success) {
                    success(oss_uri);
                }
            }
        });
        return nil;
    }];
}

-(OSSClient *)oss_client{ //todo
    if (_oss_client == nil) {
        OSSStsTokenCredentialProvider *provider = [[OSSStsTokenCredentialProvider alloc] initWithAccessKeyId:@"LTAI4FgdqMaN2A9SEuAXwtdV" secretKeyId:@"PC6iT8Rd8QkflZ3mOh40Is4AJ52m1z" securityToken:@""];
        _oss_client = [[OSSClient alloc]initWithEndpoint:@"oss-cn-shanghai.aliyuncs.com" credentialProvider:provider];
    }
    return _oss_client;
}

-(NSDateFormatter *)date_formatter{
    if (_date_formatter == nil) {
        _date_formatter = [[NSDateFormatter alloc]init];
        _date_formatter.dateFormat = @"yyMMddhhmmss";
    }
    return _date_formatter;
}

@end

#pragma clang diagnostic pop
