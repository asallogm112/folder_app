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
   
@property (weak, nonatomic) IBOutlet UIView *coverView;
@property (weak, nonatomic) IBOutlet UILabel *checkLabel;
@property (weak, nonatomic) IBOutlet UIView *video_container;
@property (weak, nonatomic) IBOutlet UILabel *duration_label;
@property (nonatomic, assign) PHImageRequestID request_id;

@end

@implementation PhotoThumbCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.checkLabel.layer.cornerRadius = CGRectGetWidth(self.checkLabel.frame)/2;
    self.checkLabel.layer.borderWidth = 1.0f;
    self.checkLabel.layer.borderColor = [UIColor whiteColor].CGColor;
    
    [self.checkLabel setBackgroundColor:[[UIColor lightGrayColor] colorWithAlphaComponent:0.3]];
}

-(void)setPhotoModel:(AssetPhotoModel *)photoModel{
    _photoModel = photoModel;
    
    if (photoModel.asset.mediaType == PHAssetMediaTypeImage) {
        self.video_container.hidden = YES;
        
    }else if (photoModel.asset.mediaType == PHAssetMediaTypeVideo){
        self.video_container.hidden = NO;
        
        int duration = photoModel.asset.duration;
        int minute = duration / 60.0;
        int seconds = duration % (minute * 60);
        self.duration_label.text = [NSString stringWithFormat:@"%02d:%02d",minute,seconds];
    }
    
    if (self.photoModel.isSelected) { //选择
        
        [self.checkLabel setBackgroundColor:[UIColor colorWithRed:110/255.0 green:190/255.0 blue:100/255.0 alpha:1]];
        
        if (self.photoModel.showAnimation) {
            CAKeyframeAnimation *anim = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale"];
            anim.values = @[@(1),@(1.2),@(1)];
            anim.duration=0.3;
            anim.removedOnCompletion=YES;
            [self.checkLabel.layer addAnimation:anim forKey:nil];
            self.photoModel.showAnimation = NO;
        }
        if (self.photoModel.index) {
            NSString *title = [NSString stringWithFormat:@"%zd",photoModel.index];
            self.checkLabel.text = title;
        }
    }else{ //未选择
        self.checkLabel.text = nil;
        [self.checkLabel setBackgroundColor:[[UIColor grayColor] colorWithAlphaComponent:0.3]];
    }
    
    if (self.enableSelect) {
        if (self.photoModel.isSelected) {
            self.coverView.hidden = YES;
        }else{
            self.coverView.hidden = NO;
        }
    }else{
        self.coverView.hidden = YES;
    }
    
    if (photoModel.thumbImage) {
        self.image_view.image = photoModel.thumbImage;
    }else{
        [PHAssetUtils requestThumbForAsset:photoModel.asset completion:^(UIImage * _Nonnull image, NSDictionary * _Nonnull info) {
            self.image_view.image = image;
            self.photoModel.thumbImage = image;
        }];
    }
    if (photoModel.bigImage == nil) {
        [PHAssetUtils requestImageDataForAsset:photoModel.asset completion:nil];
    }
}
  
@end
