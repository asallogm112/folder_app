//
//  MeChatCell_Audio.h
//  NettyTest
//
//  Created by chen on 2020/1/6.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AbstractPacket.h"
#import <UIImageView+WebCache.h>

NS_ASSUME_NONNULL_BEGIN

@interface MeChatCell_Audio : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UIButton *failedBtn;
@property (nonatomic, strong) NSURL *absolute_url;
 
-(void)fill_view:(ChatMsgPacket *)msg;

@end

NS_ASSUME_NONNULL_END
