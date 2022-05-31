//
//  ShopHeaderView.m
//  Folder
//
//  Created by chen on 2022/5/8.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopHeaderView.h"
#import "ShopMenuController.h"

@interface ShopHeaderView ()

@property (weak, nonatomic) IBOutlet UIView *corner_view;
@property (weak, nonatomic) IBOutlet UIView *category_view;

@end

@implementation ShopHeaderView

- (void)awakeFromNib {
    [super awakeFromNib];
    
}

-(void)setShop_dic:(NSDictionary *)shop_dic{
    _shop_dic = shop_dic;
    
    NSArray *category_list = _shop_dic[@"category_list"];
    if (category_list.count < 2) {
        self.category_view.hidden = YES;
    }
}

- (IBAction)to_shop_category:(id)sender {
    
    UINavigationController *root = (id) UIApplication.sharedApplication.keyWindow.rootViewController;
    UIViewController *navi = root.visibleViewController;
    
    ShopMenuController *vc = [[ShopMenuController alloc]init];
    vc.shop_id = _shop_dic[@"shop_id"];
    [navi.navigationController pushViewController:vc animated:YES];
}


-(void)layoutSubviews{
    [super layoutSubviews];
    
    if (self.corner_view.layer.mask == nil) {
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:self.corner_view.frame byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight cornerRadii:CGSizeMake(20, 0)];
        
        CAShapeLayer *layer = [CAShapeLayer layer];
        
        layer.path = path.CGPath;
        [self.corner_view.layer setMask:layer];
    }
}

@end
