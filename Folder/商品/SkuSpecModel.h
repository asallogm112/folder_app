//
//  SkuSpecModel.h
//  Folder
//
//  Created by chen on 2021/1/15.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface SkuSpecModel : NSObject

@property (nonatomic, strong) NSString *title;
@property (nonatomic, strong) NSString *is_sku_section; // is 颜色 or 尺码 ,
@property (nonatomic, assign) NSInteger sort_weight; //两个spec, 属于哪个index ,  3个 spec必须

@property (nonatomic, strong) NSString *belong_to; //颜色 or 尺码 , item 必须
@property (nonatomic, strong) NSString *image_url; //black的图片 ,  可选

@end

@interface SkuPriceModel : NSObject
 
@property (nonatomic, strong) NSString *price;
@property (nonatomic, strong) NSString *stock;
@property (nonatomic, strong) NSString *sku_combine; //黑色+41:198,黑色+42:198,白色+41:208,白色+42:208

@end

NS_ASSUME_NONNULL_END
