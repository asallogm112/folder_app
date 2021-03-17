//
//  YouChatCell_Image.h
//  Folder
//
//  Created by chen on 2020/5/29.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AbstractPacket.h"

NS_ASSUME_NONNULL_BEGIN

@interface YouChatCell_Image : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;

@property (weak, nonatomic) IBOutlet UIImageView *image_view;

-(void)fill_view:(ChatMsgPacket *)msg;

@end

NS_ASSUME_NONNULL_END
