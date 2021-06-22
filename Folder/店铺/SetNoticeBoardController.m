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


@interface SetNoticeBoardController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UISegmentedControl *type_segment;

@property(nonatomic, strong) UIImage *notice_cover_image;
@property(nonatomic, strong) AssetPhotoModel *notice_click_asset;

@property(nonatomic, strong) NSString *led_text;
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
            
            self.led_text = cell.input_field.text;
            
            [cell.input_field becomeFirstResponder];
            
            return cell;
        }else{
            ImageTextBoardCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ImageTextBoardCell"];
            
            if (self.notice_cover_image) {
                cell.image_view.image = self.notice_cover_image;
            }
            return cell;
        }
    }else{
        ImageColumnTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ImageColumnTableCell"];
        
        if (self.notice_click_asset != nil) {
            cell.image_view.image = self.notice_click_asset.bigImage;
        }
        
        if (self.notice_click_asset.videoURL == nil) {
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
                self.notice_cover_image = model.bigImage;
                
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
 
                self.notice_click_asset = asset;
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

                self.notice_click_asset = asset;
                [self.tableview reloadData];
            };
        }]];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"打开网页" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            
            TextFieldController *vc = [[TextFieldController alloc]init];
            vc.title_label_text = @"输入网址";
            
            [self.navigationController pushViewController:vc animated:YES];

            vc.callback = ^(NSString * _Nonnull input_text) {
                
                [self.tableview reloadData];
            };
        }]];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"关闭" style:(UIAlertActionStyleCancel) handler:nil]];
        
        [self presentViewController:vc animated:YES completion:nil];
    }
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

- (IBAction)type_changed:(id)sender {
    
    [self.tableview reloadData];
}

- (IBAction)apply:(id)sender {
    
    NSMutableDictionary *params = @{}.mutableCopy;
    
    [params setValue:self.shop_id forKey:@"shop_id"];
    
    if (self.type_segment.selectedSegmentIndex == 0) { //led text
        
        [params setValue:self.led_text forKey:@"led_text"];
        
        [params setValue:self.led_text forKey:@"notice_image_url"];
        [params setValue:self.led_text forKey:@"notice_video_url"];
        [params setValue:self.led_text forKey:@"notice_h5_url"];
        
    }else{ //image cover
        
        [params setValue:self.led_text forKey:@"notice_cover_url"];
    }
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
