//
//  ReportViewController.m
//  Folder
//
//  Created by chen on 2020/12/31.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ReportViewController.h"
#import "ReportInputCell.h"
#import "ReportMediaCell.h"


@interface ReportViewController ()<UITableViewDataSource,UITableViewDelegate>
@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UILabel *title_label;

@end

@implementation ReportViewController

- (void)viewDidLoad {
    [super viewDidLoad]; 
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 3;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return 1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
    }else if (indexPath.section == 1){
        
    }else{
        
    }
    return nil;
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
