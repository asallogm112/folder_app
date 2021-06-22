//
//  LedBoardCell.m
//  Folder
//
//  Created by chen on 2021/6/11.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "LedBoardCell.h"
#import <TXScrollLabelView.h>
#import <MarqueeLabel/MarqueeLabel-Swift.h>

@interface LedBoardCell ()<UITextFieldDelegate>
@property (weak, nonatomic) IBOutlet MarqueeLabel *marquee_label;
@end

@implementation LedBoardCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    self.marquee_label.text = textField.text;
}

-(void)prepareForReuse{
    [super prepareForReuse];
    
    [self.marquee_label restartLabel];
}
@end
