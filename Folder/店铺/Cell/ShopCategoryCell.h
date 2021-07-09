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
@property (nonatomic, assign) NSInteger selectIndex;
@property (weak, nonatomic) IBOutlet UIButton *pull_btn;
@property (nonatomic, weak) id<UICollectionViewDelegate> delegate; //for didSelectItemAtIndexPath
@property (assign, nonatomic) UICollectionViewScrollDirection scrollDirection;

@end

NS_ASSUME_NONNULL_END
