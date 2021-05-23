//
//  OrderSectionFooterView.m
//  Folder
//
//  Created by chen on 2021/5/12.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "OrderSectionFooterView.h"
#import "Utils.h"

@interface OrderSectionFooterView ()
@property (weak, nonatomic) IBOutlet UILabel *total_label;

@end

@implementation OrderSectionFooterView

-(void)fill_view:(NSDictionary *)dic{
    
    self.btn_1.hidden = YES;
    self.btn_2.hidden = YES;
    self.btn_3.hidden = YES;
    
    self.total_label.text = [NSString stringWithFormat:@"¥%@",dic[@"total_amount"]];
    
    NSArray *btn_list = dic[@"btn_list"];
    int index = 0;
    
    for (NSDictionary *btn_dic in btn_list) {
        
        if (index == 0) {
            [self update_btn:self.btn_1 style:btn_dic];
        }else if (index == 1) {
            [self update_btn:self.btn_2 style:btn_dic];
        }else if (index == 2) {
            [self update_btn:self.btn_3 style:btn_dic];
        }
        index ++;
    }
}

-(void)update_btn:(UIButton *)btn style:(NSDictionary *)btn_dic{
    
    btn.hidden = NO;
    
    btn.titleLabel.text = btn_dic[@"text"];
    [btn setTitle:btn_dic[@"text"] forState:(UIControlStateNormal)];
    
    UIColor *text_color = [Utils hexColor:btn_dic[@"text_color"]];
    UIColor *border_color = [Utils hexColor:btn_dic[@"border_color"]];
    UIColor *bg_color = [Utils hexColor:btn_dic[@"bg_color"]];
    
    if (text_color) {
        [btn setTitleColor:text_color forState:(UIControlStateNormal)];
    }
    if (border_color) {
        [btn.layer setBorderColor:border_color.CGColor];
    }
    if (bg_color) {
        [btn setBackgroundColor:bg_color];
    }
}

-(void)prepareForReuse{
    [super prepareForReuse];
}
@end
