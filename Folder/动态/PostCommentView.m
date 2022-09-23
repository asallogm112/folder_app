//
//  PostCommentView.m
//  Folder
//
//  Created by chen on 2020/6/1.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "PostCommentView.h"

@interface PostCommentView ()<UITextViewDelegate>

@property (weak, nonatomic) IBOutlet UITextView *text_view;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *btm_contraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *height_constraint; //for calc text
@property (weak, nonatomic) IBOutlet UILabel *placeholder_label;

@end

@implementation PostCommentView

-(void)awakeFromNib{
    [super awakeFromNib];
    self.frame = UIScreen.mainScreen.bounds;
    
    [self addObserver];
}

-(void)addObserver{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(KeyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(KeyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
}

-(void)KeyboardWillShow:(NSNotification *)noti{
    
    CGFloat height = [noti.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue].size.height;
    float duration = [noti.userInfo[UIKeyboardAnimationDurationUserInfoKey] floatValue];

    [UIView animateWithDuration:duration animations:^{
        self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.35];
        self.btm_contraint.constant = height;
        [self layoutIfNeeded];
    }];
}

-(void)KeyboardWillHide:(NSNotification *)noti{
    
    float duration = [noti.userInfo[UIKeyboardAnimationDurationUserInfoKey] floatValue];
    
    [UIView animateWithDuration:duration animations:^{
        
        self.backgroundColor = [UIColor clearColor];
        self.btm_contraint.constant = -100;
        [self layoutIfNeeded];
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

-(BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text{
 
    if ([text isEqualToString:@"\n"]) { //点击发送
        [self endEditing:YES];
        
        NSString *text = [textView.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        
        if (text.length && self.completionBlock) {
            self.completionBlock(textView.text);
            textView.text = @"";
        }
        return NO;
    }
    return YES;
}

-(void)textViewDidChange:(UITextView *)textView{
    if (textView.text.length) {
        self.placeholder_label.hidden = YES;
    }else{
        self.placeholder_label.hidden = NO;
    }
     
    CGSize size = [textView sizeThatFits:textView.frame.size];
         
    CGFloat height = size.height ; 
    textView.scrollEnabled = NO;
    
    if (height < 35) {
        height =  35;
    }else if (height > 120){
        height =  120;
        textView.scrollEnabled = YES;
    }
    [UIView animateWithDuration:0.2 animations:^{
        self.height_constraint.constant = height;
        [self layoutIfNeeded];
    }];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self endEditing:YES];

    if (self.cancelBlock) {
        self.cancelBlock(self.text_view.text);
    }
}

-(void)setPlaceholder:(NSString *)placeholder{
    self.placeholder_label.text = placeholder;
}

-(void)setInputted_content:(NSString *)inputted{
    _inputted_content = inputted;
    self.text_view.text = inputted;
    [self textViewDidChange:self.text_view];
}

-(void)showAnimated{
    
    [UIApplication.sharedApplication.keyWindow addSubview:self];
    [self.text_view becomeFirstResponder];
}

+(instancetype)showAnimated{
    
    PostCommentView *view = [[UINib nibWithNibName:@"PostCommentView" bundle:nil]instantiateWithOwner:nil options:nil].firstObject;
    [view showAnimated];
    
    return view;
}
@end
