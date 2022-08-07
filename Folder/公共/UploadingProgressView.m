//
//  UploadingProgressView.m
//  Folder
//
//  Created by chen on 2022/7/2.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "UploadingProgressView.h"
#import "Toast.h"

@interface UploadingProgressView ()

@property (weak, nonatomic) IBOutlet UIView *progressView;

@property (weak, nonatomic) IBOutlet UIView *container_view;

@property (weak, nonatomic) IBOutlet UIButton *close_btn;

@property (nonatomic, strong) CAShapeLayer *progressLayer;
@property (weak, nonatomic) IBOutlet UILabel *progress_label;

@property (nonatomic, assign) float progress;
@end

@implementation UploadingProgressView

-(void)awakeFromNib{
    [super awakeFromNib];
    
    self.frame = UIScreen.mainScreen.bounds;
    
    [self setup];
}

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setup];
    }
    return self;
}

-(void)setup{
    
    CGRect frame = self.progressView.bounds;
    CAShapeLayer *gray_layer = [CAShapeLayer layer];
    
    gray_layer.frame = frame;
    
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:frame cornerRadius:frame.size.width/2];
    
    CGFloat color = 170;
    gray_layer.fillColor = [UIColor clearColor].CGColor;
    gray_layer.strokeColor = [UIColor colorWithRed:color/255.0 green:color/255.0 blue:color/255.0 alpha:1].CGColor;
    gray_layer.lineWidth = 3;
    gray_layer.path = path.CGPath;
    
    CAShapeLayer *progressLayer = [CAShapeLayer layer];
    progressLayer.fillColor = [UIColor clearColor].CGColor;
    progressLayer.strokeColor = [UIColor whiteColor].CGColor;
    progressLayer.lineWidth = 3;
    progressLayer.strokeEnd = 0.1;
    progressLayer.lineCap = kCALineCapRound;
    progressLayer.path = path.CGPath;

    [gray_layer addSublayer:progressLayer];

    self.progressLayer = progressLayer;
    [self.progressView.layer addSublayer:gray_layer];
}

-(void)update_progress:(float)progress{
    dispatch_async(dispatch_get_main_queue(), ^{
        self.progress += progress;
        self.progressLayer.strokeEnd = self.progress;
        self.progress_label.text = [NSString stringWithFormat:@"%.0f%%",self.progress*100];
        if (self.progress >= 1) {
            [self removeFromSuperview];
        }
    });
}

-(void)showWithSnapView:(UIView *)snapView fromRect:(CGRect)frame{
    
    snapView.frame = frame;
    [UIApplication.sharedApplication.keyWindow addSubview:self];

    UIView *black_view = [[UIView alloc]init];
    black_view.frame = CGRectMake(0, 0, frame.size.width, frame.size.height);
    black_view.backgroundColor = [UIColor colorWithRed:55/255.0 green:55/255.0 blue:55/255.0 alpha:0.45];
    
    [snapView addSubview:black_view];
    [self addSubview:snapView];
    
    UIEdgeInsets safe = self.safeAreaInsets;
    
    CGRect container = self.container_view.frame;
    CGRect dst = CGRectMake(container.origin.x, safe.top + 60, container.size.width, container.size.height);
    
    self.container_view.hidden = YES;
    [UIView animateWithDuration:0.25 animations:^{
        snapView.frame = dst;
        black_view.frame = self.container_view.bounds;
        
    } completion:^(BOOL finished) {
        [black_view removeFromSuperview];
        [snapView removeFromSuperview];
        
        snapView.frame = self.container_view.bounds;
        [self.container_view insertSubview:snapView atIndex:0];
        self.container_view.hidden = NO;
    }];
}

-(UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event{
    
    CGRect close = [self convertRect:self.close_btn.frame fromView:self.container_view];
    
    CGRect container = [self convertRect:self.container_view.frame fromView:self];
    
    if(CGRectContainsPoint(close, point)){
        return self.close_btn;
    }else if(CGRectContainsPoint(container, point)){
        return self.container_view;
    }else{
        return nil;
    }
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
    
    x = self.container_view.frame.origin.x + x;
    y = self.container_view.frame.origin.y + y;
    
    self.container_view.frame = CGRectMake(x, y, self.container_view.frame.size.width, self.container_view.frame.size.height);
}

-(void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    CGRect frame = self.container_view.frame;
    
    if((frame.origin.x + frame.size.width / 2) > width/2){ //right
        
        [UIView animateWithDuration:0.25 animations:^{
            self.container_view.frame = CGRectMake(width - frame.size.width - 8, frame.origin.y, frame.size.width, frame.size.height);
        }];
    }else{
        [UIView animateWithDuration:0.25 animations:^{
            self.container_view.frame = CGRectMake(8, frame.origin.y, frame.size.width, frame.size.height);
        }];
    }
}

-(IBAction)close:(id)sender{
    [self removeFromSuperview];
}
@end
