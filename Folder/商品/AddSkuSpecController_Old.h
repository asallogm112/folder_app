//
//  AddSkuSpecController_Old.h
//  Folder
//
//  Created by chen on 2021/1/14.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddSkuSpecController_Old : UIViewController

@property (nonatomic, strong) void(^completion)(NSMutableArray *sku_section_array,
                                                NSMutableDictionary *sku_item_price_dic);

@property (nonatomic, strong) NSMutableArray *sku_section_array;

@end

NS_ASSUME_NONNULL_END
