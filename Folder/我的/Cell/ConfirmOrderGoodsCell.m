//
//  ConfirmOrderGoodsCell.m
//  Folder
//
//  Created by chen on 2021/5/2.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "ConfirmOrderGoodsCell.h"
#import <SDWebImage.h>
#import "HttpClient.h"
#import "SkuListPopView.h"
#import "ImagePreview.h"

@interface ConfirmOrderGoodsCell () <UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UIImageView *cover_image;
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UIButton *sku_btn;
@property (weak, nonatomic) IBOutlet UIView *sku_view;
@property (weak, nonatomic) IBOutlet UILabel *price_label;
@property (weak, nonatomic) IBOutlet UILabel *count_label;


@property (strong, nonatomic) NSDictionary *cart_dic;
@end

@implementation ConfirmOrderGoodsCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)fill_view:(NSDictionary *)dic{
    
    _cart_dic = dic;
    
    NSDictionary *goods_dic = _cart_dic[@"goods"];
    
    self.name_label.text = goods_dic[@"title"];
    [self.cover_image sd_setImageWithURL:[NSURL URLWithString:goods_dic[@"cover_url"]]]; 
    
    self.count_label.text = [NSString stringWithFormat:@"x%@",_cart_dic[@"count"]];
    
    self.price_label.text = [NSString stringWithFormat:@"¥%@",_cart_dic[@"add_price"]];
    
    if (_cart_dic[@"sku_combine"]) {
        [self.sku_btn setTitle:_cart_dic[@"sku_combine"] forState:(UIControlStateNormal)];
    }else{
        self.sku_btn.hidden = YES;
    }
}

- (IBAction)previewCoverImage:(UIButton *)sender {
    
    UIViewController *vc =  UIApplication.sharedApplication.keyWindow.rootViewController;
    CGRect originalAnimationFrame = [self convertRect:sender.frame toView:vc.view];
    
    NSDictionary *goods_dic = _cart_dic[@"goods"];
    NSString *cover_url = goods_dic[@"cover_url"];
    
    NSMutableDictionary *image = @{}.mutableCopy;
    [image setValue:cover_url forKey:@"image_url_large"];
    
    [ImagePreview showImageDicArray:@[image] originalAnimationFrame:originalAnimationFrame index:0];
}

@end
