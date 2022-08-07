//
//  LiveStreamChatPanelCell.h
//  Folder
//
//  Created by chen on 2022/6/14.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface LiveStreamChatPanelCell : UICollectionViewCell

@property (nonatomic, strong) NSMutableDictionary *info_dic;

-(void)startPlaying;
-(void)stopPlaying;

@end

NS_ASSUME_NONNULL_END
