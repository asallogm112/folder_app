//
//  MeChatCell_Image.h
//  Nearby
//
//  Created by chen on 2020/3/14.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AbstractPacket.h"

NS_ASSUME_NONNULL_BEGIN

@interface MeChatCell_Image : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *image_view;
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *indicator;
@property (weak, nonatomic) IBOutlet UIButton *failedBtn;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;


-(void)fill_view:(ChatMsgPacket *)msg;

+(CGFloat)calculate_height:(ChatMsgPacket *)msg;

@end

NS_ASSUME_NONNULL_END
