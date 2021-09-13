//
//  NewCategoryPopView.m
//  Folder
//
//  Created by chen on 2020/4/21.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "NewCategoryPopView.h"
#import "HttpClient.h"
#import "Utils.h"
#import "Toast.h"

@interface NewCategoryPopView ()<UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UITextField *name_filed;

@end

@implementation NewCategoryPopView

-(void)awakeFromNib{
    [super awakeFromNib];
    self.frame = UIScreen.mainScreen.bounds;
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self endEditing:YES];
}

- (IBAction)cancel:(id)sender {
    [self removeFromSuperview];
}

- (IBAction)apply:(id)sender {
     
    NSMutableDictionary *params = [NSMutableDictionary new];
    NSString *name = self.name_filed.text;
    
    [params addEntriesFromDictionary:@{@"shop_id":self.shop_id ? : @""}];
    [params addEntriesFromDictionary:@{@"name":name}];
    
    [HttpClient GET:@"shop/create_shop_category" parameters:params success:^(id json) {
        
        if (self.callbackBlock) {
            self.callbackBlock();
        }
        [self cancel:nil];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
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
