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
#import "TextViewController.h"


@interface SetNoticeBoardController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UISegmentedControl *type_segment;

@property(nonatomic, strong) UIImage *cover_image;
@property(nonatomic, strong) UIImage *show_image;

@end

@implementation SetNoticeBoardController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"LedBoardCell" bundle:nil] forCellReuseIdentifier:@"LedBoardCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"ImageTextBoardCell" bundle:nil] forCellReuseIdentifier:@"ImageTextBoardCell"];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 2;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    return 1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        if (self.type_segment.selectedSegmentIndex == 0) {
            LedBoardCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LedBoardCell"];
            
            return cell;
        }else{
            ImageTextBoardCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ImageTextBoardCell"];
            
            return cell;
        }
    }else{
        ImageTextBoardCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ImageTextBoardCell"];
        
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    if (indexPath.section == 1) {
        
        UIAlertController *vc = [UIAlertController alertControllerWithTitle:@"选择点击布告栏操作" message:nil preferredStyle:(UIAlertControllerStyleActionSheet)];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"打开图片" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            
            PhotoPickerController *vc = [[PhotoPickerController alloc]init];
            
            vc.media_type = PHAssetMediaTypeImage;
            InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
            [self presentViewController:navi animated:YES completion:nil];
            
            vc.didSelectPhotos = ^(NSArray * _Nonnull photos) {
                AssetPhotoModel *model = photos.firstObject;


                [self.tableview reloadData];
//                [self textFieldDidChange];
            };
        }]];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"打开视频" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
                
            PhotoPickerController *vc = [[PhotoPickerController alloc]init];
            
            vc.media_type = PHAssetMediaTypeVideo;
            vc.max_select_count = 1;
            
            InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
            [self presentViewController:navi animated:YES completion:nil];
            
            vc.didSelectPhotos = ^(NSArray * _Nonnull photos) {
                AssetPhotoModel *model = photos.firstObject;

                [self.tableview reloadData];
//                [self textFieldDidChange];
            };
        }]];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"打开网页" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            
            TextViewController *vc = [[TextViewController alloc]init];
            vc.title_label_text = @"输入网址";
            
            [self.navigationController pushViewController:vc animated:YES];

            vc.callback = ^(NSString * _Nonnull text) {
                
            };
        }]];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"关闭" style:(UIAlertActionStyleCancel) handler:nil]];
        
        [self presentViewController:vc animated:YES completion:nil];
    }
}

- (IBAction)type_changed:(id)sender {
    
    [self.tableview reloadData];
}


-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
