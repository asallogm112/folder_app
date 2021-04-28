//
//  MeImageTextCell.h
//  Folder
//
//  Created by chen on 2021/4/15.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MeImageTextCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *icon_1;
@property (weak, nonatomic) IBOutlet UIImageView *icon_2;
@property (weak, nonatomic) IBOutlet UIImageView *icon_3;
@property (weak, nonatomic) IBOutlet UIImageView *icon_4;

@property (weak, nonatomic) IBOutlet UILabel *label_1;
@property (weak, nonatomic) IBOutlet UILabel *label_2;
@property (weak, nonatomic) IBOutlet UILabel *label_3;
@property (weak, nonatomic) IBOutlet UILabel *label_4;

@property (weak, nonatomic) IBOutlet UIButton *btn_1;
@property (weak, nonatomic) IBOutlet UIButton *btn_2;
@property (weak, nonatomic) IBOutlet UIButton *btn_3;
@property (weak, nonatomic) IBOutlet UIButton *btn_4;


@end

NS_ASSUME_NONNULL_END
