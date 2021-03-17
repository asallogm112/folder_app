//
//  BuyQuantityCell.m
//  Folder
//
//  Created by chen on 2021/2/7.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "BuyQuantityCell.h"

@interface BuyQuantityCell ()<UITextFieldDelegate>

@end

@implementation BuyQuantityCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (IBAction)minus:(id)sender {
    
    NSString *quantity = self.quantity_field.text;
    int intValue = [quantity intValue];
    if (intValue > 1) {
        intValue --;
    }
    self.quantity_field.text = [NSString stringWithFormat:@"%d",intValue];
}

- (IBAction)plus:(id)sender {
    
    NSString *quantity = self.quantity_field.text;
    int intValue = [quantity intValue];
    intValue ++;
    self.quantity_field.text = [NSString stringWithFormat:@"%d",intValue];
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    
    NSString *quantity = self.quantity_field.text;
    int intValue = [quantity intValue];
    if (intValue <= 0) {
        self.quantity_field.text = @"1";
    }else if (intValue > 99){
        self.quantity_field.text = @"99";
    }
}

@end
