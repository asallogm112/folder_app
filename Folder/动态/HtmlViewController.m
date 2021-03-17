//
//  HtmlViewController.m
//  Folder
//
//  Created by chen on 2020/8/25.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "HtmlViewController.h"
#import <WebKit/WebKit.h>
#import <AVKit/AVKit.h>
#import "WebViewCache.h"

@interface WeakDelegate : NSObject<WKScriptMessageHandler>
@end

@interface HtmlViewController ()

@property (weak, nonatomic) IBOutlet WKWebView *web_view;

@end

@implementation HtmlViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
//    [WebViewCache registerClass:[WebViewCache class]];
    [self.web_view loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:@"http://localhost:5501/"]]];
}
 

- (IBAction)popVC:(id)sender {
    
    [WebViewCache unregisterClass:[WebViewCache class]];
    
    [self.navigationController popViewControllerAnimated:YES];
} 

@end
