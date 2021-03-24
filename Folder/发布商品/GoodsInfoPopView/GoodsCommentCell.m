//
//  GoodsCommentCell.m
//  Folder
//
//  Created by chen on 2021/3/23.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "GoodsCommentCell.h"

@implementation GoodsCommentCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.avatar_btn.layer.cornerRadius = self.avatar_btn.frame.size.width / 2;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
