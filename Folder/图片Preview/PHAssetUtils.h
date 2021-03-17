//
//  Photos.h
//  Folder
//
//  Created by chen on 2020/6/13.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "AssetAlbumModel.h" 

NS_ASSUME_NONNULL_BEGIN

NS_ASSUME_NONNULL_END

@interface PHAssetUtils : NSObject

+(NSArray *)getAllAlbums:(PHAssetMediaType)media_type;

+(PHImageRequestID)requestThumbForAsset:(PHAsset *)asset completion:(void(^)(UIImage *image,NSDictionary *info))completion;

+(PHImageRequestID)requestImageForAsset:(PHAsset *)asset completion:(void(^)(UIImage *image,NSDictionary *info))completion;

+(PHImageRequestID)requestImageDataForAsset:(PHAsset *)asset completion:(void(^)(UIImage *image,NSDictionary *info))completion;

+(PHImageRequestID)requestVideoURL:(PHAsset *)asset completion:(void(^)(AVURLAsset *asset,NSDictionary *info))completion;
 
+(void)exportVideo:(AVAsset *)asset completion:(void(^)(NSString *outputURL))completion;
@end

