//
//  ImagePreviewCell.h
//  Nearby
//
//  Created by chen on 2020/3/12.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PHAssetUtils.h"

NS_ASSUME_NONNULL_BEGIN

@interface ImagePreviewCell : UICollectionViewCell
 
@property (weak, nonatomic) IBOutlet UIScrollView *scrollview; //用于双击放大
@property (weak, nonatomic) IBOutlet UIImageView *image_view; //父视图 缩放动画用到
@property (nonatomic, assign) CGRect animateFrame; //手势下拉退出时, 放大缩小动画用到
@property (nonatomic, assign) BOOL animated;
@property (nonatomic, weak) UITapGestureRecognizer *single_tap_gesture;

-(void)resetZoomScale;
-(void)assetModel:(AssetPhotoModel *)photoModel; //本地图片
-(void)webImage:(NSDictionary *)image_dic; //网络图片

@end

NS_ASSUME_NONNULL_END
