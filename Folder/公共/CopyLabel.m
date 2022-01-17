//
//  CopyLabel.m
//  Folder
//
//  Created by chen on 2020/5/22.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "CopyLabel.h"


@implementation CopyLabel{
    NSString *_innerText;
    NSInteger _numberOfLines;
}

-(void)awakeFromNib{
    [super awakeFromNib];
    
    self.userInteractionEnabled = YES;
    _numberOfLines = self.numberOfLines;
    
    UILongPressGestureRecognizer *long_press_gesture = [[UILongPressGestureRecognizer alloc]initWithTarget:self action:@selector(long_press_gesture)];
    [self addGestureRecognizer:long_press_gesture];
}

-(void)setText:(NSString *)text{

    [super setText:text];
    _innerText = text;
}

-(void)long_press_gesture{
    [self becomeFirstResponder];
    self.userInteractionEnabled = YES;
    
    UIMenuItem *copy_menu_item = [[UIMenuItem alloc] initWithTitle:@"复制" action:@selector(copy_text:)];
    UIMenuController.sharedMenuController.menuItems = @[copy_menu_item];
    
    if (@available(iOS 13.0, *)) {
        [UIMenuController.sharedMenuController showMenuFromView:self.superview rect:self.frame];
    } else {
        [UIMenuController.sharedMenuController setMenuVisible:YES animated:YES];
        [UIMenuController.sharedMenuController setTargetRect:self.frame inView:self.superview];
    }
}

-(BOOL)canBecomeFirstResponder{
    return YES;
}

-(BOOL)canPerformAction:(SEL)action withSender:(id)sender{
    if (action == @selector(copy_text:)) {
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(willHideMenu) name:UIMenuControllerWillHideMenuNotification object:nil];
        self.backgroundColor = [[UIColor groupTableViewBackgroundColor] colorWithAlphaComponent:0.75];
        return YES;
    }
    return NO;
}

-(void)copy_text:(id)sender{
    [UIPasteboard generalPasteboard].string = self.text;
}

-(void)willHideMenu{ //颜色变回来
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    self.backgroundColor = [UIColor clearColor];
    
    if (@available(iOS 13.0, *)) {
        [UIMenuController.sharedMenuController hideMenu];
        [UIMenuController.sharedMenuController hideMenuFromView:self.superview];
    } else {
        [UIMenuController.sharedMenuController setMenuVisible:NO animated:YES];
    }
}

-(void)layoutSubviews{
    [super layoutSubviews];
    
    if (_numberOfLines > 0) {
        NSArray *lines = @[];
        
        if (lines.count <= _numberOfLines) {
            return;
        }
        
        NSString *text = lines[_numberOfLines - 1];
        
        NSMutableAttributedString *fullText = [[NSMutableAttributedString alloc] initWithString:_innerText];
         
        NSAttributedString *moreAttr = [[NSAttributedString alloc]initWithString:@"...查看全部\n" attributes:@{NSFontAttributeName:self.font,NSForegroundColorAttributeName:[UIColor lightGrayColor]}];
        
        NSRange range = [fullText.string rangeOfString:text];
        
        [fullText replaceCharactersInRange:range withAttributedString:moreAttr];
        
        self.attributedText = fullText;
    }
}

@end
