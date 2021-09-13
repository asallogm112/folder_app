//
//  VideoDownloader.m
//  Folder
//
//  Created by chen on 2020/7/21.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "VideoDownloader.h"
#import "CacheRangeModel.h"
#import "Toast.h"

#define NSLog(FORMAT, ...) printf("%s\n", [[NSString stringWithFormat:FORMAT, ##__VA_ARGS__] UTF8String]);

@interface VideoDownloader ()<NSURLSessionDataDelegate>
@property (nonatomic, strong) NSURLSession *session;
@property (nonatomic, strong) NSMutableArray *requestedRangeArray;
@property (nonatomic, assign) long long location;
@property (nonatomic, assign) BOOL isCancelled;
@property (nonatomic, strong) NSMutableData *bufferData;
@end

@implementation VideoDownloader
 
-(void)download{
    
    self.bufferData = [NSMutableData data];
    
    NSDictionary *info = [self.videoCache fileAttributes];
      
    AVAssetResourceLoadingContentInformationRequest *contentInfo = self.loadingRequest.contentInformationRequest;
    if (contentInfo && contentInfo.contentType == nil) {
        contentInfo.contentType = info[@"Content-Type"];
        contentInfo.contentLength = [info[@"Content-Length"] longLongValue];
        contentInfo.byteRangeAccessSupported = YES;
    }
    
    long long offset = self.loadingRequest.dataRequest.requestedOffset;
    NSInteger length = self.loadingRequest.dataRequest.requestedLength; //requestedLength : 16k
    
    NSRange requestedRange = NSMakeRange(offset, length);
      
    _requestedRangeArray = [self.videoCache filterCachedRange:requestedRange]; //把请求的requestedRange, 过滤掉 cached,拆解成 一段一段 [0-2],[2-100]
    
    [self serialDownload];
}

-(void)serialDownload{
    if (self.isCancelled) {
        return;
    }
    if (self.requestedRangeArray.count) {
        
        CacheRangeModel *model = _requestedRangeArray.firstObject;
        [self.requestedRangeArray removeObject:model];
        NSRange range = model.range;
        
        if (model.isLocal) {
            
            NSData *data = [self.videoCache dataFromOffset:range.location length:range.length];
            [self.loadingRequest.dataRequest respondWithData:data];
            [self serialDownload]; //递归下载
        }else{
            self.location = range.location;
            
            NSString *url = self.loadingRequest.request.URL.absoluteString;
            url = [url stringByReplacingOccurrencesOfString:@"VideoCache:" withString:@""];
            NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:url]];
            
            NSString *header = [NSString stringWithFormat:@"bytes=%lu-%lu",range.location, range.location + range.length - 1];
            [request setValue:header forHTTPHeaderField:@"Range"];
            NSURLSessionDataTask *task = [self.session dataTaskWithRequest:request];
            [task resume];
        }
    }else{
        [self.loadingRequest finishLoading];
    }
}

-(void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)dataTask didReceiveResponse:(NSURLResponse *)response completionHandler:(void (^)(NSURLSessionResponseDisposition))completionHandler{
     
    AVAssetResourceLoadingContentInformationRequest *contentInfo = self.loadingRequest.contentInformationRequest;
    
    NSLog(@"-----didReceiveResponse : %@ ---- : \n: \n",self.loadingRequest.dataRequest);
    NSLog(@"\n ");
    
    if (contentInfo && contentInfo.contentType == nil) {
        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
        
        // MIMEType: audio/mpeg = contentType: public.mp3
        NSString *mime_type = httpResponse.MIMEType;
        if ([mime_type isEqualToString:@"text/plain"]) {
            mime_type = @"audio/mpeg";
        }
        
        //mime:video/mp4 = public.mpeg-4
        NSString *contentType = CFBridgingRelease(UTTypeCreatePreferredIdentifierForTag(kUTTagClassMIMEType, (__bridge CFTypeRef)mime_type, NULL));
        
        //Accept-Ranges:bytes: 0-1/112233
        long long contentLength = [[[httpResponse.allHeaderFields[@"Content-Range"] componentsSeparatedByString:@"/"] lastObject] longLongValue];
        if (contentLength == 0) {
            contentLength = [httpResponse.allHeaderFields[@"Content-Length"] longLongValue];
        }
        
        contentInfo.contentType = contentType;
        contentInfo.contentLength = contentLength;
        contentInfo.byteRangeAccessSupported = YES;

        [self.videoCache addAttributes:@{
                                        @"Content-Type":contentType,
                                        @"Content-Length":@(contentLength)
                                        }];
    }
    completionHandler(NSURLSessionResponseAllow);
}

-(void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)dataTask didReceiveData:(NSData *)data{

    [self.bufferData appendData:data];
    
    if (_bufferData.length > 1024 * 150) { //150k respondWithData
        NSRange range = NSMakeRange(0, self.bufferData.length);
        NSData *subData = [self.bufferData subdataWithRange:range];
        [self.bufferData replaceBytesInRange:range withBytes:NULL length:0];
        [self.videoCache addData:subData location:self.location];
        self.location += subData.length;
        [self.loadingRequest.dataRequest respondWithData:subData]; 
    }
}

-(void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error{
    
    NSLog(@"----didComplete : %@ ---- : \n",error);
    
    if (self.isCancelled || self.loadingRequest.isCancelled) {
        return;
    }
    else if (self.bufferData.length) {
        NSRange range = NSMakeRange(0, self.bufferData.length);
        NSData *subData = [self.bufferData subdataWithRange:range];
        [self.bufferData replaceBytesInRange:range withBytes:NULL length:0];
        [self.videoCache addData:subData location:self.location];
        self.location += subData.length;
        [self.loadingRequest.dataRequest respondWithData:subData]; 
    }
    [self serialDownload];
}

-(void)cancel{
    self.isCancelled = YES;
    [self.session invalidateAndCancel];
    
    if (self.bufferData.length > 0) {
        NSRange range = NSMakeRange(0, self.bufferData.length);
        NSData *subData = [self.bufferData subdataWithRange:range];
        [self.bufferData replaceBytesInRange:range withBytes:NULL length:0];
        [self.videoCache addData:subData location:self.location];
        self.location += subData.length;
        [self.loadingRequest.dataRequest respondWithData:subData];
    }
}

-(NSURLSession *)session{
    if (_session == nil) {
        _session = [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration] delegate:self delegateQueue:[NSOperationQueue mainQueue]];
    }
    return _session;
}

@end

 

