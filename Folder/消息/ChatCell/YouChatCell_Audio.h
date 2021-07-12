//
//  YouChatCell_Audio.h
//  NettyTest
//
//  Created by chen on 2020/1/6.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AbstractPacket.h"

NS_ASSUME_NONNULL_BEGIN

@interface YouChatCell_Audio : UITableViewCell

-(void)fill_view:(ChatMsgPacket *)msg;

@end

NS_ASSUME_NONNULL_END
