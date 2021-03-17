//
//  MeChatCell_Text.h
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AbstractPacket.h"
#import <UIImageView+WebCache.h>


NS_ASSUME_NONNULL_BEGIN

@interface MeChatCell_Text : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *msgLabel;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *indicator;
@property (weak, nonatomic) IBOutlet UIButton *failedBtn;

-(void)fill_view:(ChatMsgPacket *)msg;

+(CGFloat)calculateHeight:(ChatMsgPacket *)msg;

@end

NS_ASSUME_NONNULL_END
