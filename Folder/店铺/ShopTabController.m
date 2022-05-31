//
//  ShopTabController.m
//  Folder
//
//  Created by chen on 2022/1/17.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopTabController.h"
#import "ShopViewController.h"
#import "Utils.h"
#import "ShopGoodsController.h"


@interface ShopTabController ()

@end

@implementation ShopTabController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    UIColor *theme_color = [Utils hexColor:@"0x222222"];
    self.tabBar.backgroundColor = theme_color;
        
    self.tabBar.tintColor = [UIColor redColor];
    self.tabBar.unselectedItemTintColor = [UIColor whiteColor];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    if (self.viewControllers.count == 0) {
        
        ShopViewController *vc1 = [[ShopViewController alloc]init];
        
        vc1.shop_id = self.shop_id;
        
        vc1.tabBarItem.title = @"主页";
        [vc1.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -15)];

        
        ShopGoodsController *vc2 = [[ShopGoodsController alloc]init];
        
        vc2.shop_id = self.shop_id;
        
        vc2.tabBarItem.title = @"商品";
        
        [vc2.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -15)];

        
        self.viewControllers = @[vc1,vc2];
    }
}



@end
