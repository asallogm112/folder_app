//
//  ChatCell_Time.m
//  Nearby
//
//  Created by chen on 2020/3/6.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ChatCell_Time.h"

@interface ChatCell_Time ()

@property (weak, nonatomic) IBOutlet UILabel *timeLabel;

@end

@implementation ChatCell_Time
 
 
-(void)setTime:(int)time{
     
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:time];
    NSCalendar *calendar = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
    [calendar setFirstWeekday:2];
    NSCalendarUnit unit = NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay | NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitWeekday;
    
    NSDateComponents *cellTime = [calendar components:unit fromDate:date];
    NSDateComponents *nowTime = [calendar components:unit fromDate:[NSDate date]];
    
    if (cellTime.month == nowTime.month && cellTime.day == nowTime.day) {
        self.timeLabel.text = [NSString stringWithFormat:@"%02zd:%02zd",cellTime.hour,cellTime.minute];
    }
    else if (cellTime.month == nowTime.month && nowTime.day - cellTime.day == 1){
        self.timeLabel.text = [NSString stringWithFormat:@"昨天 %02zd:%02zd",cellTime.hour,cellTime.minute];
    }
    else{
        self.timeLabel.text = [NSString stringWithFormat:@"%zd/%02zd/%02zd %02zd:%02zd",cellTime.year, cellTime.month, cellTime.day ,cellTime.hour, cellTime.minute];
    }
}

@end
