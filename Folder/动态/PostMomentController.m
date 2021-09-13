//
//  PostMomentController.m
//  Folder
//
//  Created by chen on 2020/4/2.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "PostMomentController.h"
#import "PostInputCell.h"
#import "ImageCollectionCell.h"
#import "PostLocationCell.h"
#import "InteractiveNavigationController.h"
#import "PhotoPickerController.h"
#import "PoiViewController.h"
#import "HttpClient.h"
#import "Utils.h"
#import "UserEntity.h"
#import "Toast.h"
#import "PostStickTopCell.h"
#import "AssetAlbumModel.h"
#import "AlignLeftFlowLayout.h"
#import "VideoExport.h"
#import <CoreServices/CoreServices.h>

@interface PostMomentController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (nonatomic, strong) NSMutableArray *selected_asset_array;

@property (nonatomic, strong) UITextView *title_field;
@property (weak, nonatomic) IBOutlet UIButton *publish_btn;
 
@property (nonatomic, strong) BMKPoiInfo *poi;
@property (nonatomic, assign) BOOL isRequesting; //是否正在发布中...
@property (nonatomic, assign) BOOL sticky_on_top;
@property (nonatomic, assign) PHAssetMediaType selected_media_type;

@end

@implementation PostMomentController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"PostInputCell" bundle:nil] forCellWithReuseIdentifier:@"PostInputCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"ImageCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"ImageCollectionCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"PostLocationCell" bundle:nil] forCellWithReuseIdentifier:@"PostLocationCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"PostStickTopCell" bundle:nil] forCellWithReuseIdentifier:@"PostStickTopCell"];
    
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc] init];
    layout.minimumLineSpacing = 8;
    layout.minimumInteritemSpacing = 5;
    layout.sectionInset = UIEdgeInsetsMake(15, 30, 0, 30);
    self.collectionview.collectionViewLayout = layout;
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textFieldDidChange) name:UITextViewTextDidChangeNotification object:nil];
    
}
 
-(CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section{
    if (section == [self numberOfSectionsInCollectionView:collectionView] - 1) {
        return 0;
    }
    return 5;
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    return 3;
}
 
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    if (section == 1) { //图片
        if (self.selected_media_type == PHAssetMediaTypeVideo) { //video
            return 1;
        }
        return self.selected_asset_array.count >= 9 ? 9: self.selected_asset_array.count + 1;
    }
    else if (section == [self numberOfSectionsInCollectionView:collectionView] -1){ //位置 , 置顶
        return 2;
    }
    return 1;
}
 
-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    NSInteger section = indexPath.section;
    
    if (section == 0) { //input field
        
        width = width - 30 * 2;
        return CGSizeMake(width, 100);
        
    }else if (section == 1){ //image + video
        
        if (self.selected_media_type == PHAssetMediaTypeVideo) { //video
            AssetPhotoModel *model = self.selected_asset_array[indexPath.row];
            
            CGFloat aspect_ration = model.asset.pixelWidth / (CGFloat)model.asset.pixelHeight;
            CGFloat max_width = width - 30 * 2;
            CGFloat max_height = max_width;
            if (aspect_ration > 1) { //宽 > 高 aspect_ration > 1
                return CGSizeMake(max_width, max_width / aspect_ration);
            }
            else{ //宽 < 高 aspect_ration < 1
                return CGSizeMake(max_height - 40,max_height - 40);
            }
        }else{
            return CGSizeMake((width - 30 - 30 - 5*2)/3, (width - 30 - 30 - 5*2)/3); //image
        }
    }
    width = width - 60;
    return CGSizeMake(width, 50);//info
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSInteger section = indexPath.section;
    NSInteger row = indexPath.row;
    if (section == 0) {
        PostInputCell *cell=[collectionView dequeueReusableCellWithReuseIdentifier:@"PostInputCell" forIndexPath:indexPath];
        self.title_field = cell.title_field;
        
        NSDateFormatter *fmt= [NSDateFormatter new];
        fmt.dateFormat = @"yyyy-MM-dd hh:mm:ss";
        self.title_field.text = [fmt stringFromDate:[NSDate new]];
        
        return cell;
    }
    else if (section == 1){
        
        ImageCollectionCell *cell=[collectionView dequeueReusableCellWithReuseIdentifier:@"ImageCollectionCell" forIndexPath:indexPath];
        
        cell.delete_btn.tag = indexPath.row;
        [cell.delete_btn addTarget:self action:@selector(delete_item:) forControlEvents:(UIControlEventTouchUpInside)];
        cell.play_btn.hidden = YES;
        cell.delete_btn.hidden = NO;
        
        if (self.selected_media_type == PHAssetMediaTypeVideo) {
            AssetPhotoModel *model = self.selected_asset_array.firstObject;
            cell.image_view.image = model.bigImage ? : [UIImage imageNamed:@"post_add"];
            cell.play_btn.hidden = NO;
            return cell;
        }
        
        if (self.selected_asset_array.count < 9 && row == [collectionView numberOfItemsInSection:section] - 1) {
             cell.delete_btn.hidden = YES;
             cell.image_view.image = [UIImage imageNamed:@"post_add"];
        }else{
            AssetPhotoModel *model = self.selected_asset_array[row];
            cell.image_view.image = model.bigImage;
        }
        return cell;
    }else{
        
        if (indexPath.row == 0) {
            
            PostLocationCell *cell=[collectionView dequeueReusableCellWithReuseIdentifier:@"PostLocationCell" forIndexPath:indexPath];
            if (self.poi) {
                cell.poi_label.text = [NSString stringWithFormat:@"%@·%@",self.poi.area,self.poi.name];
                cell.poi_label.textColor=[UIColor systemGreenColor];
            }else{
                cell.poi_label.text = @"所在位置";
                cell.poi_label.textColor=[UIColor blackColor];
            }
            return cell;
        }else{
            PostStickTopCell *cell=[collectionView dequeueReusableCellWithReuseIdentifier:@"PostStickTopCell" forIndexPath:indexPath];
            
            [cell.switch_btn addTarget:self action:@selector(stick_to_top:) forControlEvents:(UIControlEventTouchUpInside)];
            return cell;
        }
    }
    return [UICollectionViewCell new];
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    [self.view endEditing:YES];
    if (self.isRequesting) {
        return;
    }
    
    if (indexPath.section == 1) { //点击 +
        
        if (self.selected_media_type == PHAssetMediaTypeImage) {
             
            if (self.selected_asset_array.count < 9 && indexPath.row == [collectionView numberOfItemsInSection:1] - 1) { // 点击 +
                
                PhotoPickerController *vc = [[PhotoPickerController alloc]init];
                vc.max_select_count = 9 - self.selected_asset_array.count;
                vc.media_type = self.selected_media_type;
                
                vc.selectAssetsBlock = ^(NSArray * _Nonnull assetArray) {
                    
                    AssetPhotoModel *model = assetArray.firstObject;
                    self.selected_media_type = model.asset.mediaType;
                    [self.selected_asset_array addObjectsFromArray:assetArray];
                    [self.collectionview reloadData];
                    [self textFieldDidChange];
                };
                
                InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
                [self presentViewController:navi animated:YES completion:nil];
            }
            else{ //点击图片item
                UICollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
                
                CGRect cellFrame =  [self.view convertRect:cell.frame fromView:collectionView];
                
                ImagePreview *view = [ImagePreview showImageDicArray:self.selected_asset_array originalAnimationFrame:cellFrame index:indexPath.row];
                view.superCollectionview = collectionView;
            }
        }else if (self.selected_media_type == PHAssetMediaTypeVideo){
            
            UICollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
             
            CGRect frame = [self.view convertRect:cell.frame fromView:self.collectionview];
            
            AssetPhotoModel *model = self.selected_asset_array.firstObject;
            [VideoPlayerView showWithImage:model.bigImage videoURL:model.videoURL originalAnimationFrame:frame];
            
        }else{
            PhotoPickerController *vc = [[PhotoPickerController alloc]init];
            vc.media_type = PHAssetMediaTypeImage;
            
            AlertActionSheet *view = [AlertActionSheet show];
            [view addAction:@"照片" handler:^{
                
                vc.max_select_count = 9 - self.selected_asset_array.count;
                vc.media_type = PHAssetMediaTypeImage;
                InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
                [self presentViewController:navi animated:YES completion:nil];
            }];
            
            [view addAction:@"视频" handler:^{
                
                vc.media_type = PHAssetMediaTypeVideo;
                InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
                [self presentViewController:navi animated:YES completion:nil];
            }];
            
            [view addAction:@"相机" handler:^{
                UIImagePickerController *vc = [[UIImagePickerController alloc]init];
                vc.delegate = self;
                vc.videoQuality = UIImagePickerControllerQualityTypeIFrame1280x720;
                vc.modalPresentationStyle = UIModalPresentationFullScreen;
                vc.sourceType = UIImagePickerControllerSourceTypeCamera;
                vc.mediaTypes = @[(NSString *)kUTTypeImage, (NSString *)kUTTypeMovie];
                [self presentViewController:vc animated:YES completion:nil];
            }];
            
            vc.selectAssetsBlock = ^(NSArray * _Nonnull assetArray) {
                
                AssetPhotoModel *model = assetArray.firstObject;
                self.selected_media_type = model.asset.mediaType;
                [self.selected_asset_array addObjectsFromArray:assetArray];
                [self.collectionview reloadData];
                [self textFieldDidChange];
            };
        }
    }else if (indexPath.section == 2){ // 位置 - 置顶
        if (indexPath.row == 0) { // 位置
            PoiViewController *vc=[[PoiViewController alloc]init];
            vc.modalPresentationStyle = UIModalPresentationFullScreen;
            vc.didSelectPOI = ^(BMKPoiInfo * _Nonnull poi) {
                self.poi = poi;
                [self.collectionview reloadData];
            };
            InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
            [self presentViewController:navi animated:YES completion:nil];
        }
    }
}

-(void)delete_item:(UIButton *)sender{
    
    NSInteger row = sender.tag;
    if (self.selected_asset_array.count > row) {
        [self.selected_asset_array removeObjectAtIndex:row];
        [self.collectionview reloadData];
    }
    if (self.selected_asset_array.count == 0) {
        self.selected_media_type = PHAssetMediaTypeUnknown;
    }
}

- (IBAction)publish:(id)sender {
    [self.view endEditing:YES];
    
    if (self.isRequesting || self.selected_asset_array.count == 0) {
        return;
    }
    
    self.publish_btn.enabled = NO;
    [self.publish_btn setBackgroundColor:[UIColor groupTableViewBackgroundColor]];
    
    NSString *title = self.title_field.text;
    title = [title stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    
    NSMutableDictionary *params = [NSMutableDictionary new];
    [params addEntriesFromDictionary:@{@"moment_title":title}];
    if (self.poi) {
        [params addEntriesFromDictionary:@{@"location":[NSString stringWithFormat:@"%@·%@",self.poi.city,self.poi.name]}];
        [params addEntriesFromDictionary:@{@"latitude":@(self.poi.pt.latitude)}];
        [params addEntriesFromDictionary:@{@"longitude":@(self.poi.pt.longitude)}];
    }
      
    [params setValue:[NSString stringWithFormat:@"%d",self.sticky_on_top] forKey:@"sticky_on_top"]; //是否置顶
    
    NSString *image_id = [Utils createID];
    if (self.selected_media_type == PHAssetMediaTypeImage) { //image moment
        
        [params setValue:image_id forKey:@"image_id"];
        
        self.isRequesting = YES;
        [HttpClient uploadAssetImages:self.selected_asset_array directory:@"web" image_id:image_id success:^(NSArray * imageDicArray) {
            
            [self insert_tb_image:imageDicArray];
             
        } failure:^(NSError * _Nonnull error) {
            self.isRequesting = NO;
            [self textFieldDidChange];
        }];
        
    }else{
        
        NSMutableDictionary *image_dic = @{}.mutableCopy;
        [image_dic setValue:image_id forKey:@"image_id"];
        
        NSString *user_id = UserEntity.sharedUser.user_id;
        [image_dic setValue:user_id forKey:@"user_id"];
        
        [self upload_oss_image:image_dic];
        
        [params setValue:image_id forKey:@"video_id"];
    }
    [self post_moment:params];
}

-(void)upload_oss_image:(NSMutableDictionary *)image_dic{
    
    AssetPhotoModel *asset = self.selected_asset_array.firstObject;
    
    if (asset.videoURL) { //video
        //3085522
        NSData *encodedData = [NSData dataWithContentsOfURL:asset.videoURL]; //13053952
        NSLog(@"----encodedData : %@ ---- : ",encodedData);
        
        [VideoExport exportVideoWithURL:asset.videoURL completion:^(NSData * _Nonnull encodedData) {
            
            NSString *path = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) firstObject];
            
            path = [path stringByAppendingPathComponent:@"hddevicectx"];
//            path = [path stringByAppendingPathComponent:@"mp4"];
            
            NSData *data = [NSData dataWithContentsOfFile:path];
            
            NSLog(@"----exportVideoWithURL : %lu ---- : ",data.length / 1024 /1024);
            
            [HttpClient uploadData:data file_format:@"mp4" success:^(NSString * _Nonnull oss_uri) {
                
                asset.videoURL = nil;
                [image_dic setValue:oss_uri forKey:@"video_uri"];
                
                UIImage *image = asset.bigImage;
                [image_dic setValue:[NSString stringWithFormat:@"%.0f",image.size.width] forKey:@"image_width"];
                [image_dic setValue:[NSString stringWithFormat:@"%.0f",image.size.height] forKey:@"image_height"];
                
                [self upload_oss_image:image_dic];
                
            } failure:^(NSError * _Nonnull error) {
                
            }];
        }];
        
    }else if (asset.bigImage){ //image
        
        NSData *image_data = UIImageJPEGRepresentation(asset.bigImage, 0.395);
        
        [HttpClient uploadData:image_data file_format:@"jpg" success:^(NSString * _Nonnull oss_uri) {
            
            [image_dic setValue:oss_uri forKey:@"image_uri"];
            
            UIImage *image = asset.bigImage;
            [image_dic setValue:[NSString stringWithFormat:@"%.0f",image.size.width] forKey:@"image_width"];
            [image_dic setValue:[NSString stringWithFormat:@"%.0f",image.size.height] forKey:@"image_height"];
            
            [self insert_tb_image:@[image_dic]];
            
        } failure:^(NSError * _Nonnull error) {
            
        }];
    }
}

-(void)insert_tb_image:(NSArray *)image_dic_array{
    
    [HttpClient POST:@"image/upload_images" parameters:@{@"body":image_dic_array} success:^(id  _Nonnull json) {
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)post_moment:(NSMutableDictionary *)params{
    
    [HttpClient POST:@"moment/post_moment" parameters:params success:^(id json) {
           
        [self dismissVC:nil];
         
    } failure:^(NSError * _Nonnull error) {
        self.isRequesting = NO;
        [self textFieldDidChange];
    }];
}

-(void)textFieldDidChange{
    
    if (self.title_field.text.length && self.selected_asset_array.count && self.isRequesting == NO) {
        self.publish_btn.enabled = YES;
        [self.publish_btn setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
        [self.publish_btn setBackgroundColor:[UIColor systemGreenColor]];
    }else{
        [self.publish_btn setTitleColor:[UIColor lightGrayColor] forState:(UIControlStateNormal)];
        [self.publish_btn setBackgroundColor:[UIColor groupTableViewBackgroundColor]];
        self.publish_btn.enabled = NO;
    }
}

-(void)stick_to_top:(UISwitch *)sender{
    self.sticky_on_top = sender.on;
}

-(NSMutableArray *)selected_asset_array{
    if (_selected_asset_array == nil) {
        _selected_asset_array = [NSMutableArray new];
    }
    return _selected_asset_array;
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey, id> *)info{
    NSString *media_type = info[UIImagePickerControllerMediaType];
    
    if (media_type == (NSString *)kUTTypeImage) {
        
        UIImage *image = info[UIImagePickerControllerOriginalImage];
        self.selected_media_type = PHAssetMediaTypeImage;
        AssetPhotoModel *model = [[AssetPhotoModel alloc]init];
        model.bigImage = image;
        [self.selected_asset_array addObject:model]; //add model
        
    }else if (media_type == (NSString *)kUTTypeVideo || media_type == (NSString *)kUTTypeMovie){
        
        self.selected_media_type = PHAssetMediaTypeVideo;
        NSURL *videoURL = info[UIImagePickerControllerMediaURL];
        
        AVAssetImageGenerator *generator = [AVAssetImageGenerator assetImageGeneratorWithAsset:[AVAsset assetWithURL:videoURL]];
        generator.appliesPreferredTrackTransform = YES;
        CGImageRef imageRef = [generator copyCGImageAtTime:CMTimeMake(1, 1) actualTime:nil error:nil];
        UIImage *image = [UIImage imageWithCGImage:imageRef];
        CGImageRelease(imageRef);
         
        AssetPhotoModel *model = [[AssetPhotoModel alloc]init];
        model.bigImage = image;
        model.videoURL = videoURL;
        [self.selected_asset_array addObject:model];
    }
    [self.collectionview reloadData];
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker{
    [picker dismissViewControllerAnimated:YES completion:nil];
}
  
- (IBAction)dismissVC:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
