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

-(void)fill_view:(NSDictionary *)model{

    self.title_label.text = model[@"title"];
    
    [self.cover_image sd_setImageWithURL:[NSURL URLWithString:model[@"cover_url"]]];
    self.price_label.text = [NSString stringWithFormat:@"%@",model[@"price"]];
     
    //置顶 - 推荐 - 招牌 - 特色 - 主推 - 性价比 - 打折 - 优惠 - 精选 - 特价 - 团购 - 超值 - 优惠...
    if ([model[@"sticky_on_top"] boolValue]) {
        self.sticky_on_top.hidden = NO;
        self.sticker_label.hidden = NO;
        if (model[@"sticker_label"]) {
            self.sticker_label.text = model[@"sticker_label"];
        }
    }else{
        self.sticky_on_top.hidden = YES;
        self.sticker_label.hidden = YES;
    }
    
    if (model[@"index"]) {
        NSString *text = [NSString stringWithFormat:@"%@",model[@"index"]];
        
        self.index_label.titleLabel.text = text;
        [self.index_label setTitle:text forState:UIControlStateNormal];
        self.index_label.hidden = NO;
    }else{
        self.index_label.hidden = YES;
    }
}

@end
