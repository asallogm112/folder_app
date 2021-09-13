//
//  TextFieldController.m
//  Folder
//
//  Created by chen on 2021/1/8.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "TextFieldController.h"
#import "Toast.h"

@interface TextFieldController ()<UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UITextField *input_field;

@end

@implementation TextFieldController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    if (self.title_label_text.length > 0) {
        self.title_label.text = self.title_label_text;
    }
    self.input_field.text = self.inputted_text;
     
    self.input_field.keyboardType = self.keyboardType;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.input_field becomeFirstResponder];
}

- (IBAction)apply:(id)sender {
    
    NSString *text = self.input_field.text;
    if (text.length > 0) {
        if (self.callbackBlock) {
            self.callbackBlock(text);
        }
        [self.navigationController popViewControllerAnimated:YES];
    }
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    [self apply:nil];
    return YES;
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
     
    if ([self.title_label_text containsString:@"电话"]) {
        NSString *text = textField.text;
        if ([@"" isEqualToString:string]) {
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
    }
    return YES;
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
