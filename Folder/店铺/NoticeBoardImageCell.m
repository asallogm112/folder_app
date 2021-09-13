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

@property (weak, nonatomic) IBOutlet MarqueeLabel *marquee_label;
@property (weak, nonatomic) IBOutlet UILabel *update_label;

@end

@implementation NoticeBoardImageCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.image_view.layer.cornerRadius = 9;
    self.marquee_label.layer.cornerRadius = 8;
}

//https://folder-app.oss-cn-shanghai.aliyuncs.com/im/ff707f801f2199cc9a51db16f1096bb6/1620985116_1657325189.mp4 //led
-(void)fill_view:(NSDictionary *)shop_dic{
    
    NSDictionary *bulletin = shop_dic[@"bulletin"];
    
    if (bulletin[@"led_text"] != nil) {
        
        self.marquee_label.text = bulletin[@"led_text"];
        self.marquee_label.textColor = [Utils hexColor:bulletin[@"led_text_color"]];
    }
    else{
        self.marquee_label.hidden = YES;
        
        NSDictionary *detail_image = bulletin[@"cover_image"];
        
        [self.image_view sd_setImageWithURL:[NSURL URLWithString:detail_image[@"image_url_large"]]];
    }
    
    NSTimeInterval update_time = [bulletin[@"create_timestamp"] doubleValue];
    
    NSDate *updateDate = [NSDate dateWithTimeIntervalSince1970:update_time];
    NSCalendar *calendar = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
    
    [calendar setFirstWeekday:2];
    NSCalendarUnit unit = NSCalendarUnitMonth | NSCalendarUnitDay;
    
    NSDateComponents *updateTime = [calendar components:unit fromDate:updateDate];
    NSDateComponents *nowTime = [calendar components:unit fromDate:[NSDate date]];
    
    if (nowTime.month == updateTime.month && nowTime.day == updateTime.day) {
        self.update_label.text = @"更新于: 今天";
    }
    else if (nowTime.month == updateTime.month && nowTime.day - updateTime.day == 1){
        self.update_label.text = @"更新于: 昨天";
    }
    else{
        
        NSTimeInterval interval = [[NSDate date] timeIntervalSinceDate:updateDate];
        int day = (interval / 24 /3600);
        self.update_label.text = [NSString stringWithFormat:@"更新于: %d天前",day];
    }
}

-(void)prepareForReuse{
    [super prepareForReuse];
    
    [self.marquee_label restartLabel];
}

@end
