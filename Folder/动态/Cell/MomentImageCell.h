//
//  MomentImageCell.h
//  Nearby
//
//  Created by chen on 2020/3/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MomentImageCell : UITableViewCell
 
@property (weak, nonatomic) IBOutlet UIButton *avatar_btn;
@property (weak, nonatomic) IBOutlet UIButton *location_btn;
@property (weak, nonatomic) IBOutlet UIButton *comment_btn;
@property (weak, nonatomic) IBOutlet UIButton *like_btn;

-(void)fill_view:(NSMutableDictionary *)dic;

@end

NS_ASSUME_NONNULL_END
