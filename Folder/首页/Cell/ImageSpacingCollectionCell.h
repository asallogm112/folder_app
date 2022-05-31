//
//  ImageSpacingCollectionCell.h
//  Folder
//
//  Created by chen on 2021/1/12.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ImageSpacingCollectionCell : UICollectionViewCell

@property (weak, nonatomic) IBOutlet UIImageView *image_view;

@property (weak, nonatomic) IBOutlet UIView *indicator_view;

@end

NS_ASSUME_NONNULL_END
