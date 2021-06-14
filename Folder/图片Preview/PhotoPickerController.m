//
//  PhotoPickerController.m
//  Nearby
//
//  Created by chen on 2020/3/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "PhotoPickerController.h"
#import "PhotoThumbCell.h"
#import "AlbumListView.h"
#import "ImagePreview.h"
#import "Toast.h"
#import "PHAssetUtils.h"
#import "ProgressView.h"
#import "Utils.h"
#import "VideoPlayerView.h"
#import "AlignLeftFlowLayout.h"

@interface PhotoPickerController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

//@property (nonatomic, assign) BOOL enableSelect; //== 9 显示不可再选
@property (nonatomic, strong) NSArray *albumArray;
@property (nonatomic, strong) AssetAlbumModel *currentAlbum;
@property (nonatomic, strong) NSMutableArray *selectedPhotos;
@property (weak, nonatomic) IBOutlet UIButton *sendBtn;
@property (weak, nonatomic) IBOutlet UIButton *previewBtn;

@property (nonatomic, strong) AlbumListView *album_list_view; //相册列表
@property (nonatomic, strong) UIAlertController *alertVC; //iCloud下载提示框
@end

@implementation PhotoPickerController

- (void)viewDidLoad {
    [super viewDidLoad];
      
    self.max_select_count = 1;
    
    if (self.media_type == PHAssetMediaTypeUnknown) {
        self.media_type = PHAssetMediaTypeImage;
    }
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"PhotoThumbCell" bundle:nil] forCellWithReuseIdentifier:@"PhotoThumbCell"];
     
    UICollectionViewFlowLayout *layout=[[UICollectionViewFlowLayout alloc]init];
     
    layout.sectionInset = UIEdgeInsetsMake(2, 2, 2, 2);
    layout.minimumLineSpacing = 2;
    layout.minimumInteritemSpacing = 2;
    self.collectionview.collectionViewLayout = layout;
    
    self.album_list_view = [[UINib nibWithNibName:@"AlbumListView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    __weak typeof(self) weakSelf = self;
    self.album_list_view.albumDidSelect = ^(AssetAlbumModel *model) {
        __strong typeof(self) self = weakSelf;
        self.currentAlbum = model;
        [self.collectionview reloadData];
    };
     
    [self authorizationStatus];
}

-(void)authorizationStatus{
    
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    
    if (status == PHAuthorizationStatusAuthorized) {
        
        self.albumArray = [PHAssetUtils getAllAlbums:self.media_type];
        self.currentAlbum = self.albumArray.firstObject;
        self.album_list_view.dataSource = self.albumArray;
        [self.collectionview reloadData];
        
    }else if (status == PHAuthorizationStatusNotDetermined){
        [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self authorizationStatus];
            });
        }];
    }else{
        UIAlertController *alert=[UIAlertController alertControllerWithTitle:@"提示" message:@"未打开相册权限,是否去设置?" preferredStyle:(UIAlertControllerStyleAlert)];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
            [self dismissVC:nil];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"去设置" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    if (self.media_type == PHAssetMediaTypeVideo) {
        width = (width - 4*2)/3;
        return CGSizeMake(width, width);
    }else{
        width = (width - 5*2)/4;
        return CGSizeMake(width, width);
    }
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.currentAlbum.photos.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    PhotoThumbCell *cell=[collectionView dequeueReusableCellWithReuseIdentifier:@"PhotoThumbCell" forIndexPath:indexPath];
    AssetPhotoModel *photoModel = self.currentAlbum.photos[indexPath.row];
    
    if (self.selectedPhotos.count < self.max_select_count) {
        cell.enableSelect = true;
    }else{
        cell.enableSelect = false;
    }
    cell.enableSelect = NO;
     
    cell.photoModel = photoModel;
    
    cell.checkBtn.tag = indexPath.row;
    [cell.checkBtn addTarget:self action:@selector(checkBtnDidClicked:) forControlEvents:(UIControlEventTouchUpInside)];
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (self.media_type == PHAssetMediaTypeImage) { //image
        
        UICollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
        CGRect cellFrame =  [self.view convertRect:cell.frame fromView:collectionView];
        ImagePreview *preview_view = [ImagePreview showArray:self.currentAlbum.photos animateFrame:cellFrame index:indexPath.row];
        preview_view.superCollectionview = self.collectionview;

    }else{ //video
        
        AssetPhotoModel *model = self.currentAlbum.photos[indexPath.row];
        UICollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
        CGRect frame = [self.view convertRect:cell.frame fromView:self.collectionview];
        [VideoPlayerView showWithAsset:model animateFrame:frame];
    }
}

-(void)checkBtnDidClicked:(UIButton *)sender{
    NSInteger index = sender.tag;
    
    AssetPhotoModel *model = self.currentAlbum.photos[index];
    
    if (self.media_type == PHAssetMediaTypeVideo) {
        if (self.selectedPhotos.count && model.isSelected == NO) {
            [Toast showWithText:@"只能选择1个视频" inView:nil];
            return;
        }
    }
    
    if (self.selectedPhotos.count == 9 && model.isSelected == NO) {
        [Toast showWithText:@"只能选择9个图片" inView:nil];
        return;
    }
    
    model.isSelected = !model.isSelected;
    
    if (model.isSelected) {
        model.showAnimation = YES;
        [self.selectedPhotos addObject:model]; //add
    }else{
        model.index = -1;
        [self.selectedPhotos removeObject:model]; //remove
    }
    
    for (AssetPhotoModel *item in self.selectedPhotos) {
        item.index = [self.selectedPhotos indexOfObject:item] + 1 ;
    }
    
    //buttons 状态
    if (self.selectedPhotos.count) { //已选择
        NSString *title = [NSString stringWithFormat:@"确认(%zd)",self.selectedPhotos.count];
        self.sendBtn.titleLabel.text=title;
        [self.sendBtn setTitle:title forState:(UIControlStateNormal)];
        
        if (self.selectedPhotos.count == 1) {
            self.sendBtn.enabled = YES;
            self.previewBtn.enabled = YES;
            [self.sendBtn setBackgroundColor:[UIColor systemGreenColor]];
            [self.sendBtn setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)]; //白色
            [self.previewBtn setTitleColor:[UIColor blackColor] forState:(UIControlStateNormal)];//黑色
        }
    }else{ //count == 0
        self.sendBtn.enabled = NO;
        self.previewBtn.enabled = NO;
        NSString *title = @"确认";
        self.sendBtn.titleLabel.text = title;
        [self.sendBtn setTitle:title forState:(UIControlStateNormal)];
        [self.sendBtn setTitleColor:[UIColor lightGrayColor] forState:(UIControlStateNormal)];
        [self.sendBtn setBackgroundColor:[UIColor groupTableViewBackgroundColor]];
        [self.previewBtn setTitleColor:[UIColor lightGrayColor] forState:(UIControlStateNormal)];
    }
    [self.collectionview reloadData];
}

- (IBAction)showAlbumList:(id)sender {
    
    self.album_list_view.frame = self.collectionview.frame;
    
    if (self.album_list_view.isShown) {
        [self.album_list_view hideAnimated];
    }else{
        [self.view insertSubview:self.album_list_view aboveSubview:self.collectionview];
        [self.album_list_view showAnimated];
    }
}

- (IBAction)preview:(id)sender {
    
    if (self.media_type == PHAssetMediaTypeVideo) {
        return;
    }
    NSInteger index = [self.currentAlbum.photos indexOfObject:self.selectedPhotos.firstObject];
    
    UICollectionViewCell *cell = [self.collectionview cellForItemAtIndexPath:[NSIndexPath indexPathWithIndex:index]];
    
    CGRect cellFrame =  [self.view convertRect:cell.frame fromView:self.collectionview];
        
    ImagePreview *preview_view = [ImagePreview showArray:self.selectedPhotos animateFrame:cellFrame index:0];
    preview_view.superCollectionview = self.collectionview;

}

- (IBAction)next_step:(id)sender {
        
    if (self.media_type == PHAssetMediaTypeVideo) {
        
        AssetPhotoModel *model = self.selectedPhotos[0];
        if (model.videoURL == nil) {
             
            NSString *msg = [NSString stringWithFormat:@"正在从iCloud下载,请稍等"];
            if (self.alertVC) {
                self.alertVC.title = msg;
            }else{
                self.alertVC = [UIAlertController alertControllerWithTitle:msg message:nil preferredStyle:(UIAlertControllerStyleAlert)];
                [self.alertVC addAction:[UIAlertAction actionWithTitle:@"关闭" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                    self.alertVC = nil;
                }]];
                [self presentViewController:self.alertVC animated:YES completion:nil];
            }
            //从iCloud 开始下载
            [PHAssetUtils requestVideoURL:model.asset completion:^(AVURLAsset *asset, NSDictionary *info) {
                
                NSError *error = info[PHImageErrorKey];
                if (error == nil && asset) {
                    model.videoURL = asset.URL;
                    [self next_step:nil];
                }else{
                    [Toast showWithText:error.localizedDescription inView:self.view];
                }
            }];
        }else if (model.bigImage == nil){
            
            [PHAssetUtils requestImageForAsset:model.asset completion:^(UIImage *image, NSDictionary *info) {
                if (image) {
                    model.bigImage = image;
                    [self next_step:nil];
                }
            }];
        }else{
            [self completion];
        }
        return; //media type = video, 返回
    }
    
    //media type = image, begin
    BOOL should_dismiss = YES;
    int downloaded_from_icloud = 0; //从iCloud下载完成的数量
    
    for (int i = 0 ; i < self.selectedPhotos.count; i++) {
        
        AssetPhotoModel *model = self.selectedPhotos[i];
        if (model.bigImage == nil) {
            
            [self request_image:model]; //从 icloud 下载
            should_dismiss = NO;
        }else{
            downloaded_from_icloud ++;
        }
    }
    
    if (should_dismiss) { // 选中的大图,已经全部从iCloud获取 finish
        [self completion];
    }else{
        NSString *msg = [NSString stringWithFormat:@"正在从iCloud下载,请稍等(%d/%zd)",downloaded_from_icloud,self.selectedPhotos.count];
        
        if (self.alertVC) {
            self.alertVC.title = msg;
        }else{
            self.alertVC = [UIAlertController alertControllerWithTitle:msg message:nil preferredStyle:(UIAlertControllerStyleAlert)];
            [self.alertVC addAction:[UIAlertAction actionWithTitle:@"关闭" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
                self.alertVC = nil;
            }]];
            [self presentViewController:self.alertVC animated:YES completion:nil];
        }
    }
}

-(void)completion{
    
    if (CGRectIsNull(self.crop_rect) || CGRectIsEmpty(self.crop_rect)) {
        
        return;
    }
    
    if (self.didSelectPhotos) {
        self.didSelectPhotos(self.selectedPhotos);
        self.didSelectPhotos = nil;
    }
    
    if (self.alertVC) {
        [self.alertVC dismissViewControllerAnimated:NO completion:^{
            self.alertVC = nil;
            [self dismissVC:nil];
        }];
    }else{
        [self dismissVC:nil];
    }
}

-(NSMutableArray *)selectedPhotos{
    if (_selectedPhotos == nil) {
        _selectedPhotos = [NSMutableArray new];
    }
    return _selectedPhotos;
}

-(void)request_image:(AssetPhotoModel *)photo_model{
      
    [PHAssetUtils requestImageForAsset:photo_model.asset completion:^(UIImage * _Nonnull image, NSDictionary * _Nonnull info) {
        
        photo_model.bigImage = image;
        if (self.alertVC) {
            [self next_step:nil];
        }
    }];
}

- (IBAction)dismissVC:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}
@end
