//
//  CommentListCell.m
//  Folder
//
//  Created by chen on 2020/5/15.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "CommentListCell.h"
#import <SDWebImage.h>
#import "UserEntity.h"

@implementation CommentListCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)fill_view:(NSDictionary *)model{
    
    self.tag_label.text = @"发布者";
    self.nickname_label.text = model[@"nickname"];
    
    if ([UserEntity.sharedUser.user_id isEqualToString:self.publisher_id]) {
        self.tag_label.hidden = NO;
    }else{
        self.tag_label.hidden = YES;
    }
     
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:model[@"user_avatar"]] forState:(UIControlStateNormal)];
    
    if (model[@"reply_to_userid"] && model[@"reply_to_nickname"]) {
        
        NSMutableAttributedString *attribute_text = [NSMutableAttributedString new];
         
        NSAttributedString *reply = [[NSAttributedString alloc]initWithString:@"回复 "];
        NSAttributedString *nickname = [[NSAttributedString alloc]initWithString:model[@"reply_to_nickname"] attributes:@{NSForegroundColorAttributeName:[UIColor lightGrayColor]}];
        
        NSAttributedString *comment = [[NSAttributedString alloc]initWithString:[NSString stringWithFormat:@" : %@",model[@"comment"]]];
        
        [attribute_text appendAttributedString:reply];
        [attribute_text appendAttributedString:nickname];
        [attribute_text appendAttributedString:comment];
        
        self.comment_label.attributedText = attribute_text;
    }else{
        self.comment_label.text = model[@"comment"];
    }
    
    
}
@end
