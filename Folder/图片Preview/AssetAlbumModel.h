//
//  AssetAlbumModel.h
//  Folder
//
//  Created by chen on 2020/6/14.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <Photos/Photos.h>

NS_ASSUME_NONNULL_BEGIN

@interface AssetAlbumModel : NSObject

@property (nonatomic, strong) NSString *name;
@property (nonatomic, strong) UIImage *thumbImage;
@property (nonatomic, strong) PHFetchResult *result;
@property (nonatomic, strong) NSArray *assetArray;
@property (nonatomic, strong) NSArray *selectedAssetsInAlbum;
@property (nonatomic, assign) BOOL isCameraRoll;

- (void)setResult:(PHFetchResult *)result;

@end

@interface AssetPhotoModel : NSObject

@property (nonatomic, strong) PHAsset *asset;
@property (nonatomic, strong) UIImage *thumbImage;
@property (nonatomic, strong) UIImage *bigImage;
@property (nonatomic, assign) BOOL isSelected;
@property (nonatomic, assign) BOOL showAnimation; //check选中动画 , 只有切换为选择时,显示动画,刷新时,不显示动画
@property (nonatomic, strong) NSURL *videoURL;
@property (nonatomic, assign) NSInteger index;
@property (nonatomic, assign) PHImageRequestID request_id;

@end

NS_ASSUME_NONNULL_END
