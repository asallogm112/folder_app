//
//  DetailNamePriceCell.h
//  Folder
//
//  Created by chen on 2020/4/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DetailNamePriceCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *price_label;
@property (weak, nonatomic) IBOutlet UILabel *original_label;

-(void)fill_view:(NSDictionary *)dic;

@end

NS_ASSUME_NONNULL_END
