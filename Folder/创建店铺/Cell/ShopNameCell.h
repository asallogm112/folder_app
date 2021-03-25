//
//  ShopNameCell.h
//  Folder
//
//  Created by chen on 2020/3/30.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ShopNameCell : UICollectionViewCell

@property (weak, nonatomic) IBOutlet UILabel *title_label; 

@property (nonatomic, strong) NSArray *dataSource;
@property (nonatomic, strong) id<UICollectionViewDelegate> delegate;

@property (weak, nonatomic) IBOutlet UIButton *follow_btn;
@property (weak, nonatomic) IBOutlet UIButton *msg_btn;
@property (weak, nonatomic) IBOutlet UIButton *moments_btn;

@end

NS_ASSUME_NONNULL_END
