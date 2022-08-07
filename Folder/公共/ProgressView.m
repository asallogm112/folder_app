//
//  ProgressView.m
//  Folder
//
//  Created by chen on 2020/5/10.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ProgressView.h"

@interface ProgressView ()
@end

@implementation ProgressView
  

-(instancetype)init{
    self = [super initWithFrame:CGRectMake(0, 0, 32, 32)];
    if (self) {
        [self initialize];
    }
    return self;
}

-(void)initialize{
    self.userInteractionEnabled = NO;
    
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:self.bounds.size.width/2];
    
    CAShapeLayer *black_layer = [CAShapeLayer layer];
    CGFloat rgb = 77/255.0;
    black_layer.strokeColor = [UIColor colorWithRed:rgb green:rgb blue:rgb alpha:1].CGColor;
    black_layer.fillColor = [UIColor clearColor].CGColor;
    black_layer.lineWidth = 4;
    black_layer.path = path.CGPath;
    black_layer.frame = self.bounds;
    [self.layer addSublayer:black_layer];
    
    CAShapeLayer *white_layer = [CAShapeLayer layer];
    white_layer.strokeColor = [UIColor whiteColor].CGColor;
    white_layer.fillColor = [UIColor clearColor].CGColor;
    white_layer.strokeStart = 0;
    white_layer.strokeEnd = 0.4;
    white_layer.lineWidth = 4;
    white_layer.path = path.CGPath;
    white_layer.frame = self.bounds;
    [self.layer addSublayer:white_layer];
    
    [white_layer addAnimation:[self rotationAnimation] forKey:nil];
}

+(ProgressView *)showInView:(UIView *)super_view{
    ProgressView *circular_view = [[ProgressView alloc]init];
    CGSize size = super_view.frame.size; 
    circular_view.center = CGPointMake(size.width/2, size.height/2);
    [super_view addSubview:circular_view];
    return circular_view;
}

-(CABasicAnimation *)rotationAnimation{
    CABasicAnimation *rotation = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
    rotation.removedOnCompletion = NO;
    rotation.fromValue = [NSNumber numberWithFloat:0];
    rotation.toValue = [NSNumber numberWithFloat:M_PI * 2];
    rotation.duration = 1;
    rotation.repeatCount = MAXFLOAT;
    return rotation;
}

@end
