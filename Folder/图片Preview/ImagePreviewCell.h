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

@property (nonatomic, assign) CGRect originalAnimationFrame; //used in parent, 手势下拉退出时, 放大缩小动画用到
@property (nonatomic, assign) BOOL showAnimated; //used in parent cell for item, 是否动画展示
@property (weak, nonatomic) IBOutlet UIImageView *image_view; //used in parent handle pan:, 父视图 缩放动画用到
@property (weak, nonatomic) IBOutlet UIScrollView *scrollview; //used in parent, 用于双击 image 放大,
@property (nonatomic, weak) UITapGestureRecognizer *single_tap_gesture; //used in parent, single, double 手势冲突

-(void)assetImage:(AssetPhotoModel *)photoModel; //本地图片
-(void)webImage:(NSDictionary *)image_dic; //网络图片

@end

NS_ASSUME_NONNULL_END
