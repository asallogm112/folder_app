//
//  ThinSlider.m
//  Folder
//
//  Created by chen on 2020/6/28.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ThinSlider.h"

@implementation ThinSlider

-(void)awakeFromNib{
    [super awakeFromNib];
    
    self.minimumTrackTintColor = [UIColor whiteColor];
    self.maximumTrackTintColor = [[UIColor lightGrayColor] colorWithAlphaComponent:0.45];
    
    self.thumbTintColor = [UIColor whiteColor];
    
    [self setThumbImage:[self thumbImage] forState:(UIControlStateNormal)];
    [self setThumbImage:[self thumbImage] forState:(UIControlStateHighlighted)];
}

- (CGRect)trackRectForBounds:(CGRect)bounds{
    CGFloat y = bounds.size.height / 2 ;
    return CGRectMake(bounds.origin.x, y, bounds.size.width, 4);
}

-(UIImage *)thumbImage{
    
    CGSize size = CGSizeMake(8, 8);
     
    UIGraphicsBeginImageContextWithOptions(size, NO, UIScreen.mainScreen.scale);
    
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, size.width, size.height) cornerRadius:size.width/2];
    
    [[UIColor whiteColor] setFill];
    
    [path fill];
    
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    
    UIGraphicsEndImageContext();
    
    return image;
}

@end
