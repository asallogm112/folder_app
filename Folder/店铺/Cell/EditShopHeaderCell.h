//
//  EditShopHeaderCell.h
//  Folder
//
//  Created by chen on 2021/1/7.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface EditShopHeaderCell : UITableViewCell

@property (nonatomic, strong) NSArray *dataSource;
@property (nonatomic, weak) id<UICollectionViewDelegate> delegate;
@property (weak, nonatomic) IBOutlet UILabel *total_label;

@end

NS_ASSUME_NONNULL_END
