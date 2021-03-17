//
//  ImagePreview.h
//  Nearby
//
//  Created by chen on 2020/3/12.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ImagePreview : UIView

//aim for super view is collection view
@property (nonatomic, strong) UICollectionView *superCollectionview; //父 UICollectionView 视图, 用于滑动, 改变animateFrame
@property (nonatomic, assign) NSInteger index; //初始 index
 
+(instancetype)show_with_array:(NSArray *)image_array animateFrame:(CGRect)animateFrame;

@end

NS_ASSUME_NONNULL_END
