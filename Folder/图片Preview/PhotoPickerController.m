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
#import "ImageCropController.h"
#import "InteractiveNavigationController.h"
#import "AssetAlbumModel.h"
#import "libavcodec/avcodec.h"
#import "libavformat/avformat.h""

@interface PhotoPickerController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

//@property (nonatomic, assign) BOOL enableSelect; //== 9 显示不可再选
@property (nonatomic, strong) NSArray *albumArray;
@property (nonatomic, strong) AssetAlbumModel *currentAlbum;
@property (nonatomic, strong) NSMutableArray *selectedAssetArray;
@property (weak, nonatomic) IBOutlet UIButton *sendBtn;
@property (weak, nonatomic) IBOutlet UIButton *previewBtn;

@property (nonatomic, strong) AlbumListView *album_list_view; //相册列表
@property (nonatomic, strong) UIAlertController *alertVC; //iCloud下载提示框
@end

@implementation PhotoPickerController

- (void)viewDidLoad {
    [super viewDidLoad];
      
    if (_max_select_count <= 0) {
        self.max_select_count = 1;
    }
    
    if (self.media_type <= PHAssetMediaTypeUnknown) {
        self.media_type = PHAssetMediaTypeImage;
    }
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"PhotoThumbCell" bundle:nil] forCellWithReuseIdentifier:@"PhotoThumbCell"];
     
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
     
    layout.sectionInset = UIEdgeInsetsMake(2, 2, 2, 2);
    layout.minimumLineSpacing = 2;
    layout.minimumInteritemSpacing = 2;
    self.collectionview.collectionViewLayout = layout;
    
    self.album_list_view = [[UINib nibWithNibName:@"AlbumListView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    
    __weak typeof(self) weakSelf = self;
    self.album_list_view.albumDidSelect = ^(AssetAlbumModel *album_model) {
        
        __strong typeof(self) self = weakSelf;
        self.currentAlbum = album_model;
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
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"未打开相册权限,是否去设置?" preferredStyle:(UIAlertControllerStyleAlert)];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
            [Toast showWithText:@"未授权相册权限" inView:nil];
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
        width = (width - 4 * 2)/3;
        return CGSizeMake(width, width);
    }else{
        width = (width - 5 * 2)/4;
        return CGSizeMake(width, width);
    }
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.currentAlbum.photoArray.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    PhotoThumbCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"PhotoThumbCell" forIndexPath:indexPath];
    AssetPhotoModel *asset_model = self.currentAlbum.photoArray[indexPath.row];
    
    if (self.selectedAssetArray.count < _max_select_count) {
        cell.enableSelect = YES;
    }else{
        cell.enableSelect = NO;
    }
     
    [cell fill_view:asset_model];
    
    cell.check_btn.tag = indexPath.row;
    [cell.check_btn addTarget:self action:@selector(checkBtnDidClicked:) forControlEvents:(UIControlEventTouchUpInside)];
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (self.media_type == PHAssetMediaTypeImage) { //image
        
        UICollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
        CGRect cellFrame =  [self.view convertRect:cell.frame fromView:collectionView];
        ImagePreview *preview_view = [ImagePreview showWithArray:self.currentAlbum.photoArray originalAnimationFrame:cellFrame index:indexPath.row];
        preview_view.superCollectionview = self.collectionview;

    }else{ //video
        
        AssetPhotoModel *asset_model = self.currentAlbum.photoArray[indexPath.row];
        UICollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
        CGRect frame = [self.view convertRect:cell.frame fromView:self.collectionview];
        [VideoPlayerView showWithAsset:asset_model originalAnimationFrame:frame];
    }
}

-(void)checkBtnDidClicked:(UIButton *)sender{
    
    NSInteger index = sender.tag;
    
    AssetPhotoModel *asset_model = self.currentAlbum.photoArray[index];
    
    if ([self.selectedAssetArray containsObject:asset_model]) {
        asset_model.isSelected = NO;
        [self.selectedAssetArray removeObject:asset_model]; //remove
    }else{
        
        if (self.selectedAssetArray.count < self.max_select_count) {
            asset_model.showSelectAnimation = YES;
            asset_model.isSelected = YES;
            [self.selectedAssetArray addObject:asset_model]; //add
        }else{
            asset_model.isSelected = NO;
            NSString *title = [NSString stringWithFormat:@"只能选择 %zd 个图片",self.max_select_count];
            [Toast showWithText:title inView:nil];
        }
    }
    
    for (AssetPhotoModel *asset_model in self.selectedAssetArray) { //设置 index
        asset_model.index = [self.selectedAssetArray indexOfObject:asset_model] + 1 ;
    }
    
    //buttons 状态
    if (self.selectedAssetArray.count > 0) { //已选择
        
        NSString *title = [NSString stringWithFormat:@"确认(%zd)",self.selectedAssetArray.count];
        self.sendBtn.titleLabel.text = title;
        [self.sendBtn setTitle:title forState:(UIControlStateNormal)];
        
        self.sendBtn.enabled = YES;
        self.previewBtn.enabled = YES;
        [self.sendBtn setBackgroundColor:[UIColor colorWithRed:57/255.0 green:129/255.0 blue:136/255.0 alpha:1]];
        [self.sendBtn setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)]; //白色
        [self.previewBtn setTitleColor:[UIColor blackColor] forState:(UIControlStateNormal)];//黑色
    }else{ //count == 0
        
        self.sendBtn.enabled = NO;
        self.previewBtn.enabled = NO;
        NSString *title = @"确认";
        self.sendBtn.titleLabel.text = title;
        [self.sendBtn setTitle:title forState:(UIControlStateNormal)];
        
        [self.sendBtn setBackgroundColor:[UIColor groupTableViewBackgroundColor]];
        [self.sendBtn setTitleColor:[UIColor lightGrayColor] forState:(UIControlStateNormal)];
        [self.previewBtn setTitleColor:[UIColor lightGrayColor] forState:(UIControlStateNormal)];
    }
    [self.collectionview reloadData];
}

- (IBAction)showAlbumList:(id)sender {
    
    self.album_list_view.frame = self.collectionview.frame;
    
    if (self.album_list_view.isShowing) {
        [self.album_list_view hideAnimated];
    }else{
        [self.view insertSubview:self.album_list_view aboveSubview:self.collectionview];
        [self.album_list_view showAnimated];
    }
}

- (IBAction)doPreview:(id)sender {
    
    if (self.media_type == PHAssetMediaTypeVideo) {
        return;
    }
    NSInteger index = [self.currentAlbum.photoArray indexOfObject:self.selectedAssetArray.firstObject];
    
    UICollectionViewCell *cell = [self.collectionview cellForItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
    
    CGRect cellFrame =  [self.view convertRect:cell.frame fromView:self.collectionview];
        
    ImagePreview *preview_view = [ImagePreview showWithArray:self.selectedAssetArray originalAnimationFrame:cellFrame index:0];
    preview_view.superCollectionview = self.collectionview;

}

- (IBAction)next_step:(id)sender {
    
    if (self.selectedAssetArray.count == 0) { //none
        return;
    }
    
    if (self.media_type == PHAssetMediaTypeVideo) {
        
        AssetPhotoModel *asset_model = self.selectedAssetArray.firstObject;
        
        
        //----
        AVFormatContext *fmt ;
        avformat_open_input(&fmt, asset_model.videoURL.absoluteString.UTF8String, NULL, NULL);
        
        fmt->streams[0];
        fmt->streams[1];

        AVCodecContext *ctx = avcodec_alloc_context3(NULL);
        
        avcodec_open2(ctx, NULL, NULL);
        //----end
        
        if (asset_model.videoURL == nil) {
             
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
            [PHAssetUtils requestVideoURL:asset_model.asset completion:^(AVURLAsset *asset, NSDictionary *info) {
                
                NSError *error = info[PHImageErrorKey];
                if (error == nil && asset) {
                    asset_model.videoURL = asset.URL;
                    [self next_step:nil];
                }else{
                    [Toast showWithText:error.localizedDescription inView:self.view];
                }
            }];
        }else if (asset_model.bigImage == nil){
            
            [PHAssetUtils requestImageForAsset:asset_model.asset completion:^(UIImage *image, NSDictionary *info) {
                
                if (image) {
                    asset_model.bigImage = image;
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
    int downloaded_from_iCloud = 0; //从iCloud下载完成的数量
    
    for (int i = 0 ; i < self.selectedAssetArray.count; i++) {
        
        AssetPhotoModel *asset_model = self.selectedAssetArray[i];
        if (asset_model.bigImage == nil) {
            
            [self request_image:asset_model]; //从 iCloud 下载
            should_dismiss = NO;
        }else{
            downloaded_from_iCloud ++;
        }
    }
    
    if (should_dismiss) { // 选中的大图,已经全部从iCloud获取 finish
        [self completion];
    }else{
        NSString *msg = [NSString stringWithFormat:@"正在从iCloud下载,请稍等(%d/%zd)",downloaded_from_iCloud,self.selectedAssetArray.count];
        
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
    
    if (CGSizeEqualToSize(CGSizeZero, self.crop_size) == NO) {
        
        ImageCropController *vc = [[ImageCropController alloc]init];
        
        vc.crop_size = self.crop_size;
        vc.selectedAsset = self.selectedAssetArray.firstObject;
        vc.pickCompletion = self.pickCompletion;
        
        if (self.alertVC) {
            [self.alertVC dismissViewControllerAnimated:NO completion:^{
                [self.navigationController pushViewController:vc animated:YES];
            }];
        }else{
            [self.navigationController pushViewController:vc animated:YES];
        }

        return;
    }
    
    if (self.alertVC) {
        [self.alertVC dismissViewControllerAnimated:NO completion:^{
            self.alertVC = nil;
            [self dismissVC:nil];
        }];
    }else{
        [self dismissVC:nil];
    }
    if (self.pickCompletion) {
        self.pickCompletion(self.selectedAssetArray);
        self.pickCompletion = nil;
    }
}

-(NSMutableArray *)selectedAssetArray{
    if (_selectedAssetArray == nil) {
        _selectedAssetArray = [NSMutableArray new];
    }
    return _selectedAssetArray;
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
