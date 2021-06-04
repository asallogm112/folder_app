//
//  GoodsCollectionCell.m
//  Folder
//
//  Created by chen on 2021/5/19.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "GoodsCollectionCell.h"
#import <SDWebImage.h>

@interface GoodsCollectionCell ()
@property (weak, nonatomic) IBOutlet UIImageView *cover_image;
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *price_label;

@end

@implementation GoodsCollectionCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)fill_view:(NSDictionary *)dic{
    
    [self.cover_image sd_setImageWithURL:[NSURL URLWithString:dic[@"cover_url"]]];
    
    self.name_label.text = dic[@"goods_title"];
    self.price_label.text = [NSString stringWithFormat:@"¥%@",dic[@"add_price"]];
}

@end
