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
@property (nonatomic, strong) UICollectionView *superCollectionview; //父 UICollectionView, 用于当前view滑动, 改变originalAnimationFrame
 
+(instancetype)showImageDicArray:(NSArray *)imageDicArray originalAnimationFrame:(CGRect)originalAnimationFrame index:(NSInteger)index;

+ (instancetype)new NS_UNAVAILABLE;

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
