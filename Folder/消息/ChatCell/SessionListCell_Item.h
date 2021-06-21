//
//  SessionListCell_Item.h
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "ChatSession.h"

NS_ASSUME_NONNULL_BEGIN

@interface SessionListCell_Item : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *nameLabel;
@property (weak, nonatomic) IBOutlet UILabel *lastMsgLabel;
@property (weak, nonatomic) IBOutlet UILabel *timeLabel;
@property (weak, nonatomic) IBOutlet UILabel *badge_label;

@property(nonatomic, strong) UIButton *leftBtn;
@property(nonatomic, strong) UIButton *rightBtn;


-(void)fill_view:(ChatSession *)msg;

-(void)hideAnimted:(BOOL)animated;

@end

NS_ASSUME_NONNULL_END
