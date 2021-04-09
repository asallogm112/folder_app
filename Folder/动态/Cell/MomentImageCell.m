//
//  MomentImageCell.m
//  Nearby
//
//  Created by chen on 2020/3/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MomentImageCell.h"
#import "Utils.h"
#import "ImageCollectionCell.h"
#import "ImagePreview.h"
#import <SDWebImage.h>
#import "AlignLeftFlowLayout.h"

@interface MomentImageCell ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *time_label; 
 
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *height_constraint; //collectionview height约束

@property (nonatomic, strong) NSDictionary *model;
@end

@implementation MomentImageCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    //formatter = @"yyyy-MM-dd'T'HH:mm:ss.SSSZ" GMT UTC  =>.000+000
    [self.collectionview registerNib:[UINib nibWithNibName:@"ImageCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"ImageCollectionCell"];
    
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc]init];
    layout.minimumLineSpacing = 5;
    layout.minimumInteritemSpacing = 5;
    self.collectionview.collectionViewLayout = layout;
}

-(void)fill_view:(NSDictionary *)model{
    _model = model;
    
    [self.avatar_btn sd_setImageWithURL:[NSURL URLWithString:model[@"avatar_large"]] forState:(UIControlStateNormal) placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
    
    self.name_label.text = _model[@"shop_name"];
    self.title_label.text = _model[@"title"];
    
    if ([_model[@"comments_count"] intValue]> 0) {
        NSString *title = [NSString stringWithFormat:@"%@",_model[@"comments_count"]];
        self.comment_btn.titleLabel.text = title;
        [self.comment_btn setTitle:title forState:(UIControlStateNormal)];
    }else{
        self.comment_btn.titleLabel.text = @"评论";
        [self.comment_btn setTitle:@"评论" forState:(UIControlStateNormal)];
    }
    
    if ([_model[@"like_count"] intValue]> 0) {
        NSString *title = [NSString stringWithFormat:@"%@",_model[@"like_count"]];
        self.like_btn.titleLabel.text = title;
        [self.like_btn setTitle:title forState:(UIControlStateNormal)];
    }else{
        self.like_btn.titleLabel.text = @"赞";
        [self.like_btn setTitle:@"赞" forState:(UIControlStateNormal)];
    }
     
    int create_time = [_model[@"create_timestamp"] intValue];
    int now = [[NSDate date] timeIntervalSince1970];
    
    int delta = now - create_time;
    if (delta < 60 * 60 * 24){ //1天之内
        self.time_label.text = @"今天";
    }else if (delta < 60 * 60 * 24 * 2){ //昨天
        self.time_label.text = @"昨天";
    }else{ //n天前
        delta = delta / 60 / 60 / 24;
        self.time_label.text = [NSString stringWithFormat:@"%d天前",delta];
    }

    [self.collectionview reloadData];
    [self calculate_height];
}
  
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    NSArray *images = _model[@"image_list"];
    return images.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *images = _model[@"image_list"];
    NSDictionary *model = images[indexPath.row];
    ImageCollectionCell *cell=[collectionView dequeueReusableCellWithReuseIdentifier:@"ImageCollectionCell" forIndexPath:indexPath];
     
    [cell.image_view sd_setImageWithURL:[NSURL URLWithString:model[@"image_small"]]];
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *image_list = _model[@"image_list"];
    UICollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
    
    UIViewController *vc = UIApplication.sharedApplication.keyWindow.rootViewController;
    
    CGRect cellFrame = [vc.view convertRect:cell.frame fromView:cell];
    
    ImagePreview *preview_view = [ImagePreview show_with_array:image_list animateFrame:cellFrame];
    preview_view.superCollectionview = self.collectionview;
    preview_view.index = indexPath.row;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *images = _model[@"image_list"];
    CGFloat max_width = CGRectGetWidth(collectionView.frame); //padding-left : 15 + 44 + 12 + 30 = 71 + 30
    
    if (images.count == 1) {
        
        NSDictionary *model = images.firstObject;
        float image_width = [model[@"image_width"] floatValue];
        float image_height = [model[@"image_height"] floatValue];
        
        float aspect_ratio = image_width / image_height;
        int new_width = 0;
        int new_height = 0;
          
        if(aspect_ratio > 2.5){ // 超宽
            new_width = max_width;
            new_height = max_width / aspect_ratio;
            if (new_height < 150) { //275 ÷ 2.5 = 110
                new_height = 150;
            }
        }else if (aspect_ratio > 1) { //宽 > 高
            new_width = max_width - 40;
            new_height = new_width / aspect_ratio;
            if (new_height < 150) {
                new_height = 150;
            }
        }else{ // 宽 < 高
            new_height = 200;
            new_width = new_height * aspect_ratio ;
            if (new_width < 150) {
                new_width = 150;
            }
        }
        return CGSizeMake(new_width, new_height);
    }
    CGFloat item_size = (max_width - 5 * 2)/3; //interspacing:5
    if (images.count == 4){
        item_size += 1; //+1 为了换行 2 v 2
    }
    return CGSizeMake(item_size, item_size);
}

//计算collectionview 高度
-(void)calculate_height{
    NSArray *images = _model[@"image_list"];
     
    CGFloat max_width = UIScreen.mainScreen.bounds.size.width - 70 - 30;
    
    if (images.count == 1) {
        
        NSDictionary *model = images.firstObject;
        float image_width = [model[@"image_width"] floatValue];
        float image_height = [model[@"image_height"] floatValue];
        
        float aspect_ratio = image_width / image_height;
        int new_width = 0;
        int new_height = 0;
        
        if(aspect_ratio > 2.5){ // 超宽
            
            new_width = max_width;
            new_height = max_width / aspect_ratio;
            if (new_height < 150) { //275 ÷ 2.5 = 110
                new_height = 150;
            }
        }else if (aspect_ratio > 1) { //宽 > 高
            new_width = max_width - 40;
            new_height = new_width / aspect_ratio;
            
            if (new_height < 150) { //275 ÷ 2.5 = 110
                new_height = 150;
            }
        }else{ // 宽 < 高
            
            new_height = 200;
            new_width = new_height * aspect_ratio;
            if (new_width < 150) {
                new_width = 150;
            }
        }
        self.height_constraint.constant = new_height;
    }else{
        int lines = ceilf(images.count / 3.0);
        CGFloat item_size = (max_width - 5 * 2)/3; //interspacing:5
        self.height_constraint.constant = item_size * lines + (lines - 1) * 5;
    }
}

@end
