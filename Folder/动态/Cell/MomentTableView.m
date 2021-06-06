//
//  MomentTableView.m
//  Nearby
//
//  Created by chen on 2020/3/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MomentTableView.h"

typedef NS_ENUM(NSUInteger, RefreshState) {
    RefreshStateIdle,
    RefreshStatePulling,
    RefreshStateUpToRefresh,
    RefreshStateRefreshing,
    RefreshStateLoadMore,
    RefreshStateEmpty,
    RefreshStateNoMoreData,
};
 
@interface JumpingBall : UIView
 
@property (nonatomic, strong) CAShapeLayer *circle_left;
@property (nonatomic, strong) CAShapeLayer *circle_middle;
@property (nonatomic, strong) CAShapeLayer *circle_right;

@end


@interface WifiRefresh : UIView

@end

@interface MomentTableView ()
 
@property (nonatomic, strong) UIActivityIndicatorView *middle_indicator;
@property (nonatomic, strong) UIActivityIndicatorView *bottom_indicator;

@property (nonatomic, assign) RefreshState refreshState;
@property (nonatomic, strong) UILabel *tip_label;

@property (nonatomic, strong) CAShapeLayer *layer_left_1;
@property (nonatomic, strong) CAShapeLayer *layer_left_2;
@property (nonatomic, strong) CAShapeLayer *layer_right_1;
@property (nonatomic, strong) CAShapeLayer *layer_right_2;

@property (nonatomic, strong) UIView *refresh_view;
@property (nonatomic, assign) int refresh_height;

@end

@implementation MomentTableView

-(void)awakeFromNib{
    [super awakeFromNib];
     
    [self addSubview:self.middle_indicator];
    
    [self addObserver:self forKeyPath:@"contentSize" options:(NSKeyValueObservingOptionNew) context:nil];
    [self addObserver:self forKeyPath:@"contentOffset" options:(NSKeyValueObservingOptionNew) context:nil];
    
    self.contentInset = UIEdgeInsetsMake(0, 0, 50, 0);//bottom load more && no more data
    
    self.refresh_height = 54;
}

-(void)layoutSubviews{
    [super layoutSubviews];
    self.middle_indicator.center = CGPointMake(CGRectGetMidX(self.bounds), CGRectGetMidY(self.bounds));
     
    if (_refresh_view == nil) {
        _refresh_view = [[WifiRefresh alloc] initWithFrame:CGRectMake(0, - self.refresh_height, self.frame.size.width, self.refresh_height)];
        _refresh_view = [[UIView alloc] initWithFrame:CGRectMake(0, - self.refresh_height, self.frame.size.width, self.refresh_height)];
        
        
        
        CAGradientLayer *gradient_layer = [CAGradientLayer layer];
        
        gradient_layer.frame = CGRectMake(210, 10, 22, 22);
        
        gradient_layer.colors = @[(id)[[UIColor redColor] colorWithAlphaComponent:0.0].CGColor,
                                  (id)[[UIColor redColor] colorWithAlphaComponent:0.1].CGColor,
        ];
        gradient_layer.startPoint = CGPointMake(0.5, 0);
        gradient_layer.endPoint = CGPointMake(0.5, 1);
        
        
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(10, 2, 30, 30) cornerRadius:15];
        
        
        CAShapeLayer *shape = [CAShapeLayer layer];
        shape.path = path.CGPath;
        shape.lineWidth = 4;
        shape.strokeColor = [UIColor greenColor].CGColor;
        shape.fillColor = [UIColor clearColor].CGColor;
        
//        shape.strokeStart = 0.1;
//        shape.strokeEnd = 0.88;
        
        
        [gradient_layer setMask:shape];
        
        [_refresh_view.layer addSublayer:gradient_layer];
        
        [self addSubview:_refresh_view];
    }
}

-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context{
    if ([keyPath isEqualToString:@"contentSize"]) {
        [self contentSizeDidChange];
    }else if ([keyPath isEqualToString:@"contentOffset"]){
        [self offsetDidChange];
    }
}

-(void)contentSizeDidChange{
    CGSize size = self.contentSize;
    if (size.height > 0) {
        [self.middle_indicator removeFromSuperview];
        self.tip_label.center = CGPointMake(size.width / 2, size.height + self.contentInset.bottom/2);
    }
}

-(void)offsetDidChange{
    
    CGFloat offset_y = self.contentOffset.y;
    CGFloat content_height = self.contentSize.height;
    CGFloat height = self.frame.size.height;
    
    if (self.refreshState == RefreshStateRefreshing || self.refreshState == RefreshStateLoadMore) {
        return;
    }
    
    if (self.isDragging) {
        
        if (offset_y < -50) { //up to refresh state
            self.refreshState = RefreshStateUpToRefresh;
        }else if(offset_y < 0){ //pulling state
            self.refreshState = RefreshStatePulling;
        }else if (offset_y > content_height - height - 20) { //向上偏移 20 loading more
            self.refreshState = RefreshStateLoadMore;
        }else{ //中间位置 noop
            self.refreshState = RefreshStateIdle;
        }
    }else{ //手松开
        if (offset_y < -50 && self.refreshState == RefreshStateUpToRefresh) { //up to refresh state
            self.refreshState = RefreshStateRefreshing;
            [[[UIImpactFeedbackGenerator alloc]initWithStyle:UIImpactFeedbackStyleLight] impactOccurred];
             
            [UIView animateWithDuration:0.2 animations:^{
                
                UIEdgeInsets inset = self.contentInset;
                inset.top = self.refresh_height;
                self.contentInset = inset;
                
                CGPoint offset = self.contentOffset;
                offset.y = -self.refresh_height;
                [self setContentOffset:offset animated:NO];
            }];
            
//            [self.refresh_view performSelector:@selector(startAnimating)];
        }
    }
}
 
-(UIActivityIndicatorView *)middle_indicator{
    if (_middle_indicator == nil) {
        _middle_indicator = [[UIActivityIndicatorView alloc] init];
        if (@available(iOS 13.0, *)) {
            _middle_indicator.activityIndicatorViewStyle = UIActivityIndicatorViewStyleMedium;
        } else {
            _middle_indicator.activityIndicatorViewStyle = UIActivityIndicatorViewStyleGray;
        }
        _middle_indicator.hidesWhenStopped = YES;
        [_middle_indicator startAnimating];
    }
    return _middle_indicator;
}

-(UIActivityIndicatorView *)bottom_indicator{
    if (_bottom_indicator == nil) {
        _bottom_indicator = [[UIActivityIndicatorView alloc] init];
        if (@available(iOS 13.0, *)) {
            _bottom_indicator.activityIndicatorViewStyle = UIActivityIndicatorViewStyleMedium;
        } else {
            _bottom_indicator.activityIndicatorViewStyle = UIActivityIndicatorViewStyleGray;
        }
        _bottom_indicator.hidesWhenStopped = YES;
        [_bottom_indicator startAnimating];
        
        // 44 : width 8: padding
        _bottom_indicator.frame = CGRectMake(self.tip_label.frame.origin.x - 44 - 8, self.tip_label.frame.origin.y, 44, 44);
        [self addSubview:_bottom_indicator];
    }
    return _bottom_indicator;
}

-(UILabel *)tip_label{
    if (_tip_label == nil) {
        _tip_label = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, 100, 50)];
        _tip_label.font = [UIFont systemFontOfSize:14];
        _tip_label.textAlignment = NSTextAlignmentCenter;
        _tip_label.textColor = [UIColor lightGrayColor];
        _tip_label.text = @"没有更多了";
        [_tip_label sizeToFit];
        [self addSubview:_tip_label];
    }
    return _tip_label;
}

-(void)didMoveToWindow{
    [super didMoveToWindow];
    
    if (self.window && self.refreshState == RefreshStateRefreshing) {
//        [self.refresh_view performSelector:@selector(startAnimating)];
    }
}

-(void)dealloc{
    [self removeObserver:self forKeyPath:@"contentSize"];
}

@end

@interface WifiRefresh ()

@property (nonatomic, strong) CAShapeLayer *cylinder;
@property (nonatomic, strong) CAShapeLayer *circle;

@property (nonatomic, strong) CAShapeLayer *arc_left_1;
@property (nonatomic, strong) CAShapeLayer *arc_left_2;

@property (nonatomic, strong) CAShapeLayer *arc_right_1;
@property (nonatomic, strong) CAShapeLayer *arc_right_2;
@end

@implementation WifiRefresh

-(instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
        [self drawRefresh];
    }
    return self;
}

-(void)drawRefresh{
    
    CGFloat center_x = self.center.x;
    CGFloat center_y = self.frame.size.height / 2;
    CGFloat lineWidth = 2.5;
    CGFloat radius = 5;
    CGColorRef fillColor =  [UIColor colorWithRed:100/255.0 green:191/255.0 blue:187/255.0 alpha:1].CGColor;
     
    self.circle = [CAShapeLayer layer];
    self.circle.fillColor = fillColor;
    
    self.circle.path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(center_x - radius, center_y - radius * 2, radius * 2, radius * 2) cornerRadius:radius].CGPath;
     
    self.cylinder = [CAShapeLayer layer];
    self.cylinder.lineCap = kCALineCapRound;
    self.cylinder.fillColor = fillColor;
    
    self.cylinder.path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(center_x - 2, center_y - 1.5, 3, 20) cornerRadius:2].CGPath;
     
     
    //left
    self.arc_left_1 = [CAShapeLayer layer];
    self.arc_left_1.lineCap = kCALineCapRound;
    self.arc_left_1.fillColor = [UIColor clearColor].CGColor;
    self.arc_left_1.strokeColor = fillColor;
    self.arc_left_1.lineWidth = lineWidth;
    
    self.arc_left_1.path = [UIBezierPath bezierPathWithArcCenter:CGPointMake(center_x , center_y - radius) radius:radius + 3 startAngle:M_PI_2 + M_PI_4 + M_1_PI / 2 endAngle:M_PI + M_PI_4 - M_1_PI / 2 clockwise:YES].CGPath;
    
    self.arc_left_2 = [CAShapeLayer layer];
    self.arc_left_2.lineCap = kCALineCapRound;
    self.arc_left_2.fillColor = [UIColor clearColor].CGColor;
    self.arc_left_2.strokeColor = fillColor;
    self.arc_left_2.lineWidth = lineWidth;
    
    self.arc_left_2.path = [UIBezierPath bezierPathWithArcCenter:CGPointMake(center_x , center_y - radius) radius:radius + 3 + 5 startAngle:M_PI_2 + M_PI_4 + M_1_PI / 2 endAngle:M_PI + M_PI_4 - M_1_PI / 2 clockwise:YES].CGPath;
    
    
    //right
    self.arc_right_1 = [CAShapeLayer layer];
    self.arc_right_1.lineCap = kCALineCapRound;
    self.arc_right_1.fillColor = [UIColor clearColor].CGColor;
    self.arc_right_1.strokeColor = fillColor;
    self.arc_right_1.lineWidth = lineWidth;
    
    self.arc_right_1.path = [UIBezierPath bezierPathWithArcCenter:CGPointMake(center_x , center_y - radius) radius:radius + 3  startAngle:M_PI + M_PI_2 + M_PI_4  + M_1_PI / 2 endAngle:M_PI_4 - M_1_PI / 2 clockwise:YES].CGPath;
    
    self.arc_right_2 = [CAShapeLayer layer];
    self.arc_right_2.lineCap = kCALineCapRound;
    self.arc_right_2.fillColor = [UIColor clearColor].CGColor;
    self.arc_right_2.strokeColor = fillColor;
    self.arc_right_2.lineWidth = lineWidth;
    
    self.arc_right_2.path = [UIBezierPath bezierPathWithArcCenter:CGPointMake(center_x, center_y - radius) radius:radius + 3 + 5 startAngle:M_PI + M_PI_2 + M_PI_4 + M_1_PI / 2 endAngle:M_PI_4 - M_1_PI / 2 clockwise:YES].CGPath;
     
    [self.layer addSublayer:self.circle];
    [self.layer addSublayer:self.cylinder];
    [self.layer addSublayer:self.arc_left_1];
    [self.layer addSublayer:self.arc_left_2];
    [self.layer addSublayer:self.arc_right_1];
    [self.layer addSublayer:self.arc_right_2];
    
}

- (void)startAnimating{
    
    CGFloat center_x = self.center.x;
    CGFloat center_y = self.frame.size.height / 2;
    CGFloat lineWidth = 3;
    CGFloat radius = 5;
    
    //left
    UIBezierPath *path_left_1 = [UIBezierPath bezierPathWithArcCenter:CGPointMake(center_x , center_y - radius) radius:radius + 3 + 3 startAngle:M_PI_2 + M_PI_4 + M_1_PI / 2 endAngle:M_PI + M_PI_4 - M_1_PI / 2 clockwise:YES];
     
    CABasicAnimation *anim = [CABasicAnimation animation];
    anim.duration = 1.0;
    anim.repeatCount = MAXFLOAT;
    
    anim.toValue = (id)path_left_1.CGPath;
    [self.arc_left_1 addAnimation:anim forKey:@"path"];
    
    anim.toValue = @(lineWidth);
    [self.arc_left_1 addAnimation:anim forKey:@"lineWidth"];
    
    UIBezierPath *path_left_2 = [UIBezierPath bezierPathWithArcCenter:CGPointMake(center_x , center_y - radius) radius:radius + 8 + 4 startAngle:M_PI_2 + M_PI_4 + M_1_PI / 2  endAngle:M_PI + M_PI_4 - M_1_PI / 2 clockwise:YES];
     
    anim.toValue = (id)path_left_2.CGPath;
    [self.arc_left_2 addAnimation:anim forKey:@"path"];
    
    anim.toValue = @(lineWidth);
    [self.arc_left_2 addAnimation:anim forKey:@"lineWidth"];
     
    
    //right
    UIBezierPath *path_right_1 = [UIBezierPath bezierPathWithArcCenter:CGPointMake(center_x , center_y - radius) radius:radius + 3 + 3  startAngle:M_PI + M_PI_2 + M_PI_4 + M_1_PI / 2 endAngle:M_PI_4 - M_1_PI / 2 clockwise:YES];
    
    anim.toValue = (id)path_right_1.CGPath;
    [self.arc_right_1 addAnimation:anim forKey:@"path"];
    
    anim.toValue = @(lineWidth);
    [self.arc_right_1 addAnimation:anim forKey:@"lineWidth"];
    
    UIBezierPath *path_right_2 = [UIBezierPath bezierPathWithArcCenter:CGPointMake(center_x , center_y - radius) radius:radius + 8 + 4  startAngle:M_PI + M_PI_2 + M_PI_4 + M_1_PI / 2 endAngle:M_PI_4 - M_1_PI / 2 clockwise:YES];
    
    anim.toValue = (id)path_right_2.CGPath;
    [self.arc_right_2 addAnimation:anim forKey:@"path"];
    
    anim.toValue = @(lineWidth);
    [self.arc_right_2 addAnimation:anim forKey:@"lineWidth"];
    
    anim.fromValue = @0;
    anim.toValue = @1;
    
    [self.arc_left_1 addAnimation:anim forKey:@"opacity"];
    [self.arc_left_2 addAnimation:anim forKey:@"opacity"];
    
    [self.arc_right_1 addAnimation:anim forKey:@"opacity"];
    [self.arc_right_2 addAnimation:anim forKey:@"opacity"];
    
}

- (void)stopAnimating{
    [self.arc_left_1 removeAllAnimations];
    [self.arc_left_2 removeAllAnimations];
    [self.arc_right_1 removeAllAnimations];
    [self.arc_right_2 removeAllAnimations];
}
  
@end
 
@implementation JumpingBall

-(instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
        [self drawRefresh];
    }
    return self;
}

-(void)drawRefresh{
    
    CGFloat center_x = self.center.x;
    CGFloat center_y = self.frame.size.height / 2;
    CGFloat width = 8;
    CGFloat padding = 8;
    CGFloat radius = width / 2;
    CGColorRef fillColor =  [UIColor colorWithRed:100/255.0 green:190/255.0 blue:190/255.0 alpha:1].CGColor;
    
    
    UIBezierPath *path_middle = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(center_x - radius, center_y - radius, width, width) cornerRadius:radius];
    
    self.circle_middle = [CAShapeLayer layer];
    self.circle_middle.fillColor = fillColor;
    self.circle_middle.path = path_middle.CGPath;
    
    
    UIBezierPath *path_left = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(center_x - radius - width - padding, center_y - radius, width, width) cornerRadius:radius];
    
    self.circle_left = [CAShapeLayer layer];
    self.circle_left.fillColor = fillColor;
    self.circle_left.path = path_left.CGPath;
    
    UIBezierPath *path_right = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(center_x + radius + padding , center_y - radius, width, width) cornerRadius:radius];
    
    self.circle_right = [CAShapeLayer layer];
    self.circle_right.fillColor = fillColor;
    self.circle_right.path = path_right.CGPath;
     
    [self.layer addSublayer:self.circle_middle];
    [self.layer addSublayer:self.circle_left];
    [self.layer addSublayer:self.circle_right];
}

-(void)startAnimating{
    
//    CAKeyframeAnimation *anim = [CAKeyframeAnimation animationWithKeyPath:@"transform.y"];
    CABasicAnimation *anim = [CABasicAnimation animation];
     
    UIColor *fillColor =  [UIColor colorWithRed:100/255.0 green:190/255.0 blue:190/255.0 alpha:1];
 
    
    anim.duration = 1.2;
    anim.repeatCount = MAXFLOAT;
    
    CATransform3D transform = self.circle_left.transform;
    
//    anim.fromValue = (id)transform;
//    anim.toValue = @-20;
      
    [self.circle_left addAnimation:anim forKey:@"transform.y"];
      
    [self.circle_middle addAnimation:anim forKey:@"fillColor"];
    
    [self.circle_right addAnimation:anim forKey:@"fillColor"];
}

@end
