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

@property (nonatomic, copy) void(^refreshBlock)(void);
@property (nonatomic, copy) void(^loadMoreBlock)(void);

-(void)beginRefreshing;
-(void)endRefreshing;
-(void)endLoadingMore;

-(void)showNoMoreData;
-(void)showError;

-(void)contentOffsetDidChange; //tableview didscroll

@end

NS_ASSUME_NONNULL_END
