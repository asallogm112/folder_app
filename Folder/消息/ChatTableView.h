//
//  ChatTableView.h
//  Nearby
//
//  Created by chen on 2020/3/5.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ChatTableView : UITableView

@property (nonatomic,copy) void(^refreshHandler)(void);

-(void)enableRefreshing;
-(void)disableRefreshing;

@end

NS_ASSUME_NONNULL_END
