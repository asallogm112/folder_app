//
//  ShopGoodsCell.m
//  Folder
//
//  Created by chen on 2020/3/30.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ShopGoodsCell.h"
#import <SDWebImage.h>

@interface ShopGoodsCell ()

@property (weak, nonatomic) IBOutlet UIImageView *sticky_on_top;
@property (weak, nonatomic) IBOutlet UILabel *sticker_label;

@property (weak, nonatomic) IBOutlet UIImageView *cover_image;
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *price_label;
@property (weak, nonatomic) IBOutlet UILabel *original_label;
@property (weak, nonatomic) IBOutlet UIButton *index_label;

@property (weak, nonatomic) IBOutlet UIView *border_view;
@end

@implementation ShopGoodsCell

- (void)awakeFromNib {
    [super awakeFromNib];
 
    self.border_view.layer.borderColor = [UIColor groupTableViewBackgroundColor].CGColor;
    
    self.index_label.backgroundColor = [[UIColor redColor] colorWithAlphaComponent:0.85];
}

-(void)fill_view:(NSDictionary *)dic{

    NSDictionary *goods_dic = dic;
    if (dic[@"goods"]) {
        goods_dic = dic[@"goods"];
    }
    
    NSDictionary *cover_dic = goods_dic[@"cover_image"];
    [self.cover_image sd_setImageWithURL:[NSURL URLWithString:cover_dic[@"image_url_small"]]];
    
    self.title_label.text = goods_dic[@"title"];
    self.price_label.text = [NSString stringWithFormat:@"%@",goods_dic[@"price"]];
     
    //置顶 - 推荐 - 招牌 - 特色 - 主推 - 性价比 - 打折 - 优惠 - 精选 - 特价 - 团购 - 超值 - 优惠...
    if ([goods_dic[@"sticky_on_top"] boolValue]) {
        self.sticky_on_top.hidden = NO;
        self.sticker_label.hidden = NO;
        if (goods_dic[@"sticker_label"]) {
            self.sticker_label.text = goods_dic[@"sticker_label"];
        }
    }else{
        self.sticky_on_top.hidden = YES;
        self.sticker_label.hidden = YES;
    }
    
    if ([goods_dic[@"index"] intValue] > 0) {
        NSString *text = [NSString stringWithFormat:@"%@",goods_dic[@"index"]];
        
        self.index_label.titleLabel.text = text;
        [self.index_label setTitle:text forState:UIControlStateNormal];
        self.index_label.hidden = NO;
    }else{
        self.index_label.hidden = YES;
    }
}

@end
