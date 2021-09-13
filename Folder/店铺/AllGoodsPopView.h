//
//  AllGoodsPopView.h
//  Folder
//
//  Created by chen on 2021/1/18.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AllGoodsPopView : UIView

@property (nonatomic, strong) NSString *category_id;
@property (nonatomic, strong) NSArray *all_goods_list;

@property (nonatomic, copy) void (^callbackBlock) (void);

-(void)showAnimated;
@end

NS_ASSUME_NONNULL_END
