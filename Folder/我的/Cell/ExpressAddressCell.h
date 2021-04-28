//
//  ExpressAddressCell.h
//  Folder
//
//  Created by chen on 2021/4/22.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ExpressAddressCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIButton *edit_btn;

-(void)fill_view:(NSDictionary *)dic;

@end

NS_ASSUME_NONNULL_END
