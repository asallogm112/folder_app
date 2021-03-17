//
//  Photos.m
//  Folder
//
//  Created by chen on 2020/6/13.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "PHAssetUtils.h"
#import <UIKit/UIKit.h> 
#import <SDWebImage.h>

@implementation PHAssetUtils

+(PHImageRequestID)requestThumbForAsset:(PHAsset *)asset completion:(void(^)(UIImage *image,NSDictionary *info))completion{
    PHImageRequestOptions *options = [[PHImageRequestOptions alloc]init];
    options.resizeMode = PHImageRequestOptionsResizeModeFast;
    
    CGFloat aspect_ratio = asset.pixelWidth / (CGFloat)asset.pixelHeight;
    CGFloat width = UIScreen.mainScreen.bounds.size.width * 0.5;
    CGFloat height = width / aspect_ratio;
    
    PHImageRequestID request_id = [[PHImageManager defaultManager] requestImageForAsset:asset targetSize:CGSizeMake(width, height) contentMode:(PHImageContentModeAspectFit) options:options resultHandler:^(UIImage * _Nullable image, NSDictionary * _Nullable info) {
        completion(image,info);
    }];
    return request_id;
}

+(PHImageRequestID)requestImageForAsset:(PHAsset *)asset completion:(void(^)(UIImage *image,NSDictionary *info))completion{
    
    PHImageRequestOptions *options = [[PHImageRequestOptions alloc]init];
    options.resizeMode = PHImageRequestOptionsResizeModeFast;
    options.deliveryMode = PHImageRequestOptionsDeliveryModeHighQualityFormat;
    options.networkAccessAllowed = YES;
    
    CGFloat aspect_ratio = asset.pixelWidth / (CGFloat)asset.pixelHeight;
    CGFloat width = UIScreen.mainScreen.bounds.size.width * 2;
    CGFloat height = width / aspect_ratio;

    PHImageRequestID request_id = [[PHImageManager defaultManager] requestImageForAsset:asset targetSize:CGSizeMake(width, height) contentMode:(PHImageContentModeAspectFit) options:options resultHandler:^(UIImage * _Nullable image, NSDictionary * _Nullable info) {
        
        if (image) {
            completion(image,info);
        }else{
            [self requestImageDataForAsset:asset completion:completion];
        }
    }];
    
    return request_id;
}

+(PHImageRequestID)requestImageDataForAsset:(PHAsset *)asset completion:(void(^)(UIImage *image,NSDictionary *info))completion{
    PHImageRequestOptions *options = [[PHImageRequestOptions alloc]init];
    options.resizeMode = PHImageRequestOptionsResizeModeFast;
    options.networkAccessAllowed = YES;
    
    PHImageRequestID request_id = [[PHImageManager defaultManager]requestImageDataForAsset:asset options:options resultHandler:^(NSData * _Nullable imageData, NSString * _Nullable dataUTI, UIImageOrientation orientation, NSDictionary * _Nullable info) {
        if (completion) {
            UIImage *image = [UIImage sd_imageWithData:imageData];
            completion(image,info);
        } 
    }];
    return request_id;
}

+(NSArray *)getAllAlbums:(PHAssetMediaType)media_type{
     
    PHFetchOptions *options = [[PHFetchOptions alloc] init];
    options.predicate = [NSPredicate predicateWithFormat:@"mediaType == %d", media_type];
    options.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES]];
     
    PHFetchResult *myPhotoStreamAlbum = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum subtype:PHAssetCollectionSubtypeAlbumMyPhotoStream options:nil];//my photo stream
    PHFetchResult *syncedAlbums = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum subtype:PHAssetCollectionSubtypeAlbumSyncedAlbum options:nil];//aynced album
    PHFetchResult *sharedAlbums = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum subtype:PHAssetCollectionSubtypeAlbumCloudShared options:nil];//cloud shared
    
    PHFetchResult *topLevelUserCollections = [PHCollectionList fetchTopLevelUserCollectionsWithOptions:nil];//user level
    
    PHFetchResult *smartAlbums = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeSmartAlbum subtype:PHAssetCollectionSubtypeAlbumRegular options:nil];
     
    //------2020/03/11
    PHFetchResult *generic = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeSmartAlbum subtype:PHAssetCollectionSubtypeSmartAlbumGeneric options:nil];
    PHFetchResult *favourites = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeSmartAlbum subtype:PHAssetCollectionSubtypeSmartAlbumFavorites options:nil];
    
    NSArray *all_albums = @[myPhotoStreamAlbum,smartAlbums,topLevelUserCollections,syncedAlbums,sharedAlbums,generic,favourites];
    
    NSMutableArray *album_array = [NSMutableArray array];
    
    for (PHFetchResult *fetchResult in all_albums) {
        for (PHAssetCollection *collection in fetchResult) {
            // 有可能是PHCollectionList类的的对象，过滤掉
            if (![collection isKindOfClass:[PHCollection class]]) continue;
            // 过滤空相册
            if (collection.estimatedAssetCount <= 0) continue;
            PHFetchResult *fetchResult = [PHAsset fetchAssetsInAssetCollection:collection options:options];
            if (fetchResult.count <= 0 && ![self isCameraRollAlbum:collection]) continue;
              
            if (collection.assetCollectionSubtype == PHAssetCollectionSubtypeSmartAlbumAllHidden) continue;
            if (collection.assetCollectionSubtype == 1000000201) continue; //『最近删除』相册
            if ([self isCameraRollAlbum:collection]) {
                [album_array insertObject:[self albumWithResult:fetchResult name:collection.localizedTitle isCameraRoll:YES] atIndex:0];
            } else {
                [album_array addObject:[self albumWithResult:fetchResult name:collection.localizedTitle isCameraRoll:NO]];
            }
        }
    }
    return album_array;
}

+(PHImageRequestID)requestVideoURL:(PHAsset *)asset completion:(void(^)(AVURLAsset *asset,NSDictionary *info))completion{
    PHVideoRequestOptions *options = [[PHVideoRequestOptions alloc]init];
    options.deliveryMode = PHVideoRequestOptionsDeliveryModeAutomatic;
    options.networkAccessAllowed = YES;
    
    PHImageRequestID request_id = [[PHImageManager defaultManager] requestAVAssetForVideo:asset options:options resultHandler:^(AVAsset * _Nullable asset, AVAudioMix * _Nullable audioMix, NSDictionary * _Nullable info) {
        dispatch_async(dispatch_get_main_queue(), ^{//dispatch_async
            completion((AVURLAsset *)asset,info);
        });
    }];
    return request_id;
}

+(BOOL)isCameraRollAlbum:(PHAssetCollection *)metadata {
    NSString *versionStr = [[UIDevice currentDevice].systemVersion stringByReplacingOccurrencesOfString:@"." withString:@""];
    if (versionStr.length <= 1) {
        versionStr = [versionStr stringByAppendingString:@"00"];
    } else if (versionStr.length <= 2) {
        versionStr = [versionStr stringByAppendingString:@"0"];
    }
    CGFloat version = versionStr.floatValue;
    // 目前已知8.0.0 ~ 8.0.2系统，拍照后的图片会保存在最近添加中
    if (version >= 800 && version <= 802) {
        return ((PHAssetCollection *)metadata).assetCollectionSubtype == PHAssetCollectionSubtypeSmartAlbumRecentlyAdded;
    } else {
        return ((PHAssetCollection *)metadata).assetCollectionSubtype == PHAssetCollectionSubtypeSmartAlbumUserLibrary;
    }
}

+(void)exportVideo:(AVAsset *)asset completion:(void(^)(NSString *outputURL))completion{
    AVAssetExportSession *export = [AVAssetExportSession exportSessionWithAsset:asset presetName:AVAssetExportPresetHighestQuality];
    export.outputURL = [NSURL fileURLWithPath:@""];
    export.shouldOptimizeForNetworkUse = YES;
    export.outputFileType = AVFileTypeMPEG4;
    
    [export exportAsynchronouslyWithCompletionHandler:^{
        
        if (export.status == AVAssetReaderStatusCompleted) {
             
        }else{
            
        }
    }];
}

+(AssetAlbumModel *)albumWithResult:(PHFetchResult *)result name:(NSString *)name isCameraRoll:(BOOL)isCameraRoll{
    AssetAlbumModel *model = [[AssetAlbumModel alloc] init];
    [model setResult:result];
    model.name = name;
    model.isCameraRoll = isCameraRoll;
    return model;
}

@end
