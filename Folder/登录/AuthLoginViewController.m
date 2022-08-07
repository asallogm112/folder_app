//
//  AuthLoginViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "AuthLoginViewController.h"
#import "SMSViewController.h"
#import "OkHttp.h"
#import <WXApi.h>
#import "Toast.h"
#import "H5ViewController.h" 
#import "Utils.h"

@interface AuthLoginViewController ()<WXApiDelegate>

@property (weak, nonatomic) IBOutlet UIButton *authBtn;
@property (weak, nonatomic) IBOutlet UIButton *closeBtn;

@property (weak, nonatomic) IBOutlet UIButton *tourBtn;
@property (weak, nonatomic) IBOutlet UIButton *wxBtn;

@end

@implementation AuthLoginViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.tourBtn.layer.borderColor = [UIColor colorWithRed:60/255.0 green:130/255.0 blue:140/255.0 alpha:1].CGColor;
    
//    [self.closeBtn setImage:[Utils drawCloseImage:CGSizeMake(16, 16)] forState:(UIControlStateNormal)];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onResp:) name:@"WXAuthCallback" object:nil];
}

- (IBAction)authLogin:(id)sender {
    
}


- (IBAction)phoneLogin:(id)sender {
    SMSViewController *vc = [[SMSViewController alloc]init];
    [self.navigationController pushViewController:vc animated:YES];
}

- (IBAction)showProtocol:(id)sender {
    H5ViewController *vc = [[H5ViewController alloc]init];
    vc.title = @"用户协议";
    [self.navigationController pushViewController:vc animated:YES];
}

- (IBAction)showPrivacy:(id)sender {
    H5ViewController *vc = [[H5ViewController alloc]init];
    vc.title = @"隐私政策";
    [self.navigationController pushViewController:vc animated:YES];
}
 
- (IBAction)carrier:(id)sender {
    H5ViewController *vc = [[H5ViewController alloc]init];
    vc.title = @"运营商条款";
    [self.navigationController pushViewController:vc animated:YES];
}

- (IBAction)wxLogin:(id)sender {
    
    [WXApi registerApp:@"wx3521538652c94aa3"];
     
    SendAuthReq *auth = [[SendAuthReq alloc]init];
    auth.scope = @"snsapi_userinfo";
    auth.state = @"state";
    [WXApi sendAuthReq:auth viewController:self delegate:self];
}

- (IBAction)tourLogin:(id)sender {
    [Toast showWithText:@"123" inView:self.view];
}

- (IBAction)dismissVC:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}


- (void)onResp:(NSNotification *)noti{
    SendAuthResp *resp = noti.object;
    NSString *code = resp.code;
    if (!code || !code.length) {
        return;
    }
   
    [OkHttp GET:@"wx_login" parameters:@{@"code":code} success:^(id json) {
          
        if (![json[@"error"] boolValue]) {
            NSDictionary *user = json[@"data"];
            
            NSString *path = [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0] stringByAppendingPathComponent:@"User.archive"];
            [NSKeyedArchiver archiveRootObject:user toFile:path];
             
            [self dismissVC:nil];
        }
        
    } failure:^(NSError * _Nonnull error) {
    }];
}
  

@end
