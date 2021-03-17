//
//  WebViewCache.m
//  Folder
//
//  Created by chen on 2020/7/30.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "WebViewCache.h"
#import <SDWebImage.h>
#import <CommonCrypto/CommonDigest.h>
#import <objc/message.h>

@interface WebViewCache ()<NSURLSessionDataDelegate>
@property (nonatomic, strong) NSURLSession *session;
@property (nonatomic, strong) NSMutableData *mutableData;
@property (nonatomic, strong) SDDiskCache *diskCache;
@end

@implementation WebViewCache

+(BOOL)canInitWithRequest:(NSURLRequest *)request{
    
    NSLog(@"   ---   canInit:   %@ ---   ",request.URL.absoluteString);
    id isHandled = [NSURLProtocol propertyForKey:@"isHandled" inRequest:request];
    if (isHandled) {
        return NO;
    }else{
        return YES;
    }
}

+(NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request{
    NSLog(@"   ---   canonical:   %@ ---   ",request.URL.absoluteString);
    return request;
}

-(void)startLoading{
    NSLog(@"   ---   start loading:   %@ ---   %p",self.request.URL.absoluteString,self);
    
    id isHandled = [NSURLProtocol propertyForKey:@"isHandled" inRequest:self.request];
    if (isHandled) {
        return;
    }
    
    NSMutableURLRequest *request =(NSMutableURLRequest *)self.request;
    [NSURLProtocol setProperty:@(YES) forKey:@"isHandled" inRequest:request];
     
    NSString *extension = request.URL.pathExtension;
    NSData *data = [self.diskCache dataForKey:request.URL.absoluteString];
    
    if (data.length) {
        NSURLResponse *response = [[NSURLResponse alloc]initWithURL:self.request.URL MIMEType:extension expectedContentLength:-1 textEncodingName:nil];
        [self.client URLProtocol:self didReceiveResponse:response cacheStoragePolicy:NSURLCacheStorageAllowed];
          
        NSData *data = [self.diskCache dataForKey:request.URL.absoluteString];
        
        [self.client URLProtocol:self didLoadData:data];
        [self.client URLProtocolDidFinishLoading:self];
        NSLog(@"   ---   :   %@ ---   ",@"111");
    }else{

        NSURLSessionDataTask *task = [self.session dataTaskWithRequest:self.request];
        [task resume];
        NSLog(@"   ---   :   %@ ---   ",@"222");
    }
}

-(void)stopLoading{
    [self.session invalidateAndCancel];
    self.session = nil;
}

-(void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)dataTask didReceiveResponse:(NSURLResponse *)response completionHandler:(void (^)(NSURLSessionResponseDisposition))completionHandler{
    
    completionHandler(NSURLSessionResponseAllow);
}

-(void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)dataTask didReceiveData:(NSData *)data{
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.client URLProtocol:self didLoadData:data];
    });
    [self.mutableData appendData:data];
}

-(void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error{
      
    NSLog(@"   ---   Complete:   %@ ---   %ld ",task.currentRequest.URL,self.mutableData.length);
    if (error == nil) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.client URLProtocolDidFinishLoading:self];
        });
        if (self.mutableData.length) {
            [self.diskCache setData:self.mutableData forKey:task.originalRequest.URL.absoluteString];
            self.mutableData = nil;
        }
    }
}

-(NSURLSession *)session{
    if (_session == nil) {
        _session = [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration] delegate:self delegateQueue:nil];
    }
    return _session;
}

-(NSMutableData *)mutableData{
    if (_mutableData == nil) {
        _mutableData = [NSMutableData data];
    }
    return _mutableData;
}

- (SDDiskCache *)diskCache{
    if (_diskCache == nil) {
        NSString *rootDirectory = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
        rootDirectory = [rootDirectory stringByAppendingPathComponent:@"WebViewCache"];
        _diskCache = [[SDDiskCache alloc]initWithCachePath:rootDirectory config:SDImageCacheConfig.defaultCacheConfig];
    }
    return _diskCache;
}

#pragma mark -------------分割线------------------
+(void)registerProtocol{
    Class clazz = NSClassFromString([self base64Decode:@"V0tCcm93c2luZ0NvbnRleHRDb250cm9sbGVy"]); //
    SEL sel = NSSelectorFromString([self base64Decode:@"cmVnaXN0ZXJTY2hlbWVGb3JDdXN0b21Qcm90b2NvbDo="]); //registerSchemeForCustomProtocol:
 
    if ([clazz respondsToSelector:sel]) {
        #pragma clang diagnostic push
        #pragma clang diagnostic ignored "-Warc-performSelector-leaks"
        [clazz performSelector:sel withObject:@"http"];
        [clazz performSelector:sel withObject:@"https"];
        #pragma clang pop
    }
}

+(void)unregisterProtocol{
    Class clazz = NSClassFromString([self base64Decode:@"V0tCcm93c2luZ0NvbnRleHRDb250cm9sbGVy"]); //
    SEL sel = NSSelectorFromString([self base64Decode:@"dW5yZWdpc3RlclNjaGVtZUZvckN1c3RvbVByb3RvY29sOg=="]); //unRegisterSchemeForCustomProtocol:
       
    if ([clazz respondsToSelector:sel]) {
        #pragma clang diagnostic push
        #pragma clang diagnostic ignored "-Warc-performSelector-leaks"
        [clazz performSelector:sel withObject:@"http"];
        [clazz performSelector:sel withObject:@"https"];
        #pragma clang pop
    }
}

+(NSString *)base64Decode:(NSString *)source{
    NSData *data = [[NSData alloc]initWithBase64EncodedString:source options:0];
    return [[NSString alloc]initWithData:data encoding:NSUTF8StringEncoding];
}
  
+(BOOL)registerClass:(Class)protocolClass{
    [self registerProtocol];
    return [super registerClass:protocolClass];
}

+(void)unregisterClass:(Class)protocolClass{
    [self unregisterProtocol];
    [super unregisterClass:protocolClass];
}

@end
