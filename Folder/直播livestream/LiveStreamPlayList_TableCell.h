//
//  LiveStreamPlayList_TableCell.h
//  Folder
//
//  Created by chen on 2022/6/14.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <libksygpulive.h>

NS_ASSUME_NONNULL_BEGIN

@interface LiveStreamPlayList_TableCell : UITableViewCell

@property (nonatomic, strong) KSYMoviePlayerController *player;

@property (nonatomic, strong) NSMutableDictionary *dic;

-(void)mutePlaying;
-(void)soundPlaying;
-(void)stopPlaying;

@end

NS_ASSUME_NONNULL_END
