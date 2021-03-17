//
//  AudioRecorderView.h
//  NettyTest
//
//  Created by chen on 2020/1/6.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
  
NS_ASSUME_NONNULL_BEGIN

@interface AudioRecorderView : UIView

@property (weak, nonatomic) IBOutlet UIImageView *voiceImage;
@property (weak, nonatomic) IBOutlet UIImageView *decibelImage;
@property (weak, nonatomic) IBOutlet UILabel *tipLabel;

@end

NS_ASSUME_NONNULL_END
