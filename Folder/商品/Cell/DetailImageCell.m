//
//  DetailImageCell.m
//  Folder
//
//  Created by chen on 2020/4/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "DetailImageCell.h"
#import <SDWebImage.h>

@interface DetailImageCell()

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *height_constraint;

@end

@implementation DetailImageCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}
 
-(void)fill_view:(AssetPhotoModel *)photo{
    
    UIImage *image = photo.bigImage;
    
    self.image_view.image = image;
    
    CGSize size = image.size;
    
    CGFloat ratio = size.width / size.height;
    
    CGFloat width = self.image_view.frame.size.width;
    
    self.height_constraint.constant = width / ratio;
}

-(void)fill_web:(NSDictionary *)dic{
    
    [self.image_view sd_setImageWithURL:[NSURL URLWithString:dic[@"image_url_large"]]];

    CGFloat width = [dic[@"image_width"] floatValue];
    CGFloat height = [dic[@"image_height"] floatValue];
    
    CGFloat ratio = width / height;
    
    CGFloat screen_width = self.image_view.frame.size.width;
    
    self.height_constraint.constant = screen_width / ratio;
}

@end
