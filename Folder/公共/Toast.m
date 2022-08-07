//
//  Toast.m
//  Nearby
//
//  Created by chen on 2020/3/18.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "Toast.h"

@interface Toast()
@property (nonatomic, strong) UILabel *toast_label;
@property (nonatomic, strong) UIView *black_view;
@end

@implementation Toast
  
-(instancetype)init{
    self = [super init];
    if (self) {
        [self setup];
    }
    return self;
}

-(void)setup{
    [self addSubview:self.black_view];
    [self addSubview:self.toast_label];
}

-(void)layoutSubviews{
    [super layoutSubviews];
    
    CGSize screen_size = UIScreen.mainScreen.bounds.size;
    
    CGSize size = [self.toast_label sizeThatFits:CGSizeMake(screen_size.width - 80 - 30, 150)];//margin 30
    
    self.toast_label.frame = CGRectMake(0, 0, size.width, size.height);
    self.black_view.frame = CGRectMake(0, 0, size.width + 15 * 2, size.height + 12 * 2); //margin 4
    
    CGPoint center = CGPointMake(screen_size.width / 2, screen_size.height / 2);
    self.black_view.center = center;
    self.toast_label.center = center;
}

+(instancetype)showInView:(UIView *)superView{
    return [self showWithText:@"请稍等..." inView:superView];
}

+(instancetype)showWithText:(NSString *)text inView:(UIView *)superView{
    if (text == nil || [text isKindOfClass:[NSNull class]] || text.length == 0) {
        return nil;
    }else if (superView == nil) {
        superView = UIApplication.sharedApplication.keyWindow; 
    }
    Toast *toast_view = [[self alloc] init];
    toast_view.toast_label.text = text;
    [superView addSubview:toast_view];
    [toast_view performSelector:@selector(removeFromSuperview) withObject:nil afterDelay:[self duration:text]];
    return toast_view;
}
  
+(NSTimeInterval)duration:(NSString *)text{
    NSUInteger length = text.length;
    if (length <= 10) {
        return 1.75;
    } else if (length <= 20) {
        return 2.3;
    } else if (length <= 30) {
        return 2.9;
    } else {
        return 3.20;
    }
}

-(UIView *)black_view{
    if (_black_view == nil) {
        _black_view = [[UIView alloc]init];
        _black_view.layer.cornerRadius = 6;
        UIColor *bg_color = [UIColor colorWithRed:56/255.0 green:59/255.0 blue:76/255.0 alpha:0.98];
        _black_view.backgroundColor = bg_color;
    }
    return _black_view;
}

-(UILabel *)toast_label{
    if (_toast_label == nil) {
        _toast_label = [[UILabel alloc]init];
        _toast_label.textColor = [UIColor whiteColor];
        _toast_label.font = [UIFont systemFontOfSize:15.5];
        _toast_label.textAlignment = NSTextAlignmentCenter;
        _toast_label.numberOfLines = 4;
    }
    return _toast_label;
}
@end
