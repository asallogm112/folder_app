//
//  FloatingFuncView.m
//  Folder
//
//  Created by chen on 2022/7/2.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "FloatingFuncView.h"
#import "EventForwardBtn.h"

@interface FloatingFuncView ()<EventDeliverDelegate>

@property (nonatomic, strong) id vc;

@end

@implementation FloatingFuncView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setup];
    }
    return self;
}

-(void)setup{
    
    CGFloat radius = 8;
    CGFloat margin = 6;
    CGSize size = self.bounds.size;

    self.layer.borderColor = [UIColor colorWithRed:237/255.0 green:237/255.0 blue:237/255.0 alpha:1].CGColor;
    self.layer.borderWidth = 1;
    self.layer.cornerRadius = radius;
    self.layer.masksToBounds = YES;
    
    //visual
    UIVisualEffectView *visual = [[UIVisualEffectView alloc]initWithFrame:self.bounds];
    
    visual.effect = [UIBlurEffect effectWithStyle:(UIBlurEffectStyleLight)];
    [self addSubview:visual];
    
    
    //forward btn
    EventForwardBtn *btn = [[EventForwardBtn alloc]initWithFrame:CGRectMake(margin, margin, size.width - margin * 2, size.height - margin * 2)];
    
    btn.layer.cornerRadius = radius;
    btn.backgroundColor = [UIColor redColor];
    btn.delegate = self;
    [btn addTarget:self action:@selector(presentVC) forControlEvents:(UIControlEventTouchUpInside)];
    [visual.contentView addSubview:btn];
    
    CGSize close_size = CGSizeMake(35, 35);
    
    UIButton *close_btn = [[UIButton alloc]initWithFrame:CGRectMake(size.width - close_size.width, 0, close_size.width, close_size.height)];
    
    [close_btn setImage:[UIImage imageNamed:@"close_white_56"] forState:(UIControlStateNormal)];
    
    [close_btn addTarget:self action:@selector(hideAnimated) forControlEvents:(UIControlEventTouchUpInside)];
    [self addSubview:close_btn];
}

-(void)presentVC{
    
    UIViewController *vc = UIApplication.sharedApplication.keyWindow.rootViewController;
    
//    [vc presentViewController:self.vc animated:YES completion:nil];
    NSLog(@"=== ==  : %@ --- : ",@"");
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    //noop
}

-(void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    
    UITouch *touch = [touches anyObject];
        
    CGPoint pre = [touch previousLocationInView:touch.window];
    CGPoint cur = [touch locationInView:touch.window];
    
    CGFloat x = cur.x - pre.x;
    CGFloat y = cur.y - pre.y;
    
    x = self.frame.origin.x + x;
    y = self.frame.origin.y + y;
    
    self.frame = CGRectMake(x, y, self.frame.size.width, self.frame.size.height);
}

-(void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    CGRect frame = self.frame;
    
    if((frame.origin.x + frame.size.width / 2) > width/2){ //right
        
        [UIView animateWithDuration:0.25 animations:^{
            self.frame = CGRectMake(width - frame.size.width, frame.origin.y, frame.size.width, frame.size.height);
        }];
    }else{
        [UIView animateWithDuration:0.25 animations:^{
            self.frame = CGRectMake(0, frame.origin.y, frame.size.width, frame.size.height);
        }];
    }
}

+(void)showAnimated:(id)vc{
    
    CGSize bounds = UIScreen.mainScreen.bounds.size;
    
    CGSize size = CGSizeMake(64, 74);
    CGRect frame = CGRectMake(bounds.width - size.width, 100, size.width, size.height);
    
    FloatingFuncView *view = [[FloatingFuncView alloc]initWithFrame:frame];
    
    view.vc = vc;
    [UIApplication.sharedApplication.keyWindow addSubview:view];
}

-(void)hideAnimated{
    
    [UIView animateWithDuration:0.25 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}
@end

