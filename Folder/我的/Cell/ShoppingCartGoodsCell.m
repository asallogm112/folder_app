//
//  ShoppingCartGoodsCell.m
//  Folder
//
//  Created by chen on 2021/4/25.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "ShoppingCartGoodsCell.h"
#import <SDWebImage.h>
#import "OkHttp.h"
#import "SkuListPopView.h"
#import "ImagePreview.h"

@interface ShoppingCartGoodsCell ()<UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UIImageView *cover_image;
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UIButton *sku_btn;
@property (weak, nonatomic) IBOutlet UIView *sku_view;
@property (weak, nonatomic) IBOutlet UILabel *price_label;

@property (weak, nonatomic) IBOutlet UIButton *plus_btn;
@property (weak, nonatomic) IBOutlet UIButton *minus_btn;
@property (weak, nonatomic) IBOutlet UITextField *count_field;

@property (strong, nonatomic) NSDictionary *cart_dic;
@end

@implementation ShoppingCartGoodsCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)fill_view:(NSDictionary *)dic{
    
    _cart_dic = dic;
    
    NSDictionary *goods_dic = _cart_dic[@"goods"];
    
    self.name_label.text = goods_dic[@"title"];
    [self.cover_image sd_setImageWithURL:[NSURL URLWithString:goods_dic[@"cover_url"]]];
    
    self.count_field.text = [NSString stringWithFormat:@"%@",_cart_dic[@"count"]];
    
    self.price_label.text = [NSString stringWithFormat:@"¥%@",_cart_dic[@"add_price"]];
    
    if (_cart_dic[@"sku_combine"]) {
        [self.sku_btn setTitle:_cart_dic[@"sku_combine"] forState:(UIControlStateNormal)];
    }else{
        self.sku_btn.hidden = YES;
    }
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    NSString *count = textField.text;
    
    if (count <= 0 || [count intValue] == [_cart_dic[@"count"] intValue]) {
        textField.text = [NSString stringWithFormat:@"%@",_cart_dic[@"count"]];
        return;
    }
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:self.count_field.text forKey:@"count"];
    
    [self update_cart:params];
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    
    [textField resignFirstResponder];
    return YES;
}

- (IBAction)plus_count:(id)sender {
    int count = [_cart_dic[@"count"] intValue];
    count ++;
    self.count_field.text = [NSString stringWithFormat:@"%d",count];
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:self.count_field.text forKey:@"count"];
    
    [self update_cart:params];
}

- (IBAction)minus_count:(id)sender {
    int count = [_cart_dic[@"count"] intValue];
    count --;
    if (count <= 0 ) {
        count = 1;
    }
    self.count_field.text = [NSString stringWithFormat:@"%d",count];
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:self.count_field.text forKey:@"count"];
    
    [self update_cart:params];
}

-(void)update_cart:(NSDictionary *)params{
    
    NSMutableDictionary *parameters = params.mutableCopy;
    
    [parameters setValue:_cart_dic[@"cart_id"] forKey:@"cart_id"];
    
    //更新 count, sku_combine, add_price,
    [OkHttp POST:@"cart/update_cart" parameters:parameters success:^(id  _Nonnull json) {
        
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

- (IBAction)change_sku:(id)sender {
    SkuListPopView *view = [[UINib nibWithNibName:@"SkuListPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    
    view.goods_dic = _cart_dic[@"goods"];
    view.selected_sku_combine = _cart_dic[@"sku_combine"];
    view.confirmBlock = ^(NSDictionary * _Nonnull params) {
        
        [self update_cart:params];
    };
    
    [view showAnimated];
}

- (IBAction)previewCoverImage:(UIButton *)sender {
    
    UIViewController *vc =  UIApplication.sharedApplication.keyWindow.rootViewController;
    CGRect originalAnimationFrame = [self convertRect:sender.frame toView:vc.view];
    
    NSDictionary *goods_dic = _cart_dic[@"goods"];
    NSString *cover_url = goods_dic[@"cover_url"];
    
    NSMutableDictionary *image = @{}.mutableCopy;
    [image setValue:cover_url forKey:@"image_url_large"];
    
    [ImagePreview showWithArray:@[image] originalAnimationFrame:originalAnimationFrame index:0];
}

@end
