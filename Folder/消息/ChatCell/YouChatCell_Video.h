//
//  YouChatCell_Video.h
//  Folder
//
//  Created by chen on 2021/7/12.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AbstractPacket.h"

NS_ASSUME_NONNULL_BEGIN

@interface YouChatCell_Video : UITableViewCell

-(void)fill_view:(ChatMsgPacket *)msg;

@end

NS_ASSUME_NONNULL_END
