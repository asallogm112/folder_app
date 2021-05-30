//
//  ReportInputCell.h
//  Folder
//
//  Created by chen on 2021/5/23.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ReportInputCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UITextView *text_view;
@property (weak, nonatomic) IBOutlet UITextField *phone_field;

@end

NS_ASSUME_NONNULL_END
