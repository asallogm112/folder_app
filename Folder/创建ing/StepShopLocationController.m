//
//  StepShopLocationController.m
//  Folder
//
//  Created by chen on 2022/4/18.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "StepShopLocationController.h"
#import "ShopLocationCell_Auto.h"
#import <CoreLocation/CoreLocation.h>
#import "Toast.h"
#import "CityAreaPopView.h"
#import "OkHttp.h"
#import <BaiduMapAPI_Map/BMKMapView.h>
#import <BMKLocationKit/BMKLocationManager.h>
#import "OkHttp.h"


@interface StepShopLocationController ()<UITableViewDataSource, UITableViewDelegate>
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSMutableDictionary *params_dic;

@end

@implementation StepShopLocationController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"ShopLocationCell_Auto" bundle:nil] forCellReuseIdentifier:@"ShopLocationCell_Auto"];
}

-(void)setShop_dic:(NSDictionary *)shop_dic{
    _shop_dic = shop_dic;
    self.params_dic = [NSMutableDictionary new];
    
    [self.params_dic setValue:shop_dic[@"shop_id"] forKey:@"shop_id"];

    [self.params_dic setValue:shop_dic[@"province"] forKey:@"province"];
    [self.params_dic setValue:shop_dic[@"city"] forKey:@"city"];
    [self.params_dic setValue:shop_dic[@"area"] forKey:@"area"];
    [self.params_dic setValue:shop_dic[@"address"] forKey:@"address"];
    
    [self.params_dic setValue:shop_dic[@"latitude"] forKey:@"latitude"];
    [self.params_dic setValue:shop_dic[@"longitude"] forKey:@"longitude"];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return 1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ShopLocationCell_Auto *cell = [tableView dequeueReusableCellWithIdentifier:@"ShopLocationCell_Auto"];
    
    cell.params_dic = self.params_dic;
    
    return cell;
}


-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

- (IBAction)doApply:(id)sender {
    
    [self.view endEditing:YES];
    
    [OkHttp GET:@"shop/update_shop_info" parameters:_params_dic success:^(id  _Nonnull json) {
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
