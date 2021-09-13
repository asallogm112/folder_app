//
//  VideoResourceLoader.m
//  Folder
//
//  Created by chen on 2020/7/11.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "VideoResourceLoader.h"
#import "Utils.h"
#import "VideoCache.h"
#import "VideoDownloader.h"
  
#define NSLog(FORMAT, ...) printf("%s\n", [[NSString stringWithFormat:FORMAT, ##__VA_ARGS__] UTF8String]);

@interface VideoResourceLoader ()<AVAssetResourceLoaderDelegate,NSURLSessionDataDelegate>
   
@property (nonatomic, strong) VideoCache *videoCache;
 
@property (nonatomic, strong) NSMutableArray *downloaders;
@end

@implementation VideoResourceLoader

-(AVPlayerItem *)playerItemWithURL:(NSURL *)URL{
    
    AVURLAsset *asset = NULL;
    
    if (URL.isFileURL) {
        asset = [AVURLAsset assetWithURL:URL];
    }else{
        NSString *URLString = URL.absoluteString;
        NSURL *custom_url = [NSURL URLWithString:[@"VideoCache:" stringByAppendingString:URLString]];
        asset = [AVURLAsset assetWithURL:custom_url];
        [asset.resourceLoader setDelegate:self queue:dispatch_get_main_queue()];
        self.videoCache = [[VideoCache alloc]initWithURL:URLString];
        self.downloaders = [NSMutableArray new];
    }
     
    AVPlayerItem *playerItem = [AVPlayerItem playerItemWithAsset:asset];
       
    return playerItem;
}

-(BOOL)resourceLoader:(AVAssetResourceLoader *)resourceLoader shouldWaitForLoadingOfRequestedResource:(AVAssetResourceLoadingRequest *)loadingRequest{
    
    VideoDownloader *downloader = [VideoDownloader new];
    downloader.loadingRequest = loadingRequest;
    downloader.videoCache = self.videoCache;
    [downloader download];
    [self.downloaders addObject:downloader];
    
    return YES;
}

-(void)resourceLoader:(AVAssetResourceLoader *)resourceLoader didCancelLoadingRequest:(AVAssetResourceLoadingRequest *)loadingRequest{
       
    for (VideoDownloader *downloader in self.downloaders) {
        if (downloader.loadingRequest == loadingRequest) {
            [downloader cancel];
            [self.downloaders removeObject:downloader];
            break;
        }
    }
}
   
@end
