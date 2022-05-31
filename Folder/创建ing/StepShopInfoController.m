//
//  StepShopInfoController.m
//  Folder
//
//  Created by chen on 2022/4/24.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "StepShopInfoController.h"
#import "ShopInfoInputCell.h"
#import "HttpClient.h"
#import "Utils.h"
#import "TextFieldController.h"
#import "AvatarSettingCell.h"
#import "PhotoPickerController.h"
#import "AlertActionSheet.h"
#import <SDWebImage.h>

@interface StepShopInfoController ()<UITableViewDataSource, UITableViewDelegate, UINavigationControllerDelegate, UIImagePickerControllerDelegate>
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSMutableDictionary *params_dic;
@property (nonatomic, strong) NSArray *config_item_list;
@end

@implementation StepShopInfoController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.params_dic = [NSMutableDictionary new];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"AvatarSettingCell" bundle:nil] forCellReuseIdentifier:@"AvatarSettingCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"ShopInfoInputCell" bundle:nil] forCellReuseIdentifier:@"ShopInfoInputCell"];
    
    [self fetch_data];
}

-(void)fetch_data{
    [HttpClient GET:self.config_api parameters:nil success:^(id  _Nonnull json) {
        
        self.config_item_list = json[@"data"];
        
        for (NSDictionary *dic in self.config_item_list) {
            NSString *param_key = dic[@"param"];
            [self.params_dic setValue:self.obj_dic[param_key] forKey:param_key];
        }
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
    
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    return self.config_item_list.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.config_item_list[indexPath.row];
    NSString *key = dic[@"param"];
    
    if ([dic[@"title"] containsString:@"头像"]) {
        AvatarSettingCell *cell = [tableView dequeueReusableCellWithIdentifier:@"AvatarSettingCell"];
        
        cell.title_label.text = dic[@"title"];
        cell.required_label.text = dic[@"required_title"];

        if (dic[@"required_color"]) {
            cell.required_label.textColor = [Utils hexColor:dic[@"required_color"]];
        }
        
        NSDictionary *dic = self.obj_dic[@"avatar_image"];
        [cell.avatar_image sd_setImageWithURL:[NSURL URLWithString:dic[@"image_url_small"]]];
        return cell;
    }
    else{
        
        ShopInfoInputCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ShopInfoInputCell"];
        
        cell.title_label.text = dic[@"title"];
        cell.input_field.text = self.params_dic[key];
        
        cell.required_label.text = dic[@"required_title"];

        if (dic[@"required_color"]) {
            cell.required_label.textColor = [Utils hexColor:dic[@"required_color"]];
        }
        
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.config_item_list[indexPath.row];
    NSString *key = dic[@"param"];
    
    if ([dic[@"title"] containsString:@"头像"]) {
        [self upload_avatar:dic[@"param"]];
    }
    else{
        TextFieldController *vc = [[TextFieldController alloc]init];
        vc.title_label_text = dic[@"title"];
        vc.inputted_text = self.params_dic[key];
        
        vc.completion = ^(NSString * _Nonnull input_text) {
            
            [self.params_dic setValue:input_text forKey:key];
            [self.tableview reloadData];
        };
        [self.navigationController pushViewController:vc animated:YES];
    }
}

-(void)upload_avatar:(NSString *)param{
    AlertActionSheet *view = [AlertActionSheet show];
    
    [view addAction:@"照片" handler:^{
        
        PhotoPickerController *vc = [[PhotoPickerController alloc]init];
        vc.media_type = PHAssetMediaTypeImage;
        vc.crop_size = CGSizeMake(300, 300);
        
        UINavigationController *navi = [[UINavigationController alloc]initWithRootViewController:vc];
        [self presentViewController:navi animated:YES completion:nil];
        
        vc.pickCompletion = ^(NSArray * _Nonnull photoArray) {
            
            NSString *avatar_id = self.obj_dic[param];
            
            if (avatar_id.length == 0) {
                avatar_id = [Utils randomStringId];
            }
            
            [HttpClient uploadAssetImages:photoArray directory:@"web" image_id:avatar_id success:^(NSArray * _Nonnull imageDicArray) {

                [HttpClient POST:@"image/upload_images" parameters:@{@"body":imageDicArray} success:^(id  _Nonnull json) {
                    
                    [self.tableview reloadData];
                    
                } failure:^(NSError * _Nonnull error) {
                    
                }];

            } failure:^(NSError * _Nonnull error) {

            }];
        };
    }];
    
    [view addAction:@"相机" handler:^{
        
        UIImagePickerController *vc = [[UIImagePickerController alloc]init];
        vc.delegate = self;
        vc.modalPresentationStyle = UIModalPresentationFullScreen;
        vc.sourceType = UIImagePickerControllerSourceTypeCamera;
        vc.mediaTypes = @[];
        [self presentViewController:vc animated:YES completion:nil];
    }];
}

- (IBAction)do_save:(id)sender {
    [self.view endEditing:YES];
    
    for (NSDictionary *dic in self.config_item_list) {
        
        bool required = [dic[@"required"] boolValue];
        
        if (required == true) {
            NSString *key = dic[@"param"];
            NSString *param_value = [self.params_dic objectForKey:key];
            if (param_value.length == 0) {
                [Toast showWithText:[NSString stringWithFormat:@"%@ 不能为空",dic[@"title"]] inView:self.view];
                return;
            }
        }
    }
    
    [self.params_dic setValue:self.obj_dic[@"shop_id"] forKey:@"shop_id"];
    [self.params_dic setValue:self.obj_dic[@"goods_id"] forKey:@"goods_id"];
    
    [HttpClient GET:self.submit_api parameters:self.params_dic success:^(id  _Nonnull json) {
        
        [self.navigationController popViewControllerAnimated:YES];
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
