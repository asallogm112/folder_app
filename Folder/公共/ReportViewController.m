//
//  ReportViewController.m
//  Folder
//
//  Created by chen on 2020/12/31.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ReportViewController.h"

@interface ReportViewController ()<UITableViewDataSource,UITableViewDelegate>

@end

@implementation ReportViewController

- (void)viewDidLoad {
    [super viewDidLoad]; 
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return 1;
}
 
- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
