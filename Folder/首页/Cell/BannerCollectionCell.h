//
//  BannerCollectionCell.h
//  Nearby
//
//  Created by chen on 2020/3/19.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BannerCollectionCell : UICollectionViewCell
 
@property (nonatomic, strong) NSArray *dataSource;
@property (nonatomic, weak) id<UICollectionViewDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
