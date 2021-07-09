//
//  ShopViewController.m
//  Folder
//
//  Created by chen on 2020/4/1.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ShopViewController.h"

#import "HttpClient.h"
#import "Toast.h"
#import "BannersViewController.h"
#import "ShopNameCell.h"
#import "Utils.h"
#import "ShopGoodsCell.h" 
#import "NoticeBoardImageCell.h"
#import "AlignLeftFlowLayout.h"
#import "LabelCollectionCell.h"
#import "AddSkuPriceController.h"
#import "ChatViewController.h"
#import "GoodsDetailController.h"
#import "NoticeBoardTextCell.h"
#import "ImagesDetailController.h"
#import "ShopCategoryCell.h"
#import "MomentPageController.h"
#import "VideoDetailController.h"
#import "VideoPlayerView.h"
#import "ImagePreview.h"
#import "H5ViewController.h"
#import "LocationController.h"

typedef NS_ENUM(NSUInteger, LabelRenderMode) {
    LabelRenderModeHalf = 0,
    LabelRenderModeFull,
};


@interface ShopViewController ()<UICollectionViewDataSource,UICollectionViewDelegate>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UIView *navi_view;
@property (weak, nonatomic) IBOutlet UIButton *back_btn; //用于顶部 alpha 变换
@property (weak, nonatomic) IBOutlet UIButton *locate_btn;
@property (weak, nonatomic) IBOutlet UIButton *phone_btn;


@property (weak, nonatomic) IBOutlet UILabel *title_label;

@property (nonatomic, strong) NSDictionary *shop_dic;

@property (nonatomic, assign) LabelRenderMode labelDisplay;
@property (nonatomic, assign) UICollectionViewScrollDirection scrollDirection;

@property (nonatomic, strong) NSArray *eachLineTextArray;
@property (nonatomic, assign) NSInteger selected_category_index;
@end

@implementation ShopViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //theme1 : #8A362C ; theme2 : #222222
    self.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopNameCell" bundle:nil] forCellWithReuseIdentifier:@"ShopNameCell"];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"NoticeBoardTextCell" bundle:nil] forCellWithReuseIdentifier:@"NoticeBoardTextCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"NoticeBoardImageCell" bundle:nil] forCellWithReuseIdentifier:@"NoticeBoardImageCell"];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopCategoryCell" bundle:nil] forCellWithReuseIdentifier:@"ShopCategoryCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopGoodsCell" bundle:nil] forCellWithReuseIdentifier:@"ShopGoodsCell"];
     
 
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc]init];
    layout.minimumLineSpacing = 10;
    layout.minimumInteritemSpacing = 10;
    self.collectionview.collectionViewLayout = layout;
    
    [self fetch_data];
}

-(void)fetch_data{
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:_shop_id forKey:@"shop_id"];
    
    [HttpClient GET:@"shop/shop_info" parameters:params success:^(id json) {
        
        self.shop_dic = json[@"data"];
        self.title_label.text = self.shop_dic[@"shop_name"];
        [self.collectionview reloadData];
        
        if (self.shop_dic[@"theme_color"]) {
            UIColor *theme_color = [Utils hexColor:self.shop_dic[@"theme_color"]];
            self.view.backgroundColor = theme_color;
            self.navi_view.backgroundColor = theme_color;
        }
        
        NSString *bulletin_text = self.shop_dic[@"bulletin_text"];
        
        if (bulletin_text.length > 0) {
            self.eachLineTextArray = [Utils getEachLineText:bulletin_text width:UIScreen.mainScreen.bounds.size.width - 25 * 2];
        }
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}
 
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    if (self.shop_dic == nil) {
        return 0;
    }
    return 5;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    
    if (section == 0) { //banner_list self.shop_dic[@"banner_list"]
        
        return 1;
        
    }else if (section == 1){ //bulletin_board image
        
        return 1;
        
    }else if (section == 2){ //bulletin_board text
        
        NSString *text = self.shop_dic[@"bulletin_text"];
        if (text.length > 0) {
            return 1;
        }
        return 0;
        
    }else if (section == 3){ //category_list
        
        NSArray *category_list = self.shop_dic[@"category_list"];
        
        if (category_list.count > 0) {
            return 1;
        }
        return 0;
        
    }else if (section == [self numberOfSectionsInCollectionView:collectionView] - 1) {
        
        NSArray *category_list = self.shop_dic[@"category_list"];
        
        NSDictionary *category_dic = category_list[_selected_category_index];
        
        NSArray *goods_list = category_dic[@"goods_list"];
        
        return goods_list.count;
    }
    return 0;
}

-(UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section{
    
    if (section == [self numberOfSectionsInCollectionView:collectionView] - 1) { //goods
        return UIEdgeInsetsMake(0, 20, 20, 20);
    }else{
       return UIEdgeInsetsZero;
    }
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSInteger section = indexPath.section;
    CGFloat screen_width = UIScreen.mainScreen.bounds.size.width;
    
    if (section == 0) {
        
        NSString *text = self.shop_dic[@"shop_name"];
        CGSize size = [text boundingRectWithSize:CGSizeMake(screen_width - 30, 100) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont boldSystemFontOfSize:25]} context:nil].size;
        
        return CGSizeMake(screen_width, screen_width * 1/2 + 15 + ceilf(size.height) + 15 + 15 + 25 + 10 + 18 + 15 + 10);
        
    }else if (section == 1){ //bulletin board image
        
        return CGSizeMake(screen_width, 70 + 10 + 10); //padd-top: 10, padd-btm: 10
        
    }else if (section == 2){ //bulletin board text
        
        NSString *text = self.shop_dic[@"bulletin_text"];
        
        if (text.length == 0) {
            return CGSizeZero;
        }
         
        NSArray *lines = self.eachLineTextArray;
        
        if (lines.count > 4 && self.labelDisplay == LabelRenderModeHalf) {
            
            NSString *line_3 = lines[3];
            NSRange range = [text rangeOfString:line_3];
            text = [text substringToIndex:range.location];
        }
        
        CGSize size = [text boundingRectWithSize:CGSizeMake(screen_width - 25 * 2, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:16]} context:nil].size;
        
        return CGSizeMake(screen_width, ceilf(size.height) + 10 * 2);

    }else if (section == 3){ //category item
        
        if (self.scrollDirection == UICollectionViewScrollDirectionHorizontal) {
            
            NSArray *category_list = self.shop_dic[@"category_list"];
            
            if (category_list.count > 0) {
                
                NSDictionary *dic = category_list[0];
                NSString *text = dic[@"name"];
                CGSize size = [text sizeWithAttributes:@{NSFontAttributeName:[UIFont systemFontOfSize:15]}];
                
                return CGSizeMake(screen_width, ceilf(size.height) + 10 * 2 + 10 + 15); //padding-top:10, padding-btm:15
            }
            return CGSizeMake(screen_width, 18 + 10 * 2 + 10 + 15); //padding-top:10, padding-btm:15
        }else{
            
            NSArray *category_list = self.shop_dic[@"category_list"];
            
            CGFloat width = 0;
            CGFloat height = 0;
            NSInteger index = 0;
            NSInteger lines = 1;
            
            for (NSDictionary *dic in category_list) {
                index ++; //先 ++
                NSString *text = dic[@"name"];
                CGSize size = [text sizeWithAttributes:@{NSFontAttributeName:[UIFont systemFontOfSize:15]}];
                
                width += size.width + 10 * 2;
                
                height = ceilf(size.height) + 10 * 2;
                
                if (ceilf(width) + (index - 1) * 10 > screen_width - 20 - 34) { //left-padding : 20, right : 34
                    lines ++;
                    width = 0;
                }
            }
            
            return CGSizeMake(screen_width, height * lines + (lines - 1) * 10 + 10 + 15); //padding-top:10, padding-btm:15
        }
    }else{ //goods item
        
        UICollectionViewFlowLayout *layout = (id)self.collectionview.collectionViewLayout;
        UIEdgeInsets sectionInset = [self collectionView:self.collectionview layout:layout insetForSectionAtIndex:indexPath.section];

        CGFloat item_width = (screen_width - sectionInset.left - sectionInset.right - layout.minimumInteritemSpacing) / 2 ;
        CGFloat item_height = item_width * 3/4 + 8 + 30 + 8 + 21 + 8;//img + pad:8 + title:30 + pad:8 + price:21 + pad:8
        return CGSizeMake(item_width, item_height);
    }
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSInteger section = indexPath.section;
    if (section == 0) { //shop name
        
        //七天无理由退换货 假一赔十 免运费 退货包运费 粉丝数
        ShopNameCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ShopNameCell" forIndexPath:indexPath];
        
        cell.title_label.text = self.shop_dic[@"shop_name"];
        
        cell.delegate = self;
        cell.dataSource = self.shop_dic[@"banner_list"];
        
        [cell.msg_btn addTarget:self action:@selector(send_msg:) forControlEvents:UIControlEventTouchUpInside];
        [cell.follow_btn addTarget:self action:@selector(follow_shop:) forControlEvents:UIControlEventTouchUpInside];
        [cell.moments_btn addTarget:self action:@selector(push_momentVC:) forControlEvents:UIControlEventTouchUpInside];
        
        return cell;
        
    }else if(section == 1){ // bulletin image
        
        NoticeBoardImageCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"NoticeBoardImageCell" forIndexPath:indexPath];
        
        [cell fill_view:self.shop_dic];
        
        return cell;
        
    }else if(section == 2){ // bulletin text
        
        NoticeBoardTextCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"NoticeBoardTextCell" forIndexPath:indexPath];
        
        NSArray *each_lines = self.eachLineTextArray;
        
        NSString *bulletin_text = self.shop_dic[@"bulletin_text"];
        
        if (each_lines.count > 4) {
            
            if (self.labelDisplay == LabelRenderModeFull) {
                
                cell.text_label.numberOfLines = 0;
                cell.text_label.text = bulletin_text;
                
            }else{
                cell.text_label.numberOfLines = 4;
                
                NSString *line_3 = each_lines[3];
                
                NSRange range = [bulletin_text rangeOfString:line_3];
                bulletin_text = [bulletin_text substringToIndex:range.location + range.length];
                
                NSRange replcement = NSMakeRange(bulletin_text.length - 4, 4);
                
                if (line_3.length > 10) {
                    bulletin_text = [bulletin_text stringByReplacingCharactersInRange:replcement withString:@"..全部"];
                }else{
                    [bulletin_text stringByAppendingString:@"..全部"];
                }
                NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc]initWithString:bulletin_text];
                
                [attributedText addAttributes:@{NSForegroundColorAttributeName:[UIColor lightGrayColor]} range:replcement];
                
                cell.text_label.attributedText = attributedText;
            }
        }else{
            cell.text_label.numberOfLines = 0;
            cell.text_label.text = bulletin_text;
        }
         
        return cell;
        
    }else if(section == 3){ // category 分类
        
        ShopCategoryCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ShopCategoryCell" forIndexPath:indexPath];
        
        cell.dataSource = self.shop_dic[@"category_list"];
        cell.delegate = self;
        cell.scrollDirection = self.scrollDirection;
        cell.selectIndex = _selected_category_index;
        [cell.pull_btn addTarget:self action:@selector(pull_updown:) forControlEvents:(UIControlEventTouchUpInside)];
        
        return cell;
    }else{
        
        NSArray *category_list = self.shop_dic[@"category_list"];
        
        NSDictionary *category_dic = category_list[_selected_category_index];
        
        NSArray *goods_list = category_dic[@"goods_list"];
        
        NSDictionary *dic = goods_list[indexPath.row];
        
        ShopGoodsCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ShopGoodsCell" forIndexPath:indexPath];
        
        [cell fill_view:dic];
        
        return cell;
    }
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSInteger section = indexPath.section;
    if (section == 0) { //点击banner图
        
        BannersViewController *vc=[[BannersViewController alloc]init];
        vc.bannerArray = self.shop_dic[@"banner_list"];
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if(indexPath.section == 1){ // bulletin image or video or h5 or pano ...
         
        NSDictionary *bulletin = self.shop_dic[@"bulletin"];
        
        if (bulletin[@"detail_video"]) {
            
            NSDictionary *cover_dic = bulletin[@"cover_image"];
            NSDictionary *image_dic = bulletin[@"detail_video"];
            
            NSMutableDictionary *mutable_dic = image_dic.mutableCopy; //组装cover
            [mutable_dic setValue:cover_dic[@"image_url_small"] forKey:@"image_url_small"];
            [mutable_dic setValue:cover_dic[@"image_url_large"] forKey:@"image_url_large"];
            
            NoticeBoardImageCell *cell = (id)[collectionView cellForItemAtIndexPath:indexPath];
            
            CGRect originalAnimationFrame = [self.view convertRect:cell.image_view.frame fromView:cell];
            
            [VideoPlayerView showWithWeb:mutable_dic originalAnimationFrame:originalAnimationFrame];
            
        }else if (bulletin[@"detail_image"]) {
            
            NSDictionary *image_dic = bulletin[@"detail_image"];
            
            if (image_dic == nil) {
                return;
            }
            
            NoticeBoardImageCell *cell = (id)[collectionView cellForItemAtIndexPath:indexPath];
            CGRect originalAnimationFrame = [self.view convertRect:cell.image_view.frame fromView:cell];
            
            [ImagePreview showImageDicArray:@[image_dic] originalAnimationFrame:originalAnimationFrame index:0];
            
        }else if (bulletin[@"h5_url"]) {
            
            H5ViewController *vc = [[H5ViewController alloc]init];
            vc.url = bulletin[@"h5_url"];
            [self.navigationController pushViewController:vc animated:YES];
        }
        
    }else if(indexPath.section == 2){ //bulletin text
        
        if (self.labelDisplay == LabelRenderModeHalf) {
            self.labelDisplay = LabelRenderModeFull;
        }else{
            self.labelDisplay = LabelRenderModeHalf;
        }
        [self.collectionview reloadSections:[NSIndexSet indexSetWithIndex:indexPath.section]];
        
    }else if(indexPath.section == 3){ //点击 category_list
        
        _selected_category_index = indexPath.row;
        [self.collectionview reloadSections:[NSIndexSet indexSetWithIndex:indexPath.section + 1]];
        
    }else if(indexPath.section == [self numberOfSectionsInCollectionView:collectionView] - 1){ //商品 list_item
        
        NSArray *category_list = self.shop_dic[@"category_list"];
        
        NSDictionary *category_dic = category_list[_selected_category_index];
        
        NSArray *goods_list = category_dic[@"goods_list"];
        
        NSDictionary *goods_dic = goods_list[indexPath.row];
        
        //detail vc type 
        int detail_vc_type = [goods_dic[@"detail_vc_type"] intValue];
        
        if (detail_vc_type == 0) { //images
            
            ImagesDetailController *vc = [[ImagesDetailController alloc]init];
            vc.goods_id = goods_dic[@"goods_id"];
            [self.navigationController pushViewController:vc animated:YES];
            
        }else if (detail_vc_type == 1) { //video
        
            VideoDetailController *vc = [[VideoDetailController alloc]init];
            vc.goods_id = goods_dic[@"goods_id"];
            [self.navigationController pushViewController:vc animated:YES];
            
        }else if (detail_vc_type == 2) { //traditional
            
            GoodsDetailController *vc = [[GoodsDetailController alloc]init];
            vc.goods_id = goods_dic[@"goods_id"];
            [self.navigationController pushViewController:vc animated:YES];
        }
    }
}

-(void)pull_updown:(UIButton *)sender{
    
    if (self.scrollDirection == UICollectionViewScrollDirectionHorizontal) {
        self.scrollDirection = UICollectionViewScrollDirectionVertical;
    }else{
        self.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    }
    
    NSInteger sections = [self numberOfSectionsInCollectionView:self.collectionview];
    [self.collectionview reloadSections:[NSIndexSet indexSetWithIndex:sections - 2]];
}

-(void)follow_shop:(UIButton *)sender{
    
    [HttpClient POST:@"shop/follow_shop" parameters:self.shop_dic success:^(id  _Nonnull json) {
        
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)send_msg:(UIButton *)sender{
    
    ChatViewController *vc = [[ChatViewController alloc]init];
     
    NSDictionary *avatar_dic = self.shop_dic[@"avatar_image"];
    
    vc.receiver_id = self.shop_dic[@"shop_id"];
    vc.receiver_name = self.shop_dic[@"shop_name"];
    vc.receiver_avatar = avatar_dic[@"image_url_small"];
    
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)push_momentVC:(UIButton *)sender{
    
    MomentPageController *vc = [[MomentPageController alloc]init];
    vc.user_id = self.shop_dic[@"user_id"];
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    CGFloat y = scrollView.contentOffset.y;
    
    CGFloat alpha = (y - 120 - 10)/10.0;
    self.navi_view.alpha = alpha;
    self.back_btn.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:1 - alpha];
    self.phone_btn.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:1 - alpha];
    self.locate_btn.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:1 - alpha];

    if (alpha >= 1) {
        [self.back_btn setImage:[UIImage imageNamed:@"close_white_24"] forState:(UIControlStateNormal)];
    }else{
        [self.back_btn setImage:[UIImage imageNamed:@"close_black_20"] forState:(UIControlStateNormal)];
    }
}

- (IBAction)phone_call:(id)sender {
    NSString *phone = self.shop_dic[@"phone"];
    phone = [phone stringByReplacingOccurrencesOfString:@" " withString:@""];
    if (phone.length >= 11) {
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[NSString stringWithFormat:@"tel:%@",phone]] options:@{} completionHandler:nil];
    }
}

- (IBAction)shop_map:(id)sender {
    LocationController *vc = [[LocationController alloc]init];
    
    vc.latitude = [_shop_dic[@"latitude"] doubleValue];
    vc.longitude = [_shop_dic[@"longitude"] doubleValue];
    
    vc.name = self.shop_dic[@"shop_name"];
    vc.address = self.shop_dic[@"address"];
    [self.navigationController pushViewController:vc animated:YES];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
