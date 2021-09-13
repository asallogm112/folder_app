//
//  AddSkuPriceController.h
//  Folder
//
//  Created by chen on 2021/1/14.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddSkuPriceController : UIViewController

@property (nonatomic, strong) void(^callbackBlock)(NSMutableArray *sku_spec_array,NSMutableDictionary *sku_item_array_dic,NSMutableDictionary *sku_item_price_dic);

@property (nonatomic, strong) NSMutableArray *sku_spec_array;
@property (nonatomic, strong) NSMutableDictionary *sku_item_array_dic;

@end

NS_ASSUME_NONNULL_END
