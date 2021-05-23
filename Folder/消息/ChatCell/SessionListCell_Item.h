//
//  SessionListCell_Item.h
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AbstractPacket.h"
#import <UIImageView+WebCache.h>
#import "ChatSession.h"
#import <SWTableViewCell.h>


NS_ASSUME_NONNULL_BEGIN

@interface SessionListCell_Item : SWTableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *nameLabel;
@property (weak, nonatomic) IBOutlet UILabel *lastMsgLabel;
@property (weak, nonatomic) IBOutlet UILabel *timeLabel;
@property (weak, nonatomic) IBOutlet UILabel *badge_label;

-(void)fill_view:(ChatSession *)msg;

@end

NS_ASSUME_NONNULL_END
