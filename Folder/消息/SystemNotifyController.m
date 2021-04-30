//
//  SystemNotifyController.m
//  Folder
//
//  Created by chen on 2021/4/30.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "SystemNotifyController.h"

@interface SystemNotifyController ()

@end

@implementation SystemNotifyController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}


- (IBAction)popVC:(id)sender {
    [self.navigationController popToRootViewControllerAnimated:YES];
}

@end
