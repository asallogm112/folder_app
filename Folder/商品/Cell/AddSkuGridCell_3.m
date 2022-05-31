//
//  AddSkuGridCell_3.m
//  Folder
//
//  Created by chen on 2021/1/18.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "AddSkuGridCell_3.h"

@implementation AddSkuGridCell_3

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    
    NSString *white = self.label_1.text;
    NSString *key = [NSString stringWithFormat:@"%@",white];
    NSMutableDictionary *model = self.sku_item_price_dic[key];
    
    if (model) {
        model[@"price"] = self.input_1.text;
        model[@"stock"] = self.input_2.text;
    }else{
        NSMutableDictionary *model = [NSMutableDictionary new];
        model[@"price"] = self.input_1.text;
        model[@"stock"] = self.input_2.text;
        [self.sku_item_price_dic addEntriesFromDictionary:@{key:model}];
    }
}

@end
