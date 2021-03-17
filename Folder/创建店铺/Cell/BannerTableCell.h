//
//  BannerTableCell.h
//  Folder
//
//  Created by chen on 2020/4/23.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BannerTableCell : UITableViewCell

@property (nonatomic, strong) NSArray *dataSource;
@property (nonatomic, strong) id<UICollectionViewDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
