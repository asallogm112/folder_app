//
//  MyOrderListController.m
//  Folder
//
//  Created by chen on 2021/4/22.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "MyOrderListController.h"

@interface MyOrderListController ()
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSMutableArray *dataArray;
@end

@implementation MyOrderListController

- (void)viewDidLoad {
    [super viewDidLoad];
    
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
