//
//  MomentPageController.m
//  Folder
//
//  Created by chen on 2021/3/25.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "MomentPageController.h"

@interface MomentPageController ()

@end

@implementation MomentPageController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
