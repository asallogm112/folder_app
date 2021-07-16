//
//  SMSViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "SMSViewController.h"
#import "Utils.h"
#import <WXApi.h>
#import "Toast.h"
#import "HttpClient.h"

@interface SMSViewController ()<UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UIButton *backBtn;
@property (weak, nonatomic) IBOutlet UITextField *phoneField;
@property (weak, nonatomic) IBOutlet UITextField *codeField;
@property (weak, nonatomic) IBOutlet UIButton *smsBtn;
@property (weak, nonatomic) IBOutlet UIButton *loginBtn;

@end

@implementation SMSViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.phoneField becomeFirstResponder];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textFieldDidChange) name:UITextFieldTextDidChangeNotification object:nil];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)getCode:(id)sender {
}

- (IBAction)doLogin:(id)sender {
    [self.view endEditing:YES];
    
    NSString *phone = self.phoneField.text;
    NSString *code = self.codeField.text;
    phone = [phone stringByReplacingOccurrencesOfString:@" " withString:@""];
    
    [HttpClient GET:@"user/sms_login" parameters:@{@"phone":phone,@"code":code} success:^(id  _Nonnull json) {
        
        NSDictionary *user = json[@"data"];
        NSString *path = [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0] stringByAppendingPathComponent:@"User.archive"];
        [NSKeyedArchiver archiveRootObject:user toFile:path];
        [self dismissViewControllerAnimated:YES completion:nil]; 
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

- (IBAction)protocol:(id)sender {
}

- (IBAction)privacy:(id)sender {
}

- (IBAction)wxLogin:(id)sender {
    
    [WXApi registerApp:@"wx3521538652c94aa3"];
     
    SendAuthReq *auth = [[SendAuthReq alloc]init];
    auth.scope = @"snsapi_userinfo";
    auth.state = @"state";
    [WXApi sendAuthReq:auth viewController:self delegate:nil];
}

- (void)onResp:(NSNotification *)noti{
    SendAuthResp *resp = noti.object;
    NSString *code = resp.code;
    if (!code || !code.length) {
        return;
    }
  
    [Toast showInView:self.view];
    [HttpClient GET:@"wx_login" parameters:@{@"code":code} success:^(id json) {
          
        [Toast showWithText:json[@"msg"] inView:self.view];
        
        if (![json[@"error"] boolValue]) {
            NSDictionary *user = json[@"data"];
            
            NSString *path = [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0] stringByAppendingPathComponent:@"User.archive"];
            [NSKeyedArchiver archiveRootObject:user toFile:path];
            [self dismissViewControllerAnimated:YES completion:nil];
        }
        
    } failure:^(NSError * _Nonnull error) {
        [Toast showWithText:@"服务器连接超时" inView:self.view];
    }];
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
     
    NSString *text = textField.text;
    if ([@"" isEqualToString:string]) {
        
        if ([text hasSuffix:@" "]) {
            textField.text = [text stringByReplacingCharactersInRange:NSMakeRange(text.length -1, 1) withString:@""];
        }
        return YES;
    }
    if (textField == self.phoneField) {
        if (text.length == 3) {
            textField.text = [text stringByAppendingString:@" "];
        }else if (text.length == 8){
            textField.text = [text stringByAppendingString:@" "];
        }else if (text.length >= 13) {
            return NO;
        }
    }else{
        if (text.length >= 6) {
            return NO;
        }
    }
    return YES;
}

-(void)textFieldDidChange{
    
    if (self.phoneField.text.length >= 9) { //13
        self.smsBtn.enabled = YES;
        [self.smsBtn setTitleColor:[UIColor blackColor] forState:(UIControlStateNormal)];
    }else{
        self.smsBtn.enabled = NO;
        [self.smsBtn setTitleColor:[UIColor lightGrayColor] forState:(UIControlStateNormal)];
    }
    
    if (self.phoneField.text.length >= 9 && self.codeField.text.length >= 4) {//13
        self.loginBtn.enabled=YES;
        [self.loginBtn setBackgroundColor:[UIColor systemGreenColor]];
    }else{
        self.loginBtn.enabled=NO;
        [self.loginBtn setBackgroundColor:[UIColor groupTableViewBackgroundColor]];
    }
}
  
-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}
@end
