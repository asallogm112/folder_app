//
//  ShopCategoryItemCell.m
//  Folder
//
//  Created by chen on 2020/4/21.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ShopCategoryItemCell.h"

@interface ShopCategoryItemCell ()
@property (weak, nonatomic) IBOutlet UIView *corner_view;

@property (nonatomic, strong) CAShapeLayer *rightTop_Layer;
@property (nonatomic, strong) CAShapeLayer *rightBtm_Layer;
@end

@implementation ShopCategoryItemCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)layoutSubviews{
    [super layoutSubviews];
    
    self.rightTop_Layer.frame = self.contentView.frame;
    self.rightBtm_Layer.frame = self.contentView.frame;
}

-(void)show_rightTop_corner{
    
    self.contentView.backgroundColor = [UIColor whiteColor];
    self.corner_view.backgroundColor = [UIColor colorWithRed:235/255.0 green:235/255.0 blue:235/255.0 alpha:1];
    
    [self.corner_view.layer setMask:self.rightTop_Layer];
}

-(void)show_rightBtm_corner{
    
    self.contentView.backgroundColor = [UIColor whiteColor];
    self.corner_view.backgroundColor = [UIColor colorWithRed:235/255.0 green:235/255.0 blue:235/255.0 alpha:1];
    
    [self.corner_view.layer setMask:self.rightBtm_Layer];
}

-(void)show_selected{
    
    self.contentView.backgroundColor = [UIColor whiteColor];
    self.corner_view.backgroundColor = [UIColor whiteColor];
    [self.corner_view.layer setMask:nil];
}

-(void)show_normal{
    self.contentView.backgroundColor = [UIColor clearColor];
    self.corner_view.backgroundColor = [UIColor clearColor];
    [self.corner_view.layer setMask:nil];
}

- (CAShapeLayer *)rightTop_Layer{
    if (_rightTop_Layer == nil) {
        _rightTop_Layer = [CAShapeLayer layer];
    }
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:self.contentView.frame byRoundingCorners:UIRectCornerTopRight cornerRadii:CGSizeMake(12, 0)];
    _rightTop_Layer.path = path.CGPath;
    return _rightTop_Layer;
}

- (CAShapeLayer *)rightBtm_Layer{
    if (_rightBtm_Layer == nil) {
        _rightBtm_Layer = [CAShapeLayer layer];
    }
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:self.contentView.frame byRoundingCorners:UIRectCornerBottomRight cornerRadii:CGSizeMake(12, 0)];
    _rightBtm_Layer.path = path.CGPath;
    return _rightBtm_Layer;
}
@end
