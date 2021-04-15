//
//  MeViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MeViewController.h"

#import "MeHeaderCell.h"
#import "MeImageTextCell.h"

@interface MeViewController ()<UITableViewDataSource,UITableViewDelegate>
    
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@end

@implementation MeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
     
    
//    @"https://realsee.com/lianjia/vdrj5DR6qdXDq8Oe/kRmPjrQJyQoAIAIMhATnO6DHDJ9xnKB7/?isnewimsdk=100"; //gallery
//    vr = @"https://vr.realsee.cn/vr/K8xbMyPd8b73A62d/k8GnqRzSOhBx9rYyEyy2saF4yAlZfbLV/"; //door
    
    [self.tableview registerNib:[UINib nibWithNibName:@"MeHeaderCell" bundle:nil] forCellReuseIdentifier:@"MeHeaderCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MeImageTextCell" bundle:nil] forCellReuseIdentifier:@"MeImageTextCell"];

}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0.1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 3;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (section == 1) {
        return 2;
    }
    return 1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        MeHeaderCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MeHeaderCell"];
        
        return cell;
        
    }else if (indexPath.section == 1) {
        
        MeImageTextCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MeImageTextCell"];
        
        return cell;
        
    }else if (indexPath.section == 2) {
        
        MeImageTextCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MeImageTextCell"];
        
        return cell;
    }
    
    return nil;
}

@end
