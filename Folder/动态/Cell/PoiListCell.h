//
//  PoiListCell.h
//  Folder
//
//  Created by chen on 2020/4/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PoiListCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *title_label;

@property (weak, nonatomic) IBOutlet UILabel *address_label;

@end

NS_ASSUME_NONNULL_END
