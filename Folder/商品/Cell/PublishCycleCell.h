//
//  PublishCycleCell.h
//  Folder
//
//  Created by chen on 2021/1/21.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PublishCycleCell : UITableViewCell

@property (nonatomic, strong) NSMutableArray *dataSource;

@property (weak, nonatomic) IBOutlet UILabel *title_label;

@property (nonatomic, weak) id<UICollectionViewDelegate> delegate;

@property (nonatomic, assign) NSInteger numberOfItems;

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview; //set tag to differ

@end

NS_ASSUME_NONNULL_END
