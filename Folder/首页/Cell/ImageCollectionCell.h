//
//  ImageCollectionCell.h
//  Nearby
//
//  Created by chen on 2020/3/20.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <SDWebImage.h>

NS_ASSUME_NONNULL_BEGIN

@interface ImageCollectionCell : UICollectionViewCell

@property (weak, nonatomic) IBOutlet UIImageView *image_view;
@property (weak, nonatomic) IBOutlet UIButton *delete_btn;
@property (weak, nonatomic) IBOutlet UIImageView *play_btn;

@end

NS_ASSUME_NONNULL_END
