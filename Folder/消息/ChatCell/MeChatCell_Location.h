//
//  MeChatCell_Location.h
//  Folder
//
//  Created by chen on 2020/6/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AbstractPacket.h"

NS_ASSUME_NONNULL_BEGIN

@interface MeChatCell_Location : UITableViewCell

@property (weak, nonatomic) IBOutlet UIButton *failedBtn;
@property (weak, nonatomic) IBOutlet UIButton *map_btn;

-(void)fill_view:(ChatMsgPacket *)msg;

@end

NS_ASSUME_NONNULL_END
