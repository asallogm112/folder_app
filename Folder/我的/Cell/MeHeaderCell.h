//
//  MeHeaderCell.h
//  Folder
//
//  Created by chen on 2021/4/15.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MeHeaderCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIButton *btn_1;
@property (weak, nonatomic) IBOutlet UIButton *btn_2;
@property (weak, nonatomic) IBOutlet UIButton *btn_3;

-(void)fill_view:(NSDictionary *)dic;

@end

NS_ASSUME_NONNULL_END
