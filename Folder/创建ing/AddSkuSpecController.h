//
//  AddSkuSpecController.h
//  Folder
//
//  Created by chen on 2022/4/30.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddSkuSpecController : UIViewController

@property (nonatomic, strong) NSString *goods_id;
@property (nonatomic, strong) NSMutableArray *sku_section_array;
@property (nonatomic, strong) NSArray *sku_price_array;
@end

NS_ASSUME_NONNULL_END
