//
//  ImagePreview.m
//  Nearby
//
//  Created by chen on 2020/3/12.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ImagePreview.h"
#import "ImagePreviewCell.h"
#import "PhotoThumbCell.h"

@interface ImagePreview ()<UICollectionViewDataSource,UICollectionViewDelegate,UIGestureRecognizerDelegate>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (nonatomic, assign) CGRect animateFrame;
@property (nonatomic, assign) CGPoint gestureBeganLocation;

@property (nonatomic, assign) BOOL scrollToGivenIndex; //用于初始化 移动到指定index
@property (weak, nonatomic) IBOutlet UIPageControl *page_control;
@property (nonatomic, strong) NSArray *dataSource;
@property (nonatomic, strong) UITapGestureRecognizer *single_tap_gesture;

@end
@implementation ImagePreview

-(void)awakeFromNib{
    [super awakeFromNib];
    self.frame = UIScreen.mainScreen.bounds;
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ImagePreviewCell" bundle:nil] forCellWithReuseIdentifier:@"ImagePreviewCell"];
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.minimumLineSpacing = 0;
    layout.minimumInteritemSpacing = 0;
    CGSize size = UIScreen.mainScreen.bounds.size;
    layout.itemSize = CGSizeMake(size.width + 16, size.height);
    self.collectionview.collectionViewLayout = layout;
    
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc]initWithTarget:self action:@selector(handlePan:)];
    pan.delegate = self;
    [self addGestureRecognizer:pan];
    
    UITapGestureRecognizer *single_tap_gesture = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(single_tap)];
    [self addGestureRecognizer:single_tap_gesture];
    self.single_tap_gesture = single_tap_gesture;
}

-(void)single_tap{
    
    ImagePreviewCell *cell = [self currentCell];
    [cell resetZoomScale];
    
    [UIView animateWithDuration:0.2 animations:^{
        
        cell.image_view.frame = self.animateFrame;
        self.backgroundColor = [UIColor clearColor];
        
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

+(instancetype)show_with_array:(NSArray *)image_array animateFrame:(CGRect)animateFrame{
    
    ImagePreview *view = [[UINib nibWithNibName:@"ImagePreview" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    view.dataSource = image_array;
    view.animateFrame = animateFrame;
    [UIApplication.sharedApplication.keyWindow addSubview:view];
    return view;
}
 
-(void)setDataSource:(NSArray *)dataSource{
    _dataSource = dataSource;
    [self.collectionview reloadData];
    if (dataSource.count <= 9) {
        self.page_control.numberOfPages = dataSource.count;
    }
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.dataSource.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    ImagePreviewCell *cell=[collectionView dequeueReusableCellWithReuseIdentifier:@"ImagePreviewCell" forIndexPath:indexPath];
     
    cell.animated = self.index == indexPath.row && !self.scrollToGivenIndex;
    cell.animateFrame = self.animateFrame;
    cell.single_tap_gesture = self.single_tap_gesture;
    
    id photoModel = self.dataSource[indexPath.row];
    
    if ([photoModel isKindOfClass:[AssetPhotoModel class]]) {
        [cell assetModel:photoModel];
    }else{
        [cell webImage:photoModel];
    }
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView willDisplayCell:(UICollectionViewCell *)cell forItemAtIndexPath:(NSIndexPath *)indexPath{
     
    if (self.scrollToGivenIndex == NO) {
        [collectionView scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:self.index inSection:0] atScrollPosition:(UICollectionViewScrollPositionNone) animated:NO];
        
        if (indexPath.row == self.index) {
            self.scrollToGivenIndex = YES;
        }
    }
}

-(void)collectionView:(UICollectionView *)collectionView didEndDisplayingCell:(UICollectionViewCell *)cell forItemAtIndexPath:(NSIndexPath *)indexPath{
    [((ImagePreviewCell *)cell) resetZoomScale];
}

//滑动处理
-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    
    int index = self.collectionview.contentOffset.x/self.collectionview.frame.size.width;
    
    if (self.superCollectionview) { 
        [self.superCollectionview scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0] atScrollPosition:(UICollectionViewScrollPositionNone) animated:NO];
        UICollectionViewCell *cell = [self.superCollectionview cellForItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
        self.animateFrame = [self convertRect:cell.frame fromView:self.superCollectionview];
    }
    self.page_control.currentPage = index;
}

//手势处理
-(void)handlePan:(UIPanGestureRecognizer *)gesture{
        
    if (gesture.state == UIGestureRecognizerStateBegan) {
        
        self.gestureBeganLocation = [gesture locationInView:gesture.view];
        
    }else if (gesture.state == UIGestureRecognizerStateChanged){
         
        CGPoint location = [gesture locationInView:gesture.view];
        CGFloat horizontalDistance = location.x - self.gestureBeganLocation.x;
        CGFloat verticalDistance = location.y - self.gestureBeganLocation.y;
          
        if (verticalDistance > 0) {
            self.collectionview.scrollEnabled = NO;
            
            ImagePreviewCell *cell = [self currentCell];
            
            CGFloat ratio = ABS(verticalDistance)/(self.frame.size.height);
            CGFloat scale = MAX(1 - ratio, 0.45);
            CGFloat alpha = MAX(1 - ratio, 0.35);
            
            self.backgroundColor = [UIColor colorWithWhite:0 alpha:alpha];
              
            CGAffineTransform transform = CGAffineTransformMakeTranslation(horizontalDistance, verticalDistance);
            transform = CGAffineTransformScale(transform, scale, scale);
            cell.image_view.transform = transform;
        }
    }else if(gesture.state == UIGestureRecognizerStateEnded){
        self.collectionview.scrollEnabled = YES;
        
        CGPoint velocity = [gesture velocityInView:gesture.view];

        CGPoint location = [gesture locationInView:gesture.view];
        CGFloat verticalDistance = location.y - self.gestureBeganLocation.y;
        
        if (verticalDistance > 120 || velocity.y > 1000) { //大于120 判断成功
            
            ImagePreviewCell *cell = [self currentCell];
            
            [UIView animateWithDuration:0.2 animations:^{
                cell.image_view.frame = self.animateFrame;
                self.backgroundColor = [UIColor clearColor];
            } completion:^(BOOL finished) {
                [self removeFromSuperview];
            }];
        }else{
            [self resetPreview];
        }
    }else{
        [self resetPreview];
    }
}
 
- (void)resetPreview {
    ImagePreviewCell *cell = [self currentCell];
    [UIView animateWithDuration:0.2 animations:^{
        cell.image_view.transform = CGAffineTransformIdentity;
    }];
    self.backgroundColor = [UIColor blackColor];
}

-(ImagePreviewCell *)currentCell{ //移动到 哪个cell 了
    int index = self.collectionview.contentOffset.x/self.collectionview.frame.size.width;
    ImagePreviewCell *cell = (ImagePreviewCell *)[self.collectionview cellForItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
    return cell;
}

//获取处在 父视图  cell
-(PhotoThumbCell *)currentAlbumCell{
    int index = self.collectionview.contentOffset.x/self.collectionview.frame.size.width;
    
    [self.superCollectionview scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0] atScrollPosition:(UICollectionViewScrollPositionNone) animated:NO];
    PhotoThumbCell *cell = (PhotoThumbCell *)[self.superCollectionview cellForItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
    return cell;
}
 
//UIPanGestureRecognizer delegate
-(BOOL)gestureRecognizerShouldBegin:(UIPanGestureRecognizer *)gestureRecognizer{ //控制手势缩放
 
    ImagePreviewCell *cell = [self currentCell];
    CGFloat scale = cell.scrollview.zoomScale;
    if (scale > 1) {
        return NO;
    }
    CGPoint velocity = [gestureRecognizer velocityInView:self];
    if (velocity.y > 0 && fabs(velocity.y) - fabs(velocity.x) > 80) { //上下 滑动 ->y 必须取整
        return YES;
    }
    return NO;
}

//yes : pan手势有效 no :pan手势无效
-(BOOL)gestureRecognizer:(UIPanGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIPanGestureRecognizer *)otherGestureRecognizer{
      
    UIView *view = otherGestureRecognizer.view;
    if ([view isKindOfClass:[UIScrollView class]] && ((UIScrollView *)view).contentOffset.y <= 0) {
        return YES;
    }
    return NO;
}
 
@end
