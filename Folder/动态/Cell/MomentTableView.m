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

@interface MomentTableView ()
 
@property (nonatomic, strong) UIActivityIndicatorView *center_indicator;
@property (nonatomic, strong) UIActivityIndicatorView *bottom_indicator;

@property (nonatomic, assign) RefreshState refreshState;
@property (nonatomic, strong) UILabel *tip_label;

@property (nonatomic, strong) UIView *refresh_view;
@property (nonatomic, strong) CAShapeLayer *progress_layer;
@property (nonatomic, assign) int refresh_height;

@end

@implementation MomentTableView

-(void)awakeFromNib{
    [super awakeFromNib];
     
    [self addSubview:self.center_indicator];
    
    [self addObserver:self forKeyPath:@"contentSize" options:(NSKeyValueObservingOptionNew) context:nil];
    [self addObserver:self forKeyPath:@"contentOffset" options:(NSKeyValueObservingOptionNew) context:nil];
    
    self.refresh_height = 50;
    self.contentInset = UIEdgeInsetsMake(0, 0, self.refresh_height, 0);//bottom load more && no more data

}

-(void)layoutSubviews{
    [super layoutSubviews];
    self.center_indicator.center = CGPointMake(CGRectGetMidX(self.bounds), CGRectGetMidY(self.bounds));
     
    if (_refresh_view == nil) {
        _refresh_view = [[UIView alloc] initWithFrame:CGRectMake(0, - self.refresh_height, self.refresh_height, self.refresh_height)];
        _refresh_view.center = CGPointMake(self.frame.size.width / 2, - self.refresh_height / 2);
//        _refresh_view.transform = CGAffineTransformMakeRotation(-M_PI/4);
        
        CAGradientLayer *layer_right = [CAGradientLayer layer];
        
        layer_right.frame = CGRectMake(20, 5, 20, 40);
        layer_right.colors = @[(id)[[UIColor whiteColor] colorWithAlphaComponent:0.5].CGColor,(id)[[UIColor redColor] colorWithAlphaComponent:0.85].CGColor];
        
        [_refresh_view.layer addSublayer:layer_right];
        
        CAGradientLayer *layer_left = [CAGradientLayer layer];
        
        layer_left.frame = CGRectMake(0, 5, 20, 40);
        layer_left.colors = @[(id)[[UIColor redColor] colorWithAlphaComponent:0.55].CGColor,(id)[UIColor redColor].CGColor];
        layer_left.startPoint = CGPointMake(0.5, 1);
        layer_left.endPoint = CGPointMake(0.5, 0);
        
        [_refresh_view.layer addSublayer:layer_left];
         
        CAShapeLayer *shape_layer = [CAShapeLayer layer];
        shape_layer.frame = _refresh_view.bounds;
        
        int corner = 28;
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, corner, corner) cornerRadius:corner/2];
        
        shape_layer.lineWidth = 3.0;
        shape_layer.fillColor = [UIColor clearColor].CGColor;
        shape_layer.strokeColor = [UIColor greenColor].CGColor;
        shape_layer.path = path.CGPath;
        
        [_refresh_view.layer addSublayer:shape_layer];
 
        _progress_layer = shape_layer;
        
//        [_refresh_view.layer setMask:shape_layer];
        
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
        [self.center_indicator removeFromSuperview];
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
            
            CGFloat ratio = fabs(offset_y) /50;
            self.progress_layer.strokeEnd = ratio;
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
 
-(UIActivityIndicatorView *)center_indicator{
    if (_center_indicator == nil) {
        _center_indicator = [[UIActivityIndicatorView alloc] init];
        if (@available(iOS 13.0, *)) {
            _center_indicator.activityIndicatorViewStyle = UIActivityIndicatorViewStyleMedium;
        } else {
            _center_indicator.activityIndicatorViewStyle = UIActivityIndicatorViewStyleGray;
        }
        _center_indicator.hidesWhenStopped = YES;
        [_center_indicator startAnimating];
    }
    return _center_indicator;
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
