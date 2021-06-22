//
//  ImageColumnTableCell.h
//  Folder
//
//  Created by chen on 2021/6/22.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ImageColumnTableCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *image_view;

@property (weak, nonatomic) IBOutlet UIImageView *play_icon;

@end

NS_ASSUME_NONNULL_END
