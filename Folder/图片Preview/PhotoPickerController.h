//
//  PhotoPickerController.h
//  Nearby
//
//  Created by chen on 2020/3/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "InteractiveNavigationController.h"
#import "AssetAlbumModel.h"

@interface PhotoPickerController : UIViewController

@property(nonatomic, assign) CGSize crop_size;
@property (nonatomic, assign) NSInteger max_select_count;
@property (nonatomic, assign) PHAssetMediaType media_type;

@property (nonatomic, copy) void(^selectAssetsBlock)(NSArray<AssetPhotoModel *> *assetArray);

@end 
