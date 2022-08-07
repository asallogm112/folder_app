//
//  H5ViewController.m
//  Nearby
//
//  Created by chen on 2020/3/19.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "H5ViewController.h"
#import <WebKit/WebKit.h>

@interface H5ViewController ()
@property (weak, nonatomic) IBOutlet WKWebView *webview;
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *indicator;

@end

@implementation H5ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.webview loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:self.url]]];
    
    self.title_label.text = self.title;
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
