//
//  SearchShopTableCell.m
//  Folder
//
//  Created by chen on 2022/7/4.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "SearchShopTableCell.h"
#import "SDWebImage.h"
#import "LocationRouteController.h"

@interface SearchShopTableCell ()
{
    NSDictionary *_dic;
}

@property (weak, nonatomic) IBOutlet UIButton *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UIImageView *image_view;
@property (weak, nonatomic) IBOutlet UILabel *address_label;

@end

@implementation SearchShopTableCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
}

//image  video  vr
-(void)fill_view:(NSDictionary *)dic{
    _dic = dic;
    
    NSDictionary *avatar_dic = dic[@"avatar_image"];
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]] forState:(UIControlStateNormal)];
    
    self.name_label.text = dic[@"name"];
    
    self.address_label.text = [NSString stringWithFormat:@"%@ %@ %@",dic[@"city"],dic[@"area"],dic[@"address"]];
    
    NSArray *banner_list = dic[@"banner_list"];
    
    if (banner_list.count > 0) {
        NSDictionary *dic = banner_list.firstObject;
        
        [self.image_view sd_setImageWithURL:[NSURL URLWithString:dic[@"image_url_small"]]];
    }
}

-(void)layoutSubviews{
    [super layoutSubviews];
    
    
}

- (IBAction)map_navigate_route:(id)sender {
    
    LocationRouteController *vc = [[LocationRouteController alloc]init];
    
    vc.latitude = [_dic[@"latitude"] doubleValue];
    vc.longitude = [_dic[@"longitude"] doubleValue];
    vc.name = _dic[@"name"];
    vc.address = _dic[@"address"];
    
    UINavigationController *root = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
    
    [root pushViewController:vc animated:YES];
}


@end
