//
//  SetNoticeBoardController.m
//  Folder
//
//  Created by chen on 2021/6/10.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "SetNoticeBoardController.h"
#import "LedBoardCell.h"
#import "ImageTextBoardCell.h"
#import "PhotoPickerController.h"
#import "TextFieldController.h"
#import "ImageColumnTableCell.h"
#import "HttpClient.h"
#import "VideoExport.h"
#import <SDImageWebPCoder.h>

@interface SetNoticeBoardController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UISegmentedControl *type_segment;

@property(nonatomic, strong) UITextField *led_field;
@property(nonatomic, strong) NSString *bulletin_h5_url;
@property(nonatomic, strong) UIImage *bulletin_cover_image;
@property(nonatomic, strong) AssetPhotoModel *bulletin_detail_asset; //maybe image or video, so ..

@end

@implementation SetNoticeBoardController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"LedBoardCell" bundle:nil] forCellReuseIdentifier:@"LedBoardCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"ImageTextBoardCell" bundle:nil] forCellReuseIdentifier:@"ImageTextBoardCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"ImageColumnTableCell" bundle:nil] forCellReuseIdentifier:@"ImageColumnTableCell"];
    
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 2;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0.1;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    return 1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        if (self.type_segment.selectedSegmentIndex == 0) {
            
            LedBoardCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LedBoardCell"];
            
            self.led_field = cell.input_field;
            
            [cell.input_field becomeFirstResponder];
            
            return cell;
        }else{
            ImageTextBoardCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ImageTextBoardCell"];
            
            if (self.bulletin_cover_image) {
                cell.image_view.image = self.bulletin_cover_image;
            }
            return cell;
        }
    }else{
        ImageColumnTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ImageColumnTableCell"];
        
        if (self.bulletin_detail_asset != nil) {
            cell.image_view.image = self.bulletin_detail_asset.bigImage;
        }
        
        if (self.bulletin_detail_asset.videoURL == nil) {
            cell.play_icon.hidden = YES;
        }else{
            cell.play_icon.hidden = NO;
        }
        
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    if (indexPath.section == 0) { //pick cover
        
        if (self.type_segment.selectedSegmentIndex == 1) { //image notice
            
            PhotoPickerController *vc = [[PhotoPickerController alloc]init];
            
            vc.max_select_count = 1;
            vc.crop_size = CGSizeMake(UIScreen.mainScreen.bounds.size.width - 15 * 2, 70);
            vc.media_type = PHAssetMediaTypeImage;
            
            InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
            [self presentViewController:navi animated:YES completion:nil];
            
            vc.selectAssetsBlock = ^(NSArray * _Nonnull assetArray) {
                
                AssetPhotoModel *model = assetArray.firstObject;
                self.bulletin_cover_image = model.bigImage;
                
                [self.tableview reloadData];
            };
        }
        
    }else if (indexPath.section == 1) {
        
        UIAlertController *vc = [UIAlertController alertControllerWithTitle:@"选择点击公告栏操作" message:nil preferredStyle:(UIAlertControllerStyleActionSheet)];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"打开图片" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            
            PhotoPickerController *vc = [[PhotoPickerController alloc]init];
            
            vc.media_type = PHAssetMediaTypeImage;
            vc.max_select_count = 1;
            
            InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
            [self presentViewController:navi animated:YES completion:nil];
            
            vc.selectAssetsBlock = ^(NSArray * _Nonnull assetArray) {
                
                AssetPhotoModel *asset = assetArray.firstObject;
 
                self.bulletin_detail_asset = asset;
                [self.tableview reloadData];
            };
        }]];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"打开视频" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
                
            PhotoPickerController *vc = [[PhotoPickerController alloc]init];
            
            vc.media_type = PHAssetMediaTypeVideo;
            vc.max_select_count = 1;
            
            InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
            [self presentViewController:navi animated:YES completion:nil];
            
            vc.selectAssetsBlock = ^(NSArray * _Nonnull assetArray) {
                
                AssetPhotoModel *asset = assetArray.firstObject;

                self.bulletin_detail_asset = asset;
                [self.tableview reloadData];
            };
        }]];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"打开网页" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            
            TextFieldController *vc = [[TextFieldController alloc]init];
            vc.title_label_text = @"输入网址";
            
            [self.navigationController pushViewController:vc animated:YES];

            vc.callback = ^(NSString * _Nonnull input_text) {
                
                self.bulletin_h5_url = input_text;
                
                [self.tableview reloadData];
            };
        }]];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"关闭" style:(UIAlertActionStyleCancel) handler:nil]];
        
        [self presentViewController:vc animated:YES completion:nil];
    }
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
    [self.tableview reloadData];
}

- (IBAction)type_changed:(id)sender {
    
    [self.tableview reloadData];
}

- (IBAction)apply:(id)sender {
    
    NSMutableDictionary *params = @{}.mutableCopy;
    
    [params setValue:self.shop_id forKey:@"shop_id"];
    
    if (self.type_segment.selectedSegmentIndex == 0) {
        
        if (self.led_field.text.length == 0) {
            
            [Toast showWithText:@"LED文字 不能为空" inView:self.view];
            return;
        }
        
        [params setValue:self.led_field.text forKey:@"led_text"];
        [self upload_bulletin_detail:params]; //upload images
    }
    else{ //image bulletin
        
        if (_bulletin_cover_image == nil) {
            [Toast showWithText:@"公告栏 图文 不能为空" inView:self.view];
            return;
        }
        
        NSData *webp_data = [SDImageWebPCoder.sharedCoder encodedDataWithImage:_bulletin_cover_image format:(SDImageFormatWebP) options:nil];
        
        [HttpClient uploadData:webp_data file_format:@"webp" success:^(NSString * _Nonnull oss_uri) {
            
            [params setValue:oss_uri forKey:@"bulletin_cover_url"];
            [self upload_bulletin_detail:params]; //upload images
            
        } failure:^(NSError * _Nonnull error) {
            
        }];
    }
}

-(void)upload_bulletin_detail:(NSMutableDictionary *)params{
    
    if (_bulletin_detail_asset.videoURL) { //video
        
        [VideoExport exportVideoWithURL:_bulletin_detail_asset.videoURL completion:^(NSURL * _Nonnull outputURL) {
            
            NSData *video_data = [NSData dataWithContentsOfURL:outputURL];
            
            [HttpClient uploadData:video_data file_format:@"mp4" success:^(NSString * _Nonnull oss_uri) {
                
                self.bulletin_detail_asset.videoURL = nil;
                [params setValue:oss_uri forKey:@"bulletin_video_url"];
                [self upload_bulletin_detail:params];
                
            } failure:^(NSError * _Nonnull error) {
                
            }];
        }];
        
    }else if (_bulletin_detail_asset.bigImage){ //image
        
        NSData *webp_data = [SDImageWebPCoder.sharedCoder encodedDataWithImage:_bulletin_detail_asset.bigImage format:(SDImageFormatWebP) options:nil];
        
        [HttpClient uploadData:webp_data file_format:@"webp" success:^(NSString * _Nonnull oss_uri) {
            
            self.bulletin_detail_asset.bigImage = nil;
            [params setValue:oss_uri forKey:@"bulletin_image_url"];
            [self commitApply:params];
            
        } failure:^(NSError * _Nonnull error) {
            
        }];
        
    }else if (self.bulletin_h5_url){ //h5
        
        [params setValue:self.bulletin_h5_url forKey:@"bulletin_h5_url"];
        [self commitApply:params];
    }else{
        [self commitApply:params];
    }
}

-(void)commitApply:(NSDictionary *)params{
    
    [HttpClient POST:@"shop/insert_shop_bulletin" parameters:params success:^(id  _Nonnull json) {
        
        [Toast showWithText:@"公告栏设置成功" inView:nil];
        [self.navigationController popViewControllerAnimated:YES];
        
    } failure:^(NSError * _Nonnull error) {
    
    }];
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
