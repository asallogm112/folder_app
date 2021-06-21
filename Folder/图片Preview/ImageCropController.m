//
//  ImageCropController.m
//  Folder
//
//  Created by chen on 2021/6/15.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "ImageCropController.h"

@interface ImageCropController ()<UIScrollViewDelegate>

@property (weak, nonatomic) IBOutlet UIScrollView *scrollview;
@property (weak, nonatomic) IBOutlet UIImageView *imageview;

@property(nonatomic, strong) CAShapeLayer *hollow_layer;
@end

@implementation ImageCropController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.scrollview setMaximumZoomScale:3];
    
    CGRect screen = UIScreen.mainScreen.bounds;
    
    CGFloat hollow_x = (screen.size.width - self.crop_size.width) / 2;
    CGFloat hollow_y = (screen.size.height - self.crop_size.height) / 2;
    
    UIImage *image = self.selectedAsset.bigImage;
    
    CGFloat image_height = image.size.height / image.size.width * self.crop_size.width;
    
    CGFloat image_x = hollow_x;
    CGFloat image_y = (screen.size.height - image_height)/ 2;
    
    if (image_height > screen.size.height) {
        image_y = 0;
    }
    
    self.imageview.image = image;
    self.imageview.frame = CGRectMake(image_x, hollow_y, self.crop_size.width, image_height);
    
    [self.scrollview addSubview:self.imageview];
    
    CGFloat content_size = screen.size.height - self.crop_size.height + image_height;
    [self.scrollview setContentSize:CGSizeMake(screen.size.width, content_size)];
    
    [self.scrollview setContentOffset:CGPointMake(0, (image_height - self.crop_size.height) / 2)];
    
    UIBezierPath *path = [UIBezierPath bezierPathWithRect:screen];
    
    //hollow path
    UIBezierPath *hollow_path = [UIBezierPath bezierPathWithRect:CGRectMake(hollow_x, hollow_y, self.crop_size.width, self.crop_size.height)];
    
    [path appendPath:hollow_path];
    
    CAShapeLayer *hollow_layer = [CAShapeLayer layer];
    hollow_layer.fillRule = kCAFillRuleEvenOdd;
    hollow_layer.path = path.CGPath;
    
    hollow_layer.fillColor = [[UIColor blackColor] colorWithAlphaComponent:0.88].CGColor;
    
    [self.view.layer insertSublayer:hollow_layer above:self.scrollview.layer];
    _hollow_layer = hollow_layer;
    
    //white border
    UIBezierPath *border_path = [UIBezierPath bezierPathWithRect:CGRectMake(hollow_x, hollow_y, self.crop_size.width, self.crop_size.height)];

    CAShapeLayer *border_layer = [CAShapeLayer layer];
    border_layer.lineWidth = 2.5;
    border_layer.fillColor = [UIColor clearColor].CGColor;
    border_layer.strokeColor = [UIColor whiteColor].CGColor;

    border_layer.path = border_path.CGPath;
    
    [self.view.layer addSublayer:border_layer];
}

-(UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView{
    return _imageview;
}

-(void)scrollViewDidEndZooming:(UIScrollView *)scrollView withView:(UIView *)view atScale:(CGFloat)scale{
    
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
    self.imageview.center = CGPointMake(scrollView.contentSize.width * 0.5 + offsetX, scrollView.contentSize.height * 0.5 + offsetY);
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    _hollow_layer.opacity = 0.3;
}

-(void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate{
    _hollow_layer.opacity = 1;
}


- (IBAction)confirm:(id)sender {
    
    if (self.selectAssetsBlock) {
        
        CGRect screen = UIScreen.mainScreen.bounds;
        
        CGFloat hollow_x = (screen.size.width - self.crop_size.width) / 2;
        CGFloat hollow_y = (screen.size.height - self.crop_size.height) / 2;
        
        UIGraphicsBeginImageContextWithOptions(self.view.bounds.size, YES, UIScreen.mainScreen.scale);
        UIBezierPath *path = [UIBezierPath bezierPathWithRect:CGRectMake(hollow_x, hollow_y, self.crop_size.width, self.crop_size.height)];
        [path addClip];
        [self.view.layer renderInContext:UIGraphicsGetCurrentContext()];
        
        UIImage *snapshot_image= UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
        
        CGFloat scale = UIScreen.mainScreen.scale;
        CGRect rect = CGRectMake(hollow_x * scale, hollow_y * scale, self.crop_size.width * scale, self.crop_size.height * scale);
        
        CGImageRef imageRef = CGImageCreateWithImageInRect(snapshot_image.CGImage, rect);
         
        UIImage *clip_image = [UIImage imageWithCGImage:imageRef];
        
        AssetPhotoModel *photo = [AssetPhotoModel new];
        photo.bigImage = clip_image;
        self.selectAssetsBlock(@[photo]);
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}

@end
