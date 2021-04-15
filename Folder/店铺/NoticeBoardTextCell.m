//
//  NoticeBoardTextCell.m
//  Folder
//
//  Created by chen on 2021/2/22.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "NoticeBoardTextCell.h"
#import <CoreText/CoreText.h>

@implementation NoticeBoardTextCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
}

+ (NSArray *)getEachLineText:(NSString *)text width:(CGFloat)width{
    UIFont *font = [UIFont systemFontOfSize:16];
    
    NSMutableAttributedString *attrText = [[NSMutableAttributedString alloc]initWithString:text];
    [attrText addAttribute:NSFontAttributeName value:font range:NSMakeRange(0, text.length)];

    CTFramesetterRef ctSetter = CTFramesetterCreateWithAttributedString((CFTypeRef)attrText);
    
    CGRect rect = CGRectMake(0, 0, width, MAXFLOAT);
    CGPathRef cgPath = CGPathCreateWithRect(rect, NULL);
     
    CTFrameRef ctFrame = CTFramesetterCreateFrame(ctSetter, CFRangeMake(0, text.length), cgPath, NULL);
    
    NSMutableArray *each_line_array = [NSMutableArray new];
    CFArrayRef ctLines = CTFrameGetLines(ctFrame);
    
    for (int i = 0; i < CFArrayGetCount(ctLines); i ++) {
        CTLineRef ctLine = CFArrayGetValueAtIndex(ctLines, i);
        
        CFRange range = CTLineGetStringRange(ctLine);
        
        NSString *subText = [text substringWithRange:NSMakeRange(range.location, range.length)];
        
        [each_line_array addObject:subText];
    }
    return each_line_array;
}
@end
