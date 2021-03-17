//
//  ShopCategoryCell.h
//  Folder
//
//  Created by chen on 2021/1/12.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ShopCategoryCell : UICollectionViewCell

@property (nonatomic, strong) NSArray *dataSource;
@property (nonatomic, weak) id<UICollectionViewDelegate> delegate;
@property (weak, nonatomic) IBOutlet UIButton *pull_btn;

@end

NS_ASSUME_NONNULL_END
