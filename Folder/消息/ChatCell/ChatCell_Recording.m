//
//  ChatCell_Recording.m
//  Nearby
//
//  Created by chen on 2020/2/25.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ChatCell_Recording.h"
#import <UIImageView+WebCache.h>
#import "UserEntity.h"

@interface ChatCell_Recording()

@property (nonatomic, strong) CABasicAnimation *animation;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UIView *recording_bg;
@end

@implementation ChatCell_Recording
 
-(void)startAnimation{
    
    [self.recording_bg.layer addAnimation:self.animation forKey:@"backgroundColor"];
    
    NSDictionary *avatar_dic = UserEntity.sharedUser.avatar;
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
}
 

-(CABasicAnimation *)animation{
    if (_animation == nil) {
        _animation = [CABasicAnimation animationWithKeyPath:@"backgroundColor"];
        _animation.repeatCount = MAXFLOAT;
        _animation.autoreverses = YES;
        _animation.duration = 1;
        _animation.fromValue = (__bridge id)([UIColor colorWithRed:169/255.f green:232/255.f blue:121/255.f alpha:1].CGColor);
        _animation.toValue = (__bridge id)([UIColor colorWithRed:169/255.f green:232/255.f blue:121/255.f alpha:.2].CGColor);
    }
    return _animation;
}

-(void)removeFromSuperview{
    [super removeFromSuperview];
    [self.recording_bg.layer removeAllAnimations];
}

-(void)prepareForReuse{
    [super prepareForReuse];
    [self.recording_bg.layer removeAllAnimations];
}
@end
