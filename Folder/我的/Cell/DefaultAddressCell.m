//
//  DefaultAddressCell.m
//  Folder
//
//  Created by chen on 2021/4/29.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "DefaultAddressCell.h"

@interface DefaultAddressCell ()

@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *address_label;
@property (weak, nonatomic) IBOutlet UILabel *phone_label;

@property (weak, nonatomic) IBOutlet UIButton *tag_btn;

@end

@implementation DefaultAddressCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)fill_view:(NSDictionary *)dic{
    
    self.name_label.text = dic[@"name"];
    
    NSString *address = [NSString stringWithFormat:@"%@ %@ %@ %@ %@",dic[@"province"],dic[@"city"],dic[@"area"],dic[@"street"],dic[@"detail"]];
    
    self.address_label.text = address;
    self.phone_label.text = dic[@"phone"];
    
    NSString *tag = dic[@"tag"];
    if (tag.length > 0) {
        self.tag_btn.hidden = NO;
        self.tag_btn.titleLabel.text = tag;
        [self.tag_btn setTitle:tag forState:(UIControlStateNormal)];
    }else{
        self.tag_btn.hidden = YES;
    }
}

@end
