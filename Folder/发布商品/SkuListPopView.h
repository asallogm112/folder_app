//
//  SkuListPopView.h
//  Folder
//
//  Created by chen on 2021/1/25.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SkuListPopView : UIView


@property (nonatomic, strong) NSDictionary *goods_dic;

-(void)showAnimated;

@end

NS_ASSUME_NONNULL_END
