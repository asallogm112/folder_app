//
//  CategoryGoodsCell.m
//  Folder
//
//  Created by chen on 2021/1/18.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "CategoryGoodsCell.h"
#import <SDWebImage.h>

@interface CategoryGoodsCell ()
    
@property (weak, nonatomic) IBOutlet UIImageView *cover_image;
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *price_label;

@end

@implementation CategoryGoodsCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.layer.borderWidth = 0.7;
    self.layer.borderColor = [UIColor colorNamed:@"line_234_222"].CGColor;
}

-(void)fill_view:(NSDictionary *)model{

    self.title_label.text = model[@"title"];
    self.price_label.text = [NSString stringWithFormat:@"%@",model[@"price"]];
    NSDictionary *cover_dic = model[@"cover_image"];
    [self.cover_image sd_setImageWithURL:[NSURL URLWithString:cover_dic[@"image_url_small"]]];
}

@end
