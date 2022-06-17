//
//  FloatView.m
//  Folder
//
//  Created by chen on 2022/6/13.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "FloatView.h"

@interface FloatView ()
@property (weak, nonatomic) IBOutlet UIView *panel_view;

@end

@implementation FloatView

-(void)awakeFromNib{
    [super awakeFromNib];
    
    self.frame = UIScreen.mainScreen.bounds;
}

-(void)showAnimated{
    
    [self insertSubview:self.player.view atIndex:0];
    [UIApplication.sharedApplication.keyWindow addSubview:self];
    
    self.player.view.frame = _originFrame;
    
    self.panel_view.hidden = YES;
    self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.2];
    
    CGSize size = _player.naturalSize;
    CGFloat width = self.frame.size.width;
    CGFloat height = width / size.width * size.height;
    
    [UIView animateWithDuration:0.25 animations:^{
        
        self.backgroundColor = [UIColor colorWithWhite:0 alpha:1];
        self.player.view.frame = CGRectMake(0, self.frame.size.height/2 - height/2, width, height);
        
    } completion:^(BOOL finished) {
        self.panel_view.hidden = NO;
    }];
}

-(IBAction)hideAnimated:(id)sender{
    
    self.panel_view.hidden = YES;
    
    CGFloat width = self.frame.size.width;
    CGFloat height = width / _originFrame.size.width * _originFrame.size.height;
    
    self.player.view.frame = CGRectMake(0, self.frame.size.height/2 - height/2, width, height);
    
    [UIView animateWithDuration:0.25 animations:^{
        
        self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.1];
        
        self.player.view.frame = self.originFrame;
        
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
        if (self.completion) {
            self.completion();
        }
    }];
}
@end
