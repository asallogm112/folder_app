//
//  EditDescribeCell.h
//  Folder
//
//  Created by chen on 2020/4/28.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface EditDescribeCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UITextField *title_field;
@property (weak, nonatomic) IBOutlet UITextView *describe_field; 
@property (weak, nonatomic) IBOutlet UIButton *delete_btn;

@end

NS_ASSUME_NONNULL_END
