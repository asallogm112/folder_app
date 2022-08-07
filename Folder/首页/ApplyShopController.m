//
//  ApplyShopController.m
//  Folder
//
//  Created by chen on 2022/7/12.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ApplyShopController.h"
#import "ShopLocationCell_Auto.h"
#import "OkHttp.h"
#import "UserEntity.h"
#import "ApplyShopPhoneCell.h"

@interface ApplyShopController ()<UITableViewDataSource, UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UIButton *apply_btn;

@property (nonatomic, strong) NSMutableDictionary *params_dic;

@end

@implementation ApplyShopController

- (void)viewDidLoad {
    [super viewDidLoad];
        
    [self.tableview registerNib:[UINib nibWithNibName:@"ShopLocationCell_Auto" bundle:nil] forCellReuseIdentifier:@"ShopLocationCell_Auto"];
    [self.tableview registerNib:[UINib nibWithNibName:@"ApplyShopPhoneCell" bundle:nil] forCellReuseIdentifier:@"ApplyShopPhoneCell"];

    if (UserEntity.sharedUser) {
        [self.params_dic setValue:UserEntity.sharedUser.phone forKey:@"phone"];
    }
    [self.params_dic addObserver:self forKeyPath:@"phone" options:(NSKeyValueObservingOptionNew) context:nil];
    [self.params_dic addObserver:self forKeyPath:@"area" options:(NSKeyValueObservingOptionNew) context:nil];
    [self.params_dic addObserver:self forKeyPath:@"address" options:(NSKeyValueObservingOptionNew) context:nil];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    return 2;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == 0) {
        
        ApplyShopPhoneCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ApplyShopPhoneCell"];
        
        cell.params_dic = self.params_dic;
        
        return cell;
    }else{
        
        ShopLocationCell_Auto *cell = [tableView dequeueReusableCellWithIdentifier:@"ShopLocationCell_Auto"];
        
        cell.params_dic = self.params_dic;
        
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [self.view endEditing:YES];
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context{
    
    NSString *phone = self.params_dic[@"phone"];
    NSString *province = self.params_dic[@"province"];
    NSString *city = self.params_dic[@"city"];
    NSString *area = self.params_dic[@"area"];
    NSString *address = self.params_dic[@"address"];

    if (phone.length >= 11 && province.length && city.length
        && area.length && address.length) {
        self.apply_btn.userInteractionEnabled = YES;
        [self.apply_btn setBackgroundColor:[UIColor colorWithRed:57/255.0 green:129/255.0 blue:136/255.0 alpha:1]];
    }else{
        self.apply_btn.userInteractionEnabled = NO;
        [self.apply_btn setBackgroundColor:[UIColor colorWithRed:210/255.0 green:210/255.0 blue:210/255.0 alpha:1]];
    }
}

- (IBAction)doApply:(id)sender {
    
    NSMutableDictionary *params = self.params_dic;
    
    [OkHttp GET:@"shop/submit_apply_shop" parameters:params success:^(id  _Nonnull json) {
        
    } failure:^(NSError * _Nonnull error) {

    }];
}

-(NSMutableDictionary *)params_dic{
    if (_params_dic == nil) {
        _params_dic = [NSMutableDictionary new];
    }
    return _params_dic;
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)dealloc{
    [self.params_dic removeObserver:self forKeyPath:@"address"];
    [self.params_dic removeObserver:self forKeyPath:@"phone"];
    [self.params_dic removeObserver:self forKeyPath:@"area"];
}
@end
