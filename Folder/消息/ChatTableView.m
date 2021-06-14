//
//  ChatTableView.m
//  Nearby
//
//  Created by chen on 2020/3/5.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ChatTableView.h"
 
typedef NS_ENUM(NSUInteger, ChatTableViewState) {
    ChatTableStateDisabled,
    ChatTableStateIdle,
    ChatTableStateWillRefreshing,
    ChatTableStateRefreshing,
};

@interface ChatTableView()<UIScrollViewDelegate>

@property (nonatomic, assign) ChatTableViewState state;
@property (nonatomic, strong) UIActivityIndicatorView *indicator;

@end

@implementation ChatTableView

-(void)awakeFromNib{
    [super awakeFromNib];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(didTap:)];
    [self addGestureRecognizer:tap];
}

-(void)didTap:(id)sender{
    [self.superview endEditing:YES]; //system 键盘 hide,
    [[NSNotificationCenter defaultCenter] postNotificationName:UIKeyboardWillHideNotification object:nil];
}

-(void)setRefreshHandler:(void (^)(void))refreshHandler{
    _refreshHandler = refreshHandler;
    [self addObserver:self forKeyPath:@"contentOffset" options:(NSKeyValueObservingOptionNew) context:nil];
}
 
-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context{
    [self contentOffsetDidChange];
}

-(void)contentOffsetDidChange{
    
//    if (self.state == ChatTableStateDisabled) {
//        return;
//    }
    
    if (self.isDragging) {
        
    }
    
    CGFloat offsetY = self.contentOffset.y;
    
    NSLog(@"   --- offsetY    :   %.0f ---   ",offsetY);
    
//    if (offsetY > 0) {
//        return;
//    }
    
    if (offsetY < 0) {
        if (self.state == ChatTableStateIdle) {
            self.state = ChatTableStateWillRefreshing;
            NSLog(@"   ---   :   %@ ---   ",@"WillRefreshing");
        }else if (self.state == ChatTableStateWillRefreshing) {
            self.state = ChatTableStateRefreshing;
            NSLog(@"   ---   :   %@ ---   ",@"   Refreshing");
        }
    }
}
 

-(void)setState:(ChatTableViewState)state{
    if (state == self.state) {
        return;
    }
    _state = state;
    
    if (_state == ChatTableStateRefreshing){
        
        if (self.refreshHandler) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(02.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                self.state = ChatTableStateIdle;
                self.refreshHandler();
            });
        }
        
    }else if (_state == ChatTableStateDisabled){
        [_indicator stopAnimating];
        [_indicator removeFromSuperview];
        [UIView animateWithDuration:0.2 animations:^{
            [self setContentInset:UIEdgeInsetsMake(0, 0, 0, 0)];
        }];
    }
}

-(void)enableRefreshing{
    [self insertSubview:self.indicator atIndex:0];
    [self setContentInset:UIEdgeInsetsMake(44, 0, 0, 0)];
    self.state = ChatTableStateIdle;
}

-(void)disableRefreshing{
    self.state = ChatTableStateDisabled;
}

-(UIActivityIndicatorView *)indicator{
    if (_indicator == nil) {
        CGFloat size = 44;
        CGFloat width = UIScreen.mainScreen.bounds.size.width;
        
        _indicator = [[UIActivityIndicatorView alloc]initWithFrame:CGRectMake((width-size)/2, -size, size, size)];
        _indicator.hidesWhenStopped=YES;
        if (@available(iOS 13.0, *)) {
            _indicator.activityIndicatorViewStyle=UIActivityIndicatorViewStyleMedium;
        } else {
            _indicator.activityIndicatorViewStyle=UIActivityIndicatorViewStyleGray;
        }
        [_indicator startAnimating];
    }
    return _indicator;
}

-(void)dealloc{
    [self removeObserver:self forKeyPath:@"contentOffset"];
}
@end
