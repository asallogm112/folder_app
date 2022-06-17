//
//  LiveStreamPlayListView.h
//  Folder
//
//  Created by chen on 2022/6/14.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <libksygpulive.h>

NS_ASSUME_NONNULL_BEGIN

@interface LiveStreamPlayListView : UIView

@property (nonatomic, assign) CGRect originFrame;

@property (nonatomic, strong) KSYMoviePlayerController *player;

@property (nonatomic, strong) void (^completion)(void);

@property (nonatomic, strong) NSArray *stream_list;

-(void)showAnimated;
@end

NS_ASSUME_NONNULL_END
