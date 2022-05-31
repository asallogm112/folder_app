//
//  AddSkuItemCell.m
//  Folder
//
//  Created by chen on 2022/4/30.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "AddSkuItemCell.h"

@interface AddSkuItemCell ()

@property (weak, nonatomic) IBOutlet UIView *container_view;

@end

@implementation AddSkuItemCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.container_view.layer.borderWidth = 1;
    self.container_view.layer.borderColor = [UIColor groupTableViewBackgroundColor].CGColor;
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    NSString *text = textField.text;
    
    if (text.length == 0) {
        return;
    }
    self.dic[@"title"] = text;
}

@end
