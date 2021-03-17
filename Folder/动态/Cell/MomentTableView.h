//
//  MomentTableView.h
//  Nearby
//
//  Created by chen on 2020/3/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
 
@interface MomentTableView : UITableView

-(void)refreshData;

-(void)endRefresh;

-(void)loadMoreData;

-(void)endLoadMore;

-(void)noMoreData;

-(void)noData;

-(void)error;

@end

NS_ASSUME_NONNULL_END
