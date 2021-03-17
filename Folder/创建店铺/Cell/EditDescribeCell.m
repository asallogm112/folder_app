//
//  EditDescribeCell.m
//  Folder
//
//  Created by chen on 2020/4/28.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "EditDescribeCell.h"

@interface EditDescribeCell ()<UITextViewDelegate>
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *height_constraint;

@end

@implementation EditDescribeCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)textViewDidChange:(UITextView *)textView{
     
    CGSize size = [textView sizeThatFits:textView.frame.size];
    
    CGFloat height = size.height;
    
    if (height < 40) {
        height = 40;
    }else if (height > 100){
        height = 100;
    }
    self.height_constraint.constant = height;
}
@end
