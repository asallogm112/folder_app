//
//  GoodsInfoPopView.h
//  Folder
//
//  Created by chen on 2021/2/26.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GoodsInfoPopView : UIView

@property(nonatomic, strong) NSDictionary *goods_dic;

-(void)safeAreaInsetsDidChange:(UIEdgeInsets)safeAreaInsets;

@end

NS_ASSUME_NONNULL_END
