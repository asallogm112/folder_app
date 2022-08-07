//
//  CommentListCell.h
//  Folder
//
//  Created by chen on 2020/5/15.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface CommentListCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *nickname_label;
@property (weak, nonatomic) IBOutlet UILabel *comment_label;
@property (weak, nonatomic) IBOutlet UIButton *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *tag_label;
@property (weak, nonatomic) IBOutlet UILabel *dig_count_label;

@property (nonatomic, strong) NSString *publisher_id; //判断 "作者"

-(void)fill_view:(NSDictionary *)model;

@end

NS_ASSUME_NONNULL_END
