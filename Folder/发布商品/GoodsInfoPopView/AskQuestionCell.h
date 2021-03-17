//
//  AskQuestionCell.h
//  Folder
//
//  Created by chen on 2021/3/10.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AskQuestionCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *question_label;
@property (weak, nonatomic) IBOutlet UILabel *answer_label;
@property (weak, nonatomic) IBOutlet UILabel *total_label;
@property (weak, nonatomic) IBOutlet UILabel *date_label;

@end

NS_ASSUME_NONNULL_END
