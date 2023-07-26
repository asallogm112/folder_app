//
//  PhoneField.m
//  Folder
//
//  Created by chen on 2022/10/16.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "PhoneField.h"

@interface PhoneField ()<UITextFieldDelegate>

@end

@implementation PhoneField

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        
        [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(textFieldDidChange:) name:UITextFieldTextDidChangeNotification object:nil];
    }
    return self;
}

-(void)textFieldDidChange:(NSNotification *)noti{
    
    NSString *text = self.text;
    
    if (text.length == 3) {
        self.text = [text stringByAppendingString:@" "];
    }else if (text.length == 8){
        self.text = [text stringByAppendingString:@" "];
    }
}

@end
