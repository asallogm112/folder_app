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

@property (nonatomic, strong) NSString *goods_id;
@property (nonatomic, strong) NSArray *sku_section_array;
@property (nonatomic, strong) NSArray *sku_price_array;
@end

NS_ASSUME_NONNULL_END
