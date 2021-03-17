//
//  ChatCell_Recording.h
//  Nearby
//
//  Created by chen on 2020/2/25.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ChatCell_Recording : UITableViewCell
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UIView *recording_bg;

-(void)startAnimation;

@end

NS_ASSUME_NONNULL_END
