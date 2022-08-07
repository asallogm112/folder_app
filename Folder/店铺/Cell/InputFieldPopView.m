//
//  InputFieldPopView.m
//  Folder
//
//  Created by chen on 2020/4/21.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "InputFieldPopView.h"
#import "OkHttp.h"
#import "Utils.h"
#import "Toast.h"

@interface InputFieldPopView ()<UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UIView *border_view;
@property (weak, nonatomic) IBOutlet UITextField *name_filed;

@end

@implementation InputFieldPopView

-(void)awakeFromNib{
    [super awakeFromNib];
    self.frame = UIScreen.mainScreen.bounds;
    
    //E9455A red
    self.border_view.layer.cornerRadius = 4;
    self.border_view.layer.borderWidth = 1;
    self.border_view.layer.borderColor = [UIColor groupTableViewBackgroundColor].CGColor;
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    
    [self doApply:nil];
    return YES;
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self endEditing:YES];
}

- (IBAction)cancel:(id)sender {
    [self removeFromSuperview];
}

- (IBAction)doApply:(id)sender {
     
    NSString *text = self.name_filed.text;
    if (text.length > 0) {
        if (self.completion) {
            self.completion(text);
        }
        [self removeFromSuperview];
    }
}

-(void)showAnimated{
    [UIApplication.sharedApplication.keyWindow addSubview:self];
    [self.name_filed becomeFirstResponder];
}

//-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
//
//    if (textField == self.color_field) {
//
//        if (![string isEqualToString:@""]) {
//            NSString *text = textField.text;
//            if (text.length == 5) {
//                text = [text stringByAppendingString:string];
//                if (![text hasPrefix:@"#"] && ![text hasPrefix:@"0x"] && ![text hasPrefix:@"0X"]) {
//                    text = [@"#" stringByAppendingString:text];
//                    UIColor *color = [Utils hexColor:text];
//                    if (color) {
//                        self.color_view.backgroundColor = color;
//                        textField.text = text;
//                    }else{
//                        self.color_view.backgroundColor = [UIColor blackColor];
//                    }
//                }
//            }else if (text.length == 6) {
//                text = [text stringByAppendingString:string];
//                if ([text hasPrefix:@"#"]){
//                    UIColor *color = [Utils hexColor:text];
//                    if (color) {
//                        self.color_view.backgroundColor = color;
//                    }else{
//                        self.color_view.backgroundColor = [UIColor blackColor];
//                    }
//                }else{
//                    self.color_view.backgroundColor = [UIColor blackColor];
//                }
//            }else if (text.length >= 7){
//                return NO;
//            } else{
//                self.color_view.backgroundColor = [UIColor blackColor];
//            }
//        }
//    }
//    return YES;
//}

@end
