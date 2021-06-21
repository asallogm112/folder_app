//
//  LedBoardCell.h
//  Folder
//
//  Created by chen on 2021/6/11.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <MarqueeLabel/MarqueeLabel-Swift.h>

NS_ASSUME_NONNULL_BEGIN

@interface LedBoardCell : UITableViewCell

@property (weak, nonatomic) IBOutlet MarqueeLabel *marquee_label;
@end

NS_ASSUME_NONNULL_END
