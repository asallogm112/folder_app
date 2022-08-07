//
//  VrSceneController.h
//  Folder
//
//  Created by chen on 2022/7/8.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class AVPlayer;

@interface VrSceneController : UIViewController

@property (nonatomic, strong) UIImage *image;
@property (nonatomic, strong) AVPlayer *player;

@end

NS_ASSUME_NONNULL_END
