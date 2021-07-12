//
//  MeChatCell_Video.h
//  Folder
//
//  Created by chen on 2021/7/12.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AbstractPacket.h"

NS_ASSUME_NONNULL_BEGIN

@interface MeChatCell_Video : UITableViewCell

@property (weak, nonatomic) IBOutlet UIButton *failedBtn;

-(void)fill_view:(ChatMsgPacket *)msg;

+(CGFloat)calculate_height:(ChatMsgPacket *)msg;

@end

NS_ASSUME_NONNULL_END
