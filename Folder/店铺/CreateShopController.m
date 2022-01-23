//
//  CreateShopController.m
//  Folder
//
//  Created by chen on 2021/1/7.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "CreateShopController.h"
 
#import "AvatarSettingCell.h"
#import "KeyValueTableCell.h"
#import "AlertActionSheet.h"
#import <Photos/Photos.h>
#import "PhotoPickerController.h"
#import "InteractiveNavigationController.h"
#import "TextFieldController.h"
#import "EditShopTagController.h"
#import "Utils.h"
#import "TextViewController.h"
#import "HttpClient.h"
#import "PoiViewController.h"
#import "ShopViewController.h"
#import <MJExtension/MJExtension.h>
#import "ShopCategoryController.h"
#import "CreateGoodsController.h"
#import "PublishCycleCell.h"
#import <SDWebImage.h>
#import <CoreServices/CoreServices.h>
#import "SetNoticeBoardController.h"
#import "UserEntity.h"
#import "ShopTabController.h"


@interface CreateShopController ()<UITableViewDataSource,UITableViewDelegate,UICollectionViewDelegate,UINavigationControllerDelegate, UIImagePickerControllerDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UIButton *preview_btn;
@property (weak, nonatomic) IBOutlet UILabel *title_label;
 
@property (nonatomic, strong) NSArray *field_array;
@property (nonatomic, strong) NSMutableDictionary *shop_dic;

@property (nonatomic, strong) NSMutableArray<AssetPhotoModel *> *to_upload_banner_array;
@property (nonatomic, strong) AssetPhotoModel *to_upload_avatar;

@end

@implementation CreateShopController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"PublishCycleCell" bundle:nil] forCellReuseIdentifier:@"PublishCycleCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"AvatarSettingCell" bundle:nil] forCellReuseIdentifier:@"AvatarSettingCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"KeyValueTableCell" bundle:nil] forCellReuseIdentifier:@"KeyValueTableCell"];
    
    self.field_array = @[
        @{@"title":@"店铺图",@"field":@"banner_id"},
        @{@"title":@"头像",@"field":@"brand_url"},
        @{@"title":@"店名",@"field":@"shop_name"},
        @{@"title":@"标签",@"field":@"shop_tag"},
        @{@"title":@"简介",@"field":@"shop_profile"},
        @{@"title":@"地址",@"field":@"address"},
        @{@"title":@"电话",@"field":@"phone"},
        @{@"title":@"品牌",@"field":@"shop_brand"},
    ];
    
    [self fetch_data];
}

-(void)fetch_data{
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:UserEntity.sharedUser.user_id forKey:@"shop_id"];
    
    [HttpClient GET:@"shop/shop_info" parameters:params success:^(id json) {
        
        self.shop_dic = json[@"data"];
        
        if (self.shop_dic[@"shop_id"]) { //exsit shop
            self.title_label.text = @"编辑资料";
            self.preview_btn.titleLabel.text = @"预览";
            [self.preview_btn setTitle:@"预览" forState:(UIControlStateNormal)];
        }else{
            self.title_label.text = @"创建店铺";
        }
        
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}
 
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (self.shop_dic[@"shop_id"] != nil) { //已经创建 shop 过了
        return 13;
    }
    return 8;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0.1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == 0) {
        
        PublishCycleCell *cell = [tableView dequeueReusableCellWithIdentifier:@"PublishCycleCell"];
        
        cell.title_label.text = @"店铺图片";
        cell.delegate = self;
        cell.numberOfItems = 6; 
        cell.dataSource = self.shop_dic[@"banner_list"];
        
        return cell;
    }
    else if (indexPath.row == 1) {
        
        AvatarSettingCell *cell = [tableView dequeueReusableCellWithIdentifier:@"AvatarSettingCell"];
        
        cell.title_label.text = @"头像";
        
        id model = self.shop_dic[@"avatar_image"];
        
        if ([model isKindOfClass:[AssetPhotoModel class]]) {
            cell.avatar_image.image = ((AssetPhotoModel *)model).bigImage;
        }else if ([model isKindOfClass:[NSDictionary  class]]){
            [cell.avatar_image sd_setImageWithURL:[NSURL URLWithString:model[@"image_url_small"]]];
        }
        
        return cell;
    }
    else if (indexPath.row == 2) {
        
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"店名";
        cell.value_label.text = self.shop_dic[@"shop_name"] ? : @"点击设置";
        
        return cell;
    }
    else if (indexPath.row == 3) {
         
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        cell.key_label.text = @"标签";
        
        cell.value_label.text = self.shop_dic[@"shop_tag"] ? : @"点击设置";
        
        return cell;
    }
    else if (indexPath.row == 4) {
        
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        NSString *profile = self.shop_dic[@"shop_profile"];
        cell.key_label.text = @"简介";
        cell.value_label.text = profile ? : @"点击设置";
         
        CGSize size = [profile boundingRectWithSize:CGSizeMake(CGRectGetWidth(self.view.frame), 100) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:16]} context:nil].size;
         
        if (size.width > CGRectGetWidth(cell.value_label.frame)) {
            cell.value_label.textAlignment = NSTextAlignmentLeft;
        }else{
            cell.value_label.textAlignment = NSTextAlignmentRight;
        }
        
        return cell;
    }
    else if (indexPath.row == 5) {
        
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"地址";
        cell.value_label.text = self.shop_dic[@"address"] ? : @"点击设置";
        
        return cell;
    }
    else if (indexPath.row == 6) {
        
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"电话";
        cell.value_label.text = self.shop_dic[@"phone"] ? : @"点击设置";
        
        return cell;
    }
    else if (indexPath.row == 7) {
        
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"品牌";
        cell.value_label.text = self.shop_dic[@"shop_brand"] ? :@"点击设置";
        
        return cell;
    }
    else if (indexPath.row == 8) {
        
        NSDictionary *bulletin = self.shop_dic[@"bulletin"];
        
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"公告栏";
        cell.value_label.text = @"点击设置";
        
        if (bulletin[@"led_text"]) {
            
            cell.value_label.text = bulletin[@"led_text"];
        }
        else if (bulletin[@"image_id"]) {
            
            cell.value_label.text = @"已设置图片";
        }
        else if (bulletin[@"video"]) {
            
            cell.value_label.text = @"已设置视频";
        }
        
        return cell;
    }
    else if (indexPath.row == 9) {
        
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"文字公告";
        cell.value_label.text = self.shop_dic[@"bulletin_text"] ? :@"点击设置";
        
        return cell;
    }
    else if (indexPath.row == 10) {
        
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"商品分类";
        cell.value_label.text = @"点击设置";
        
        return cell;
    }
    else if (indexPath.row == 11) {
        
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"发布商品";
        cell.value_label.text = @"点击设置";
        
        return cell;
    }else {
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"店铺搜索码";
        cell.value_label.text = self.shop_dic[@"search_code"] ? :@"点击设置";
        
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    if (indexPath.row == 0) { //click事件被内部collectionview 捕获, 不会走这里 (banner)
         
    }else if (indexPath.row == 1) { //avatar
        
        AlertActionSheet *view = [AlertActionSheet show];
        
        [view addAction:@"照片" handler:^{
            
            PhotoPickerController *vc = [[PhotoPickerController alloc]init];
            vc.media_type = PHAssetMediaTypeImage;
            vc.crop_size = CGSizeMake(300, 300);
            
            InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
            [self presentViewController:navi animated:YES completion:nil];
            
            vc.selectAssetsBlock = ^(NSArray * _Nonnull assetArray) {
                
                AssetPhotoModel *photo = assetArray.firstObject;
                self.to_upload_avatar = photo;
                
                if (self.shop_dic[@"shop_id"]) { //upload avatar
                    
                    NSString *avatar_id = self.shop_dic[@"avatar_id"];
                    
                    if (avatar_id.length == 0) {
                        avatar_id = [Utils createID];
                    }
                    
                    [HttpClient uploadAssetImages:@[photo] directory:@"web" image_id:avatar_id success:^(NSArray * _Nonnull imageDicArray) {

                        NSDictionary *dic = imageDicArray.firstObject;

                        [HttpClient POST:@"image/upload_images" parameters:@{@"body":@[dic]} success:^(id  _Nonnull json) {
                            
                            self.shop_dic[@"avatar"] = self.to_upload_avatar;
                            [self.tableview reloadData];
                            
                        } failure:^(NSError * _Nonnull error) {
                            
                        }];

                    } failure:^(NSError * _Nonnull error) {

                    }];
                    
                }else{
                    
                    
                    NSMutableDictionary *avatar_dic = @{}.mutableCopy;
                    [avatar_dic setValue:photo forKey:@"avatar"];
                    
                    [self.shop_dic addEntriesFromDictionary:avatar_dic];
                }
                
                [self.tableview reloadData];
            };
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
    }else{ //key value label
        
        KeyValueTableCell *cell = [tableView cellForRowAtIndexPath:indexPath];
        NSString *title = cell.key_label.text;
          
        if ([title containsString:@"店名"]){
            
            TextFieldController *vc = [[TextFieldController alloc]init];
            vc.inputted_text = self.shop_dic[@"shop_name"];
            vc.title_label_text = @"店铺名称";
            [self.navigationController pushViewController:vc animated:YES];
            
            vc.callbackBlock = ^(NSString * _Nonnull input_text) {
                
                if (self.shop_dic[@"shop_id"]) {
                    NSDictionary *shop_dic = @{@"shop_id":self.shop_dic[@"shop_id"],
                                               @"shop_name":input_text};
                    [self update_shop_info:shop_dic];
                }
                [self.shop_dic addEntriesFromDictionary:@{@"shop_name":input_text}];
                [self.tableview reloadData];
            };
        }else if ([title containsString:@"电话"]){
            
            TextFieldController *vc = [[TextFieldController alloc]init];
            vc.inputted_text = self.shop_dic[@"phone"];
            vc.title_label_text = @"联系电话";
            vc.keyboardType = UIKeyboardTypeNumberPad;
            [self.navigationController pushViewController:vc animated:YES];
            
            vc.callbackBlock = ^(NSString * _Nonnull input_text) {
                
                if (self.shop_dic[@"shop_id"]) {
                    NSDictionary *shop_dic = @{@"shop_id":self.shop_dic[@"shop_id"],
                                               @"phone":input_text};
                    [self update_shop_info:shop_dic];
                }
                [self.shop_dic addEntriesFromDictionary:@{@"phone":input_text}];
                [self.tableview reloadData];
            };
        }else if ([title containsString:@"品牌"]){
            
            TextFieldController *vc = [[TextFieldController alloc]init];
            vc.inputted_text = self.shop_dic[@"shop_brand"];
            vc.title_label_text = @"店铺的品牌(可选项)";
            [self.navigationController pushViewController:vc animated:YES];
            
            vc.callbackBlock = ^(NSString * _Nonnull input_text) {
                
                if (self.shop_dic[@"shop_id"]) {
                    NSDictionary *shop_dic = @{@"shop_id":self.shop_dic[@"shop_id"],
                                               @"shop_brand":input_text};
                    [self update_shop_info:shop_dic];
                }
                [self.shop_dic addEntriesFromDictionary:@{@"shop_brand":input_text}];
                [self.tableview reloadData];
            };
        }else if ([title containsString:@"标签"]){
            
            EditShopTagController *vc = [[EditShopTagController alloc]init];
            vc.tag_list = [self.shop_dic[@"shop_tag"] componentsSeparatedByString:@" , "];
            [self.navigationController pushViewController:vc animated:YES];
            
            vc.callbackBlock = ^(NSArray * _Nonnull tag_list) {
                
                if (self.shop_dic[@"shop_id"]) {
                    NSDictionary *shop_dic = @{@"shop_id":self.shop_dic[@"shop_id"],
                                               @"shop_tag":[tag_list componentsJoinedByString:@" , "]};
                    [self update_shop_info:shop_dic];
                }
                self.shop_dic[@"shop_tag"] = [tag_list componentsJoinedByString:@" , "];
                [self.tableview reloadData];
            };
        }else if ([title containsString:@"简介"]){
            
            TextViewController *vc = [[TextViewController alloc]init];
            vc.inputted_text = self.shop_dic[@"shop_profile"];
            [self.navigationController pushViewController:vc animated:YES];
            
            vc.callbackBlock = ^(NSString * _Nonnull input_text) {
                
                if (self.shop_dic[@"shop_id"]) {
                    
                    NSDictionary *shop_dic = @{@"shop_id":self.shop_dic[@"shop_id"],
                                               @"shop_profile":input_text};
                    [self update_shop_info:shop_dic];
                }
                self.shop_dic[@"shop_profile"] = input_text;
                [self.tableview reloadData];
            };
        }else if ([title containsString:@"地址"]){
            
            PoiViewController *vc = [[PoiViewController alloc]init];
            InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
            [self presentViewController:navi animated:YES completion:nil];
            
            vc.didSelectPOI = ^(BMKPoiInfo * _Nonnull poi) {
                
                if (self.shop_dic[@"shop_id"]) {
                    NSDictionary *shop_dic = @{@"shop_id":self.shop_dic[@"shop_id"],
                                               @"province":poi.province,
                                               @"city":poi.city,
                                               @"area":poi.area,
                                               @"address":poi.address,
                                               @"latitude":@(poi.pt.latitude),
                                               @"longitude":@(poi.pt.longitude),
                                               };
                    [self update_shop_info:shop_dic];
                }
                self.shop_dic[@"province"] = poi.province;
                self.shop_dic[@"city"] = poi.city;
                self.shop_dic[@"area"] = poi.area;
                self.shop_dic[@"address"] = poi.address;
                self.shop_dic[@"latitude"] = @(poi.pt.latitude);
                self.shop_dic[@"longitude"] = @(poi.pt.longitude);
                [self.tableview reloadData];
            };
        }else if ([title containsString:@"商品分类"]){ //goods category
            
            ShopCategoryController *vc = [[ShopCategoryController alloc]init];
            vc.shop_id = self.shop_dic[@"shop_id"];
            [self.navigationController pushViewController:vc animated:YES];
            
        }else if ([title containsString:@"发布商品"]){ //publish goods
            
            CreateGoodsController *vc = [[CreateGoodsController alloc]init];
            vc.shop_id = self.shop_dic[@"shop_id"];
            [self.navigationController pushViewController:vc animated:YES];
            
        }else if ([title containsString:@"文字公告"]){
            
            TextViewController *vc = [[TextViewController alloc]init];
            vc.inputted_text = self.shop_dic[@"bulletin_text"];
            [self.navigationController pushViewController:vc animated:YES];
            
            vc.callbackBlock = ^(NSString * _Nonnull input_text) {
                
                if (self.shop_dic[@"shop_id"]) {
                    NSDictionary *shop_dic = @{@"shop_id":self.shop_dic[@"shop_id"],
                                               @"bulletin_text":input_text};
                    [self update_shop_info:shop_dic];
                }
                self.shop_dic[@"bulletin_text"] = input_text;
                [self.tableview reloadData];
            };
        }else if ([title containsString:@"搜索码"]){
            
        }else if ([title containsString:@"公告栏"]){
            
            SetNoticeBoardController *vc = [[SetNoticeBoardController alloc]init];
            vc.shop_id = self.shop_dic[@"shop_id"];
            [self.navigationController pushViewController:vc animated:YES];
        }
    }
}

//banner
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{

    PhotoPickerController *vc = [[PhotoPickerController alloc]init];
    vc.media_type = PHAssetMediaTypeImage;
    InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
    
    [self presentViewController:navi animated:YES completion:nil];
    
    vc.selectAssetsBlock = ^(NSArray * _Nonnull assetArray) {
        
        if (self.shop_dic[@"shop_id"]) {
            [self update_shop_banner:assetArray];
        }
        [self.to_upload_banner_array addObjectsFromArray:assetArray];
        
        NSArray *array = self.shop_dic[@"banner_list"];
        
        //append
        NSMutableArray *appendArray = [NSMutableArray new];
        [appendArray addObjectsFromArray:array];
        [appendArray addObjectsFromArray:assetArray];
        
        self.shop_dic[@"banner_list"] = appendArray;
        
        [self.tableview reloadData];
    };
}

-(void)update_shop_banner:(NSArray *)assetArray{
    
    [HttpClient uploadAssetImages:assetArray directory:@"web" image_id:self.shop_dic[@"banner_id"] success:^(NSArray * _Nonnull imageDicArray) {
        
        [HttpClient POST:@"image/upload_images" parameters:@{@"image_list":imageDicArray} success:^(id  _Nonnull json) {
            
            [self fetch_data];
            
        } failure:^(NSError * _Nonnull error) {
            
        }];
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)update_shop_info:(NSDictionary *)shop_dic{
    
    [HttpClient POST:@"shop/update_shop_info" parameters:shop_dic success:^(id  _Nonnull json) {
        
        [self fetch_data];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)create_shop{
    
    if (self.to_upload_banner_array && _shop_dic[@"banner_list"] == nil) {
        return;
    }
    if (self.to_upload_avatar && self.shop_dic[@"avatar_id"] == nil) {
        return;
    }
    
    [HttpClient POST:@"shop/create_shop" parameters:self.shop_dic success:^(id  _Nonnull json) {
        
        [self fetch_data];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(IBAction)apply:(id)sender{
    
    if (self.shop_dic[@"shop_id"]) { //to shop vc
        [self preview_shop:sender];
        return;
    }
    
    NSString *banner_id = [Utils createID];
    
    self.shop_dic[@"banner_id"] = banner_id;
    
    //upload banner
    [HttpClient uploadAssetImages:self.to_upload_banner_array directory:@"web" image_id:banner_id success:^(NSArray * _Nonnull imageDicArray) {
        
        self.shop_dic[@"banner_list"] = imageDicArray;
        [self create_shop];
        
    } failure:^(NSError * _Nonnull error) {
        [Toast showWithText:@"图片上传失败" inView:self.view];
    }];
    
    if (self.to_upload_avatar) { //upload avatar
        
        NSString *avatar_id = [Utils createID];
        
        NSArray *avatar_image = @[self.to_upload_avatar];
        [HttpClient uploadAssetImages:avatar_image directory:@"web" image_id:avatar_id success:^(NSArray * _Nonnull imageDicArray) {
            
            NSDictionary *dic = imageDicArray.firstObject;
            
            NSMutableDictionary *avatar_dic = @{}.mutableCopy;
            
            [avatar_dic setValue:dic forKey:@"avatar"];
            
            self.shop_dic[@"avatar"] = avatar_dic;
            [self create_shop];
            
        } failure:^(NSError * _Nonnull error) {
            [Toast showWithText:@"图片上传失败" inView:self.view];
        }];
    }
}

-(void)preview_shop:(id)sender{
    
    ShopTabController *vc = [[ShopTabController alloc]init];
    vc.shop_id = self.shop_dic[@"shop_id"];
    
    InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
    [self presentViewController:navi animated:YES completion:nil];
}
   
-(NSMutableDictionary *)shop_dic{
    if (_shop_dic == nil) {
        _shop_dic = [NSMutableDictionary new];
    }
    return _shop_dic;
}
 
-(NSMutableArray *)to_upload_banner_array{
    if (_to_upload_banner_array == nil) {
        _to_upload_banner_array = [NSMutableArray new];
    }
    return _to_upload_banner_array;
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}

@end
