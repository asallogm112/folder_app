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
@property (nonatomic, assign) CGRect originalAnimationFrame;
@property (nonatomic, assign) NSInteger index; //初始 index

@property (nonatomic, assign) CGRect imageBeganFrame;
@property (nonatomic, assign) CGPoint gestureBeganLocation;

@property (nonatomic, assign) BOOL scrolledToGivenIndex; //用于初始化 移动到指定index
@property (weak, nonatomic) IBOutlet UIPageControl *page_control;
@property (nonatomic, strong) NSArray *imageDicArray;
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
    
    //点击自身, removeFromSuperview
    UITapGestureRecognizer *single_tap_gesture = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(hideAnimated)];
    [self addGestureRecognizer:single_tap_gesture];
    self.single_tap_gesture = single_tap_gesture;
}

+(instancetype)showWithArray:(NSArray *)imageDicArray originalAnimationFrame:(CGRect)originalAnimationFrame index:(NSInteger)index{
    
    ImagePreview *view = [[UINib nibWithNibName:@"ImagePreview" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;

    view.index = index;
    view.originalAnimationFrame = originalAnimationFrame;
    view.imageDicArray = imageDicArray;
    [UIApplication.sharedApplication.keyWindow addSubview:view];

    return view;
}

-(void)setImageDicArray:(NSArray *)imageDicArray{
    _imageDicArray = imageDicArray;
    [self.collectionview reloadData];
    if (imageDicArray.count <= 9) {
        self.page_control.numberOfPages = imageDicArray.count;
    }
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.imageDicArray.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    ImagePreviewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ImagePreviewCell" forIndexPath:indexPath];
     
    if (CGRectEqualToRect(CGRectZero, self.originalAnimationFrame) == NO) {
        cell.originalAnimationFrame = self.originalAnimationFrame;
        cell.showAnimated = self.index == indexPath.row;
    }
    cell.single_tap_gesture = self.single_tap_gesture;
    
    id photoModel = self.imageDicArray[indexPath.row];
    
    if ([photoModel isKindOfClass:[AssetPhotoModel class]]) {
        [cell assetImage:photoModel];
    }else{
        [cell webImage:photoModel];
    }
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView willDisplayCell:(UICollectionViewCell *)cell forItemAtIndexPath:(NSIndexPath *)indexPath{

    if (self.scrolledToGivenIndex == NO) {
        
        [collectionView scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:self.index inSection:0] atScrollPosition:(UICollectionViewScrollPositionRight) animated:NO];
        
        if (indexPath.row == self.index) {
            self.scrolledToGivenIndex = YES;
        }
    }
}

//滑动处理
-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    
    int index = self.collectionview.contentOffset.x/self.collectionview.frame.size.width;
    self.page_control.currentPage = index;
    
    if (self.superCollectionview && [self.superCollectionview numberOfSections] <= 1) {

        [self.superCollectionview scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0] atScrollPosition:UICollectionViewScrollPositionNone animated:NO];
        
        UICollectionViewCell *cell = [self.superCollectionview cellForItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
        if (cell) {
            self.originalAnimationFrame = [self convertRect:cell.frame fromView:self.superCollectionview];
        }
    }
}

//手势处理
-(void)handlePan:(UIPanGestureRecognizer *)gesture{
        
    if (gesture.state == UIGestureRecognizerStateBegan) {
        
        ImagePreviewCell *cell = [self currentCell];
        self.imageBeganFrame = cell.image_view.frame;
        self.gestureBeganLocation = [gesture locationInView:gesture.view];
        
    }else if (gesture.state == UIGestureRecognizerStateChanged){
         
        CGPoint location = [gesture locationInView:gesture.view];
        CGFloat horizontalDistance = location.x - self.gestureBeganLocation.x;
        CGFloat verticalDistance = location.y - self.gestureBeganLocation.y;
        
        if (verticalDistance > 0) {
            self.collectionview.scrollEnabled = NO;
            
            ImagePreviewCell *cell = [self currentCell];
            
            CGFloat ratio = ABS(verticalDistance)/(self.frame.size.height); //ratio
            
            CGFloat scale = MAX(1 - ratio, 0.45); //scale
            CGFloat alpha = MAX(1 - ratio, 0.35); //alpha
            
            self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:alpha];
            
            CGFloat width = self.imageBeganFrame.size.width * scale;
            CGFloat height = self.imageBeganFrame.size.height * scale;
            
            CGFloat x = self.imageBeganFrame.origin.x + horizontalDistance;
            CGFloat y = self.imageBeganFrame.origin.y + verticalDistance;
            
            x += (self.imageBeganFrame.size.width - width) / 2;
            
            cell.image_view.frame = CGRectMake(x, y, width, height);
        }
        
    }else if(gesture.state == UIGestureRecognizerStateEnded){
        
        self.collectionview.scrollEnabled = YES;
        
        CGPoint velocity = [gesture velocityInView:gesture.view];

        CGPoint location = [gesture locationInView:gesture.view];
        CGFloat verticalDistance = location.y - self.gestureBeganLocation.y;
        
        if (verticalDistance > 120 || velocity.y > 1000) { //大于120 判断成功
            
            [self hideAnimated];
        }else{
            [self resetToShow];
        }
    }else{
        [self resetToShow];
    }
}
 
- (void)resetToShow {
    
    ImagePreviewCell *cell = [self currentCell];
    
    [UIView animateWithDuration:0.2 animations:^{
        cell.image_view.frame = self.imageBeganFrame;
    }];
    self.backgroundColor = [UIColor blackColor];
}

-(void)hideAnimated{ //todo, transform
    
    ImagePreviewCell *cell = [self currentCell];
    [cell.scrollview setZoomScale:1.0 animated:NO]; //当前图片可能被放大
    
    if (CGRectEqualToRect(CGRectZero, self.originalAnimationFrame)) { //没有设置 originalAnimationFrame
        [self removeFromSuperview];
    }
    else{
        
        [UIView animateWithDuration:0.2 animations:^{
            
            cell.image_view.frame = self.originalAnimationFrame;

            self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.1];
            
        } completion:^(BOOL finished) {
            [self removeFromSuperview];
        }];
    }
}

-(ImagePreviewCell *)currentCell{ //移动到 哪个cell 了
    int index = self.collectionview.contentOffset.x / self.collectionview.frame.size.width;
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

//return yes : pan手势有效, return no : pan手势无效
-(BOOL)gestureRecognizer:(UIPanGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIPanGestureRecognizer *)otherGestureRecognizer{
      
    UIView *view = otherGestureRecognizer.view;
    if ([view isKindOfClass:[UIScrollView class]] && ((UIScrollView *)view).contentOffset.y <= 0) {
        return YES;
    }
    return NO;
}
 
@end
