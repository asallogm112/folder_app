//
//  FloatView.h
//  Folder
//
//  Created by chen on 2022/6/13.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <libksygpulive.h>

NS_ASSUME_NONNULL_BEGIN

@interface FloatView : UIView

@property (nonatomic, assign) CGRect originFrame;
@property (nonatomic, strong) KSYMoviePlayerController *player;

@property (nonatomic, strong) void (^completion)(void);

-(void)showAnimated;
@end

NS_ASSUME_NONNULL_END
