//
//  MeImageTextCell.h
//  Folder
//
//  Created by chen on 2021/4/7.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MeImageTextCell : UICollectionViewCell

@property (weak, nonatomic) IBOutlet UIImageView *image_icon;

@property (weak, nonatomic) IBOutlet UILabel *label_text;

@end

NS_ASSUME_NONNULL_END
