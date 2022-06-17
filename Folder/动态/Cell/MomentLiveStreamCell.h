//
//  MomentLiveStreamCell.h
//  Folder
//
//  Created by chen on 2022/6/7.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MomentLiveStreamCell : UITableViewCell

-(void)fill_view:(NSDictionary *)dic;

-(void)startPlaying;
-(void)stopPlaying;
@end

NS_ASSUME_NONNULL_END
