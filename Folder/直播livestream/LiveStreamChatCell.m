//
//  LiveStreamChatCell.m
//  Folder
//
//  Created by chen on 2022/6/16.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "LiveStreamChatCell.h"

@interface LiveStreamChatCell ()
@property (weak, nonatomic) IBOutlet UIView *bg_view;
@end

@implementation LiveStreamChatCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.bg_view.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.4];
    self.bg_view.layer.cornerRadius = 15;
}

@end
