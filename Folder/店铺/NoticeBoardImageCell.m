//
//  NoticeBoardImageCell.m
//  Folder
//
//  Created by chen on 2020/5/8.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "NoticeBoardImageCell.h"
#import <AVKit/AVKit.h>
#import <SDWebImage.h>
#import <MarqueeLabel/MarqueeLabel-Swift.h>
#import "Utils.h"

@interface NoticeBoardImageCell ()

@property (weak, nonatomic) IBOutlet UIImageView *image_view;
@property (weak, nonatomic) IBOutlet MarqueeLabel *marquee_label;

@property(nonatomic,strong) AVPlayer *player;

@end

@implementation NoticeBoardImageCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.image_view.layer.cornerRadius = 8;
    self.marquee_label.layer.cornerRadius = 8;
}

//https://folder-app.oss-cn-shanghai.aliyuncs.com/im/ff707f801f2199cc9a51db16f1096bb6/1620985116_1657325189.mp4
-(void)fill_view:(NSDictionary *)dic{
    
    [self.image_view sd_setImageWithURL:[NSURL URLWithString:dic[@"notice_image_url"]]];

    if (self.marquee_label.text.length == 0) {
        
        self.marquee_label.text = dic[@"led_text"];

        self.marquee_label.textColor = [Utils hexColor:dic[@"led_text_color"]];
    }
}


-(void)prepareForReuse{
    [super prepareForReuse];
    
    [self.marquee_label restartLabel];
}

@end
