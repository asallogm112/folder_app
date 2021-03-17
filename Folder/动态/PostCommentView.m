//
//  PostCommentView.m
//  Folder
//
//  Created by chen on 2020/6/1.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "PostCommentView.h"
#import "HttpClient.h"
#import "UserEntity.h"

@interface PostCommentView ()<UITextViewDelegate>

@property (weak, nonatomic) IBOutlet UITextView *text_view;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *btm_contraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *height_constraint;
@property (weak, nonatomic) IBOutlet UILabel *placeholder_label;

@end

@implementation PostCommentView

-(void)awakeFromNib{
    [super awakeFromNib];
    [self initialize];
}
 
-(void)initialize{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(KeyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(KeyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
      
    self.frame = UIScreen.mainScreen.bounds;
    self.userInteractionEnabled = YES;
//    self.backgroundColor = [[UIColor blackColor]colorWithAlphaComponent:0.2];
}

-(void)KeyboardWillShow:(NSNotification *)noti{
    CGFloat height = [noti.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue].size.height;
    float duration = [noti.userInfo[UIKeyboardAnimationDurationUserInfoKey] floatValue];
    [UIView animateWithDuration:duration animations:^{
        self.btm_contraint.constant = height;
        [self layoutIfNeeded];
    }];
}

-(void)KeyboardWillHide:(NSNotification *)noti{
    float duration = [noti.userInfo[UIKeyboardAnimationDurationUserInfoKey] floatValue];
    [UIView animateWithDuration:duration animations:^{
        self.btm_contraint.constant = 0;
        [self layoutIfNeeded];
    }];
}

+(instancetype)show{
    PostCommentView *view = [[UINib nibWithNibName:@"PostCommentView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    [view.text_view becomeFirstResponder];
    [UIApplication.sharedApplication.keyWindow addSubview:view];
    
    return view;
}

-(BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text{
 
    if ([text isEqualToString:@"\n"]) { // \n == 点击发送
        [self endEditing:YES];
        [self post_comment];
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
    
    if (height < 38) {
        height =  38;
    }else if (height > 120){
        height =  120;
        textView.scrollEnabled=YES;
    }
    [UIView animateWithDuration:0.15 animations:^{
        self.height_constraint.constant = height;
        [self layoutIfNeeded];
    }];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    NSString *comment = self.text_view.text;
    if (self.inputted) {
        self.inputted(comment);
    }
    [self endEditing:YES];
    [self removeFromSuperview];
}

-(void)post_comment{
    
    if (UserEntity.sharedUser == nil) {
        [Toast showWithText:@"请先登录" inView:nil];
        return;
    }
    
    NSString *comment = self.text_view.text;
     
    if (comment.length == 0 || self.moment_id.length == 0) {
        return;
    }
    
    NSMutableDictionary *params = [NSMutableDictionary new];
    [params setObject:comment forKey:@"comment"];
    [params setObject:self.moment_id forKey:@"moment_id"];
    
    //回复 某个评论
    if (self.reply_to_cid) {
        [params setObject:self.reply_to_cid forKey:@"reply_to_cid"];
    }
    
    //回复下 评论 ->评论
    if (self.reply_to_userid) {
        [params setObject:self.reply_to_userid forKey:@"reply_to_userid"];
    }
    if (self.reply_to_nickname) {
        [params setObject:self.reply_to_nickname forKey:@"reply_to_nickname"];
    }
    
    [params setObject:UserEntity.sharedUser.user_id forKey:@"user_id"];
    [params setObject:UserEntity.sharedUser.nickname forKey:@"nickname"];
    [params setObject:UserEntity.sharedUser.avatar_small forKey:@"user_avatar"];
    
    int timestamp = [[NSDate date]timeIntervalSince1970];
    [params setObject:@(timestamp) forKey:@"create_timestamp"];
    
    [HttpClient POST:@"moment/post_comment" parameters:params success:^(id  _Nonnull json) {
        
        if ([json[@"success"] boolValue] == YES) {
            [self endEditing:YES];
            [self removeFromSuperview];
            if (self.inputted) {
                self.inputted(@"");
            }
            if (self.success) {
                self.success(params);
            }
        }
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)setMoment_id:(NSString *)moment_id{
    _moment_id = moment_id;
    if (self.reply_to_nickname) {
        self.placeholder_label.text = [NSString stringWithFormat:@"回复 @%@",self.reply_to_nickname];
    }
}

-(void)setInputted_content:(NSString *)inputted{
    _inputted_content = inputted;
    self.text_view.text = inputted;
    [self textViewDidChange:self.text_view];
}

@end
