//
//  PlayerLayerView.m
//  Folder
//
//  Created by chen on 2020/6/29.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "PlayerLayerView.h"
#import <AVKit/AVKit.h>

@implementation PlayerLayerView
 
+(Class)layerClass{ //为了给 AVPlayerLayer 做动画 , important , aim to video layer animation
    return [AVPlayerLayer class];
}

@end
