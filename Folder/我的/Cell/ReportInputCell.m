//
//  ReportInputCell.m
//  Folder
//
//  Created by chen on 2021/5/23.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "ReportInputCell.h"
#import "ImageCollectionCell.h"
#import "AssetAlbumModel.h"
#import "PhotoPickerController.h"
#import "ImagePreview.h"
#import "InteractiveNavigationController.h"

@interface ReportInputCell ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout,UITextViewDelegate,UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UILabel *placeholder;

@property (strong, nonatomic) NSMutableArray *photoArray;
@end

@implementation ReportInputCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ImageCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"ImageCollectionCell"];
    
    CGFloat screen_width = UIScreen.mainScreen.bounds.size.width;
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    layout.minimumInteritemSpacing = 8;
    
    CGFloat item_width = screen_width - 15 * 2 - 3 * layout.minimumInteritemSpacing;
    item_width = item_width /4 ;
    
    layout.itemSize = CGSizeMake(item_width, item_width);
    
    self.collectionview.collectionViewLayout = layout;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    if (self.photoArray.count >= 4) {
        return 4;
    }
    return self.photoArray.count + 1;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    ImageCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ImageCollectionCell" forIndexPath:indexPath];
    
    if (indexPath.row == self.photoArray.count) {
        
        cell.image_view.image = [UIImage imageNamed:@"post_add"];
    }else{
        AssetPhotoModel *phone = self.photoArray[indexPath.row];
        
        cell.image_view.image = phone.bigImage;
    }
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == self.photoArray.count) {
        
        PhotoPickerController *vc = [[PhotoPickerController alloc]init];
        vc.max_select_count = 4 - self.photoArray.count;

        InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
        
        UIViewController *rootVC = UIApplication.sharedApplication.keyWindow.rootViewController;
        [rootVC presentViewController:navi animated:YES completion:nil];
        
        vc.pickCompletion = ^(NSArray<AssetPhotoModel *> *photoArray) {
            
            [self.photoArray addObjectsFromArray:photoArray];
            [self.collectionview reloadData];
        };
    }else{
        UIViewController *vc = UIApplication.sharedApplication.keyWindow.rootViewController;
        
        ImageCollectionCell *cell = (id)[collectionView cellForItemAtIndexPath:indexPath];
        CGRect originalAnimationFrame = [vc.view convertRect:cell.image_view.frame fromView:cell];
        ImagePreview *view = [ImagePreview showWithArray:self.photoArray originalAnimationFrame:originalAnimationFrame index:indexPath.row];
        view.superCollectionview = self.collectionview;
    }
}

-(void)textViewDidChange:(UITextView *)textView{
    if (textView.text.length > 0) {
        self.placeholder.hidden = YES;
    }else{
        self.placeholder.hidden = NO;
    }
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
     
    NSString *text = textField.text;
    if ([@"" isEqualToString:string]) { //点击了 删除 键
        
        if ([text hasSuffix:@" "]) { //电话号码 数字之间 间隔
            textField.text = [text stringByReplacingCharactersInRange:NSMakeRange(text.length -1, 1) withString:@""];
        }
        return YES;
    }
    if (text.length == 3) {
        textField.text = [text stringByAppendingString:@" "];
    }else if (text.length == 8){
        textField.text = [text stringByAppendingString:@" "];
    }else if (text.length >= 13) {
        return NO;
    }
    return YES;
}

-(NSMutableArray *)photoArray{
    if (_photoArray == nil) {
        _photoArray = [NSMutableArray new];
    }
    return _photoArray;
}
@end
