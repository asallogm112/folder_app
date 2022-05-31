//
//  ImageCropController.h
//  Folder
//
//  Created by chen on 2021/6/15.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AssetAlbumModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface ImageCropController : UIViewController

@property(nonatomic, assign) CGSize crop_size;
@property(nonatomic, strong) AssetPhotoModel *selectedAsset;
@property (nonatomic, copy) void(^pickCompletion)(NSArray<AssetPhotoModel *> *photoArray);

@end

NS_ASSUME_NONNULL_END
