//
//  ImagePreviewCell.m
//  Nearby
//
//  Created by chen on 2020/3/12.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ImagePreviewCell.h"
#import "ProgressView.h"
#import <SDWebImage.h>
#import "Toast.h"

@interface ImagePreviewCell ()<UIScrollViewDelegate>

@property (nonatomic, strong) ProgressView *progress_view;
@property (nonatomic, strong) AssetPhotoModel *photo_model;
@property (nonatomic, strong) UITapGestureRecognizer *double_tap_gesture;

@end

@implementation ImagePreviewCell

- (void)awakeFromNib {
    [super awakeFromNib];
     
    //@"https://p1-dy.byteimg.com/obj/tos-cn-p-0015/ac93ba4839e84778ad06745fd4acec6c_1583920786?from=2563711402_large"
    self.scrollview.maximumZoomScale = 2.5;
    self.scrollview.zoomScale = 1;
    self.scrollview.scrollsToTop = NO;
    self.scrollview.bouncesZoom = YES;
    
    UITapGestureRecognizer *double_tap_gesture=[[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(double_tap:)];
    double_tap_gesture.numberOfTapsRequired = 2;
    [self.image_view addGestureRecognizer:double_tap_gesture];
     
    self.double_tap_gesture = double_tap_gesture;
}

-(void)setSingle_tap_gesture:(UITapGestureRecognizer *)single_tap_gesture{
    _single_tap_gesture = single_tap_gesture;
    [self.single_tap_gesture requireGestureRecognizerToFail:self.double_tap_gesture];
}

-(void)double_tap:(UIGestureRecognizer *)gesture{
    CGPoint point = [gesture locationInView:gesture.view];
    
    if (self.scrollview.zoomScale > 1) {
        [self.scrollview setZoomScale:1 animated:YES];
    }else{
        [self.scrollview zoomToRect:CGRectMake(point.x, point.y, 2.5, 2.5) animated:YES];
    }
}

-(void)assetImage:(AssetPhotoModel *)photoModel{ //本地图片
    self.photo_model = photoModel;
    [self resetZoomScale]; //cell复用 - scroll_view重置为初始状态
          
    if (photoModel.bigImage) { //存在大图
        if (self.showAnimated) {
            self.showAnimated = NO;
            self.image_view.frame = self.originalFrame;
            [UIView animateWithDuration:0.2 animations:^{
                [self layoutImageview:photoModel.bigImage]; 
            }];
        }else{
            [self layoutImageview:photoModel.bigImage];
        }
    }else{
        if (self.showAnimated) {
            self.showAnimated = NO;
            self.image_view.frame = self.originalFrame;
            [UIView animateWithDuration:0.2 animations:^{
               [self layoutImageview:photoModel.thumbImage];
            }];
        }else{
            [self layoutImageview:photoModel.thumbImage];
        }
        
        [PHAssetUtils requestImageForAsset:photoModel.asset completion:^(UIImage * _Nonnull image, NSDictionary * _Nonnull info) {
            
            NSError *error = info[PHImageErrorKey];
            if (error && image == nil) {
                NSString *msg = error.userInfo[NSLocalizedDescriptionKey];
                [Toast showWithText:[NSString stringWithFormat:@"下载失败:%@",msg] inView:self];
            }else{
                self.photo_model.bigImage = image;
                [self assetImage:self.photo_model];
            }
        }];
    }
}

-(void)webImage:(NSDictionary *)image_dic{ //是网络图片
    
    UIImage *image_large = [[SDImageCache sharedImageCache] imageFromMemoryCacheForKey:image_dic[@"image_url_large"]];
    
    [self resetZoomScale]; //cell复用 - scroll_view重置为初始状态
    [self.progress_view removeFromSuperview];
    
    if (image_large) { //在缓存中
        if (self.showAnimated) {
            self.showAnimated = NO; //左右来回切换,防止动画
            self.image_view.frame = self.originalFrame;
            
            [UIView animateWithDuration:0.2 animations:^{
                [self layoutImageview:image_large];
            }];
        }else{
            [self layoutImageview:image_large];
        }
    }else{
        self.progress_view = [ProgressView showInView:self];
        
        UIImage *image_small = [[SDImageCache sharedImageCache] imageFromMemoryCacheForKey:image_dic[@"image_url_small"]];
        
        if (image_small) {
            
            if (self.showAnimated) {
                self.showAnimated = NO; //左右来回切换, 防止动画
                self.image_view.frame = self.originalFrame;
                [UIView animateWithDuration:0.2 animations:^{
                    [self layoutImageview:image_small];
                }];
            }else{
                [self layoutImageview:image_small];
            }
            
        }else{
            [self.image_view sd_setImageWithURL:[NSURL URLWithString:image_dic[@"image_url_small"]] placeholderImage:nil options:SDWebImageDelayPlaceholder | SDWebImageAvoidAutoSetImage completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                
                if (image && self.image_view.image == nil) { //图片链接不存在, 死循环, == nil 有可能大图先加载完, 反而显示了small
                    [self webImage:image_dic];
                }
            }];
        }
        
        [self.image_view sd_setImageWithURL:[NSURL URLWithString:image_dic[@"image_url_large"]] placeholderImage:nil options:SDWebImageDelayPlaceholder | SDWebImageAvoidAutoSetImage completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
            
            if (error == nil && image) { //图片链接不存在, 死循环
                //[self webImage:image_dic];
                if (self.showAnimated) {
                    self.showAnimated = NO; //左右来回切换,防止动画
                    self.image_view.frame = self.originalFrame;
                    
                    [UIView animateWithDuration:0.2 animations:^{
                        [self layoutImageview:image];
                    }];
                }else{
                    [self layoutImageview:image];
                }
            }
        }];
    }
}

-(void)layoutImageview:(UIImage *)image{ //摆放image view frame
    
    [self.progress_view removeFromSuperview];
    if (image == nil) {
        return;
    }
    self.image_view.image = image;
    
    CGFloat image_width = image.size.width;
    CGFloat image_height = image.size.height;
     
    CGFloat screen_width = UIScreen.mainScreen.bounds.size.width;
    CGFloat screen_height = UIScreen.mainScreen.bounds.size.height;
        
    CGFloat aspect_ratio = image_width / screen_width;
    CGFloat scaled_height = image_height / aspect_ratio;
    
    CGFloat y = 0;
    CGFloat content_height = 0;
    
    if (scaled_height > screen_height) { //图片高度大于 屏幕高度
        y = 0; // 最顶端 要 y >= 0
        content_height = scaled_height;
    }else{
        y = (screen_height - scaled_height)/2; //上下 预留高度的一半
        content_height = screen_height;
    }
    
    _image_view.frame = CGRectMake(0, y, screen_width, scaled_height);
    _scrollview.contentSize = CGSizeMake(screen_width, content_height);
}

- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView {
    return self.image_view;
}

-(void)scrollViewDidZoom:(UIScrollView *)scrollView{

    CGFloat offsetX = 0;
    if (scrollView.frame.size.width > scrollView.contentSize.width) {
        offsetX = (scrollView.frame.size.width - scrollView.contentSize.width) * 0.5;
    }

    CGFloat offsetY = 0 ;
    if (scrollView.frame.size.height > scrollView.contentSize.height) {
        offsetY = (scrollView.frame.size.height - scrollView.contentSize.height) * 0.5;
    }
    self.image_view.center = CGPointMake(scrollView.contentSize.width * 0.5 + offsetX, scrollView.contentSize.height * 0.5 + offsetY);
}

-(void)resetZoomScale{
    [self.scrollview setZoomScale:1.0 animated:NO];
}

@end

