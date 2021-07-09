//
//  VideoPlayerView.h
//  Folder
//
//  Created by chen on 2020/6/19.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AssetAlbumModel.h"

NS_ASSUME_NONNULL_BEGIN

NS_ASSUME_NONNULL_END

@interface VideoPlayerView : UIView

+(instancetype)showWithWeb:(NSDictionary *)dic originalAnimationFrame:(CGRect)originalAnimationFrame;
+(instancetype)showWithImage:(UIImage *)cover_image videoURL:(NSURL *)videoURL originalAnimationFrame:(CGRect)originalAnimationFrame;
+(instancetype)showWithAsset:(AssetPhotoModel *)model originalAnimationFrame:(CGRect)originalAnimationFrame;
  
@end


