//
//  ApplyShopPhoneCell.m
//  Folder
//
//  Created by chen on 2022/7/12.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ApplyShopPhoneCell.h"

@interface ApplyShopPhoneCell ()<UITextFieldDelegate>
@property (weak, nonatomic) IBOutlet UITextField *phone_field;

@end

@implementation ApplyShopPhoneCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
}

-(void)setParams_dic:(NSMutableDictionary *)params_dic{
    _params_dic = params_dic;
    self.phone_field.text = params_dic[@"phone"];
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
     
    NSString *text = textField.text;
    if ([@"" isEqualToString:string]) { //是删除键
        
        if ([text hasSuffix:@" "]) {
            textField.text = [text stringByReplacingCharactersInRange:NSMakeRange(text.length -1, 1) withString:@""];
        }
        return YES;
    }
    if (text.length == 3) {
        textField.text = [text stringByAppendingString:@" "];
    }else if (text.length == 8){
        textField.text = [text stringByAppendingString:@" "];
    }else if (text.length >= 13) {
        return NO;
    }
    return YES;
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    NSString *text = textField.text;
    [self.params_dic setValue:text forKey:@"phone"];
}
@end
