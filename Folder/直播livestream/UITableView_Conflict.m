//
//  UITableView_Conflict.m
//  Folder
//
//  Created by chen on 2022/6/23.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "UITableView_Conflict.h"

@interface UITableView_Conflict ()

@end

@implementation UITableView_Conflict

-(BOOL)gestureRecognizerShouldBegin:(UIPanGestureRecognizer *)gestureRecognizer{
    
    if (gestureRecognizer.view == self) {
        CGSize size = self.contentSize;
        CGFloat y = self.contentOffset.y;
        
        CGPoint velocity = [gestureRecognizer velocityInView:self];
        
        CGFloat threshold = size.height - self.frame.size.height;
        if (y <= 0 && velocity.y > 0) {
            return NO;
        }
        if (y >= threshold && velocity.y < 0) {
            return NO;
        }
    }
    return YES;
}

@end
