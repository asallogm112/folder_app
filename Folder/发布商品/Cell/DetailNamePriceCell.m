//
//  DetailNamePriceCell.m
//  Folder
//
//  Created by chen on 2020/4/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "DetailNamePriceCell.h"

@interface DetailNamePriceCell ()

@property (nonatomic, strong) NSDictionary *strikeAttribute;
@end

@implementation DetailNamePriceCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
}

-(void)fill_view:(NSDictionary *)dic{
    
    self.name_label.text = dic[@"title"];
    self.price_label.text = [NSString stringWithFormat:@"%@",dic[@"price"]];
    
    double price = [dic[@"price"] doubleValue];
    
    if (price > 0) {
        self.original_label.attributedText = [[NSAttributedString alloc]initWithString:[NSString stringWithFormat:@"¥%@",dic[@"price"]] attributes:self.strikeAttribute];
        self.original_label.hidden = NO;
    }
}

-(NSDictionary *)strikeAttribute{
    if (_strikeAttribute == nil) {
        _strikeAttribute = @{NSStrikethroughStyleAttributeName:[NSNumber numberWithInt:NSUnderlineStyleSingle]};
    }
    return _strikeAttribute;
}

@end
