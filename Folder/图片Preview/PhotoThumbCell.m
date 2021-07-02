//
//  PhotoSelectionCell.m
//  Nearby
//
//  Created by chen on 2020/3/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "PhotoThumbCell.h"
#import "PHAssetUtils.h"

@interface PhotoThumbCell ()
   
@property (weak, nonatomic) IBOutlet UIView *black_cover_view;
@property (weak, nonatomic) IBOutlet UILabel *check_label;
@property (weak, nonatomic) IBOutlet UIView *video_container;
@property (weak, nonatomic) IBOutlet UILabel *duration_label;
@property (weak, nonatomic) IBOutlet UIImageView *image_view;

@property (nonatomic, assign) PHImageRequestID request_id;
@property (nonatomic, strong) AssetPhotoModel *asset_model;

@end

@implementation PhotoThumbCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.check_label.layer.cornerRadius = CGRectGetWidth(self.check_label.frame)/2;
    self.check_label.layer.borderWidth = 1.0f;
    self.check_label.layer.borderColor = [UIColor whiteColor].CGColor;
    
    [self.check_label setBackgroundColor:[[UIColor lightGrayColor] colorWithAlphaComponent:0.3]];
}

-(void)fill_view:(AssetPhotoModel *)asset_model{
    
    _asset_model = asset_model;
    
    if (asset_model.asset.mediaType == PHAssetMediaTypeImage) {
        
        self.video_container.hidden = YES;
        
    }else if (asset_model.asset.mediaType == PHAssetMediaTypeVideo){
        
        self.video_container.hidden = NO;
        
        int duration = asset_model.asset.duration;
        int minute = duration / 60.0;
        int seconds = duration % (minute * 60);
        self.duration_label.text = [NSString stringWithFormat:@"%02d:%02d",minute,seconds];
    }
    
    if (self.asset_model.isSelected) { //选择
        
        [self.check_label setBackgroundColor:[UIColor colorWithRed:110/255.0 green:190/255.0 blue:100/255.0 alpha:1]];
        
        if (self.asset_model.showAnimation) {
            CAKeyframeAnimation *anim = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale"];
            anim.values = @[@(1),@(1.2),@(1)];
            anim.duration=0.3;
            anim.removedOnCompletion=YES;
            [self.check_label.layer addAnimation:anim forKey:nil];
            self.asset_model.showAnimation = NO;
        }
        if (self.asset_model.index > 0) {
            NSString *title = [NSString stringWithFormat:@"%zd",asset_model.index];
            self.check_label.text = title;
        }
    }else{ //未选择
        self.check_label.text = nil;
        [self.check_label setBackgroundColor:[[UIColor grayColor] colorWithAlphaComponent:0.3]];
    }
    
    if (self.enableSelect == YES) {
        self.black_cover_view.hidden = YES;
    }else{
        if (self.asset_model.isSelected  == YES) {
            self.black_cover_view.hidden = YES;
        }else{
            self.black_cover_view.hidden = NO;
        }
    }
    
    if (asset_model.thumbImage) {
        self.image_view.image = asset_model.thumbImage;
    }
    else{
        [PHAssetUtils requestThumbForAsset:asset_model.asset completion:^(UIImage * _Nonnull image, NSDictionary * _Nonnull info) {
            self.image_view.image = image;
            self.asset_model.thumbImage = image;
        }];
    }
    if (asset_model.bigImage == nil) { //预加载 大图
        [PHAssetUtils requestImageDataForAsset:asset_model.asset completion:^(UIImage *image, NSDictionary *info) {
            asset_model.bigImage = image;
        }];
    }
}
  
@end
