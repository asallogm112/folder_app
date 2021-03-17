//
//  PostInputCell.m
//  Folder
//
//  Created by chen on 2020/4/2.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "PostInputCell.h"

@interface PostInputCell ()<UITextViewDelegate>
@property (weak, nonatomic) IBOutlet UILabel *placeholder;

@end

@implementation PostInputCell
 
-(void)textViewDidChange:(UITextView *)textView{
    self.placeholder.hidden=textView.text.length;
}


@end
