//
//  AddSkuGridCell_4.m
//  Folder
//
//  Created by chen on 2021/1/15.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "AddSkuGridCell_4.h"
#import "SkuSpecModel.h"

@interface AddSkuGridCell_4 ()<UITextFieldDelegate>

@end
@implementation AddSkuGridCell_4

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    
    NSString *white = self.label_1.text;
    NSString *xl = self.label_2.text;
    NSString *key = [NSString stringWithFormat:@"%@+%@",white,xl];
    SkuPriceModel *model = self.sku_item_price_dic[key];
    
    if (model) {
        model.price = self.input_1.text;
        model.stock = self.input_2.text;
        model.sku_combine = key;
    }else{
        SkuPriceModel *model = [SkuPriceModel new];
        model.price = self.input_1.text;
        model.stock = self.input_2.text;
        model.sku_combine = key;
        [self.sku_item_price_dic addEntriesFromDictionary:@{key:model}];
    }
}

-(void)fill_view:(NSArray *)sku_spec_array sku_item_array_dic:(NSDictionary *)sku_item_array_dic{
    
     
}
@end
