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
    RefreshStateUpToRefresh,
    RefreshStateRefreshing,
    RefreshStateUpToLoadMore,
    RefreshStateLoadingMore,
    RefreshStateNoMoreData,
};

@interface MomentTableView ()

@property (nonatomic, strong) UIActivityIndicatorView *bottom_indicator;
@property (nonatomic, strong) UILabel *tip_label;

@property (nonatomic, assign) RefreshState refreshState;
@property (nonatomic, assign) RefreshState loadMoreState;

@property (nonatomic, strong) UIView *refresh_view;
@property (nonatomic, strong) CAShapeLayer *progress_layer;
@property (nonatomic, assign) CGFloat refresh_height;

@property (nonatomic, assign) BOOL adjustedFrame;

@end

@implementation MomentTableView

-(void)awakeFromNib{
    [super awakeFromNib];
        
    self.refresh_height = 50;
    self.contentInset = UIEdgeInsetsMake(0, 0, self.refresh_height, 0);//bottom inset
    [self setup];
}

-(void)setup{
    if (_refresh_view == nil) {
        _refresh_view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.refresh_height, self.refresh_height)];
        
        UIColor *strokeColor = [UIColor colorWithRed:57/255.0 green:129/255.0 blue:136/255.0 alpha:1];
        CGFloat lineWidth = 3;
        CGFloat radius = 28/2;
        CGFloat y = self.refresh_height / 2 - radius;
        
        //--left
        CAGradientLayer *left = [CAGradientLayer layer];
            
        left.frame = CGRectMake(self.refresh_height/2 - radius, y , radius, radius * 2);
        left.colors = @[(id)[strokeColor colorWithAlphaComponent:0.5].CGColor,(id)strokeColor.CGColor];
        
        left.startPoint = CGPointMake(1, 1);
        left.endPoint = CGPointMake(0, 0);
        
        //--right
        CAGradientLayer *right = [CAGradientLayer layer];
        right.frame = CGRectMake(self.refresh_height/2, y, radius, radius * 2);
        
        right.colors = @[(id)[UIColor whiteColor].CGColor,(id)[strokeColor colorWithAlphaComponent:0.53].CGColor];
        
        right.startPoint = CGPointZero;
        right.endPoint = CGPointMake(0, 1);

        //--mask
        CAGradientLayer *gradient = [CAGradientLayer layer];
        [gradient addSublayer:left];
        [gradient addSublayer:right];
        
        CGRect rect = CGRectMake(left.frame.origin.x + lineWidth, y + lineWidth, radius * 2 - lineWidth * 2, radius * 2 - lineWidth * 2);
        
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:rect cornerRadius:rect.size.width/2];
        
        CAShapeLayer *mask_layer = [CAShapeLayer layer];
        mask_layer.path = path.CGPath;
        mask_layer.lineWidth = lineWidth;
        mask_layer.fillColor = [UIColor clearColor].CGColor;
        mask_layer.strokeColor = strokeColor.CGColor;
        
        [gradient setMask:mask_layer];
        
        [_refresh_view.layer addSublayer:gradient];
        
        _progress_layer = mask_layer;
        
        _refresh_view.transform = CGAffineTransformMakeRotation(M_PI);
        [self addSubview:_refresh_view];
    }
}

-(void)layoutSubviews{
    [super layoutSubviews];

    if (self.adjustedFrame == NO) {
        self.adjustedFrame = YES;
        CGFloat center_y = - self.refresh_height / 2 + 4;
        _refresh_view.center = CGPointMake(self.frame.size.width / 2, center_y);
    }
}

-(void)contentOffsetDidChange{
    
    if (_refreshState == RefreshStateRefreshing || self.loadMoreState == RefreshStateLoadingMore) {
        return;
    }
    
    CGFloat offset_y = self.contentOffset.y;
    CGFloat self_height = self.frame.size.height;
    CGFloat content_height = self.contentSize.height;

    if(offset_y < 0){ //pulling state
        CGFloat ratio = fabs(offset_y) / (self.refresh_height);
        self.progress_layer.strokeEnd = ratio;
    }
    
    //refresh
    if (self.isDragging) {
        
        if (offset_y < -self.refresh_height) { //up to refresh state
            self.refreshState = RefreshStateUpToRefresh;
        }else{
            self.refreshState = RefreshStateIdle;
        }
    }
    else{ //手松开
        if (_refreshState == RefreshStateUpToRefresh) { //up to refresh state
            [self beginRefreshing];
        }
    }
    
    //不需要加载更多
    if (_loadMoreState == RefreshStateNoMoreData) {
        if (self.tip_label.frame.origin.y < content_height) {
        
        }
        [self update_btm_status];
        return;
    }
    if (content_height <= 100 || offset_y <= 100) {
        return;
    }
    
    if (offset_y < content_height - self_height - 44) { //偏移 44, 加载更多
        return;
    }else{
        if (_loadMoreState != RefreshStateNoMoreData) {
            self.loadMoreState = RefreshStateUpToLoadMore;
        }
        if (self.loadMoreState == RefreshStateUpToLoadMore) { //load more
            self.loadMoreState = RefreshStateLoadingMore;
            
            if (self.loadMoreBlock) {
                self.loadMoreBlock();
            }
            [self update_btm_status];
        }
    }
}

-(void)beginRefreshing{
    
    if (_refreshState != RefreshStateRefreshing) {
        _refreshState = RefreshStateRefreshing;
        if (self.refreshBlock) {
            self.refreshBlock();
        }
    }
    
    [[[UIImpactFeedbackGenerator alloc]initWithStyle:UIImpactFeedbackStyleLight] impactOccurred];
    
    [UIView animateWithDuration:0.2 animations:^{
        
        UIEdgeInsets inset = self.contentInset;
        inset.top = self.refresh_height;
        self.contentInset = inset;
        
        CGPoint offset = self.contentOffset;
        offset.y = -self.refresh_height;
        [self setContentOffset:offset animated:NO];
    }];
    
    CABasicAnimation *anim = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
    anim.repeatCount = MAXFLOAT;
    anim.duration = 0.35;
    anim.fromValue = [NSNumber numberWithInt:0];
    anim.toValue = [NSNumber numberWithLong:2*M_PI];
    
    [_refresh_view.layer addAnimation:anim forKey:@"rotate"];
}

-(void)endRefreshing{
    
    if (_refreshState == RefreshStateRefreshing) {
        self.refreshState = RefreshStateIdle;

        [UIView animateWithDuration:0.25 animations:^{
            
            UIEdgeInsets inset = self.contentInset;
            inset.top = 0;
            self.contentInset = inset;
            
            CGPoint offset = self.contentOffset;
            offset.y = 0;
            [self setContentOffset:offset animated:NO];
        }];
        [_refresh_view.layer removeAllAnimations];
    }
}

-(void)endLoadingMore{
    if (_loadMoreState == RefreshStateLoadingMore) {
        self.loadMoreState = RefreshStateIdle;
        
        self.bottom_indicator.hidden = YES;
        [self.bottom_indicator stopAnimating];
        self.tip_label.text = @"";
    }
}

-(void)showError{
    self.refreshState = RefreshStateIdle;
    self.loadMoreState = RefreshStateIdle;
}

-(void)showNoMoreData{
    
    self.loadMoreState = RefreshStateNoMoreData;
    [self update_btm_status];
}

-(void)update_btm_status{
    
    if (_loadMoreState == RefreshStateLoadingMore) {
        self.bottom_indicator.hidden = NO;
        [self.bottom_indicator startAnimating];
        self.tip_label.text = @"加载中";
    }
    else if (self.loadMoreState == RefreshStateNoMoreData){
        self.bottom_indicator.hidden = YES;
        [self.bottom_indicator stopAnimating];
        self.tip_label.text = @"暂无更多了";
    }
    
    CGSize contentSize = self.contentSize;
    
    CGFloat center_y = contentSize.height + self.contentInset.bottom /2;
    
    [self.tip_label sizeToFit];
    self.tip_label.center = CGPointMake(contentSize.width / 2 + 3, center_y);
        
    self.bottom_indicator.center = CGPointMake(_tip_label.frame.origin.x - 15, center_y);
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
        [_bottom_indicator sizeToFit];
        [self addSubview:_bottom_indicator];
    }
    return _bottom_indicator;
}

-(UILabel *)tip_label{
    if (_tip_label == nil) {
        _tip_label = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, 100, 40)];
        _tip_label.font = [UIFont systemFontOfSize:14];
        _tip_label.textAlignment = NSTextAlignmentCenter;
        _tip_label.textColor = [UIColor lightGrayColor];
        _tip_label.text = @"没有更多了";
        [self addSubview:_tip_label];
    }
    return _tip_label;
}

-(void)didMoveToWindow{
    [super didMoveToWindow];
    
    if (self.window && self.refreshState == RefreshStateRefreshing) {
        [self beginRefreshing];
    }
}
@end
