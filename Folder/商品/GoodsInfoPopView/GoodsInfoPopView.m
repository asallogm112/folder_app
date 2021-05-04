//
//  GoodsInfoPopView.m
//  Folder
//
//  Created by chen on 2021/2/26.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "GoodsInfoPopView.h"
#import "GoodsInfoHeaderCell.h"
#import "GoodsInfoTagsCell.h"
#import "GoodsInfoShopCell.h"
#import "AskQuestionCell.h"
#import "GoodsInfoBarCell.h"
#import "KeyValueTableCell.h"
#import "DotLabelTableCell.h"
#import "GoodsCommentCell.h"
#import "SkuListPopView.h"
#import "HttpClient.h"


@interface GoodsInfoPopView ()<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate>
{
    CGPoint _topPoint;
    CGPoint _bottomPoint;
    CGPoint _invisiblePoint;
    CGPoint _beginPoint;
}
@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UIView *top_separator; //用于获取 tableview origin
@property (nonatomic, assign) BOOL scrollViewDragging;

@property (nonatomic, strong) SkuListPopView *sku_pop_view;

@end

@implementation GoodsInfoPopView

-(void)awakeFromNib{
    [super awakeFromNib];
    
    UIPanGestureRecognizer *panGesture = [[UIPanGestureRecognizer alloc]initWithTarget:self action:@selector(handlePan:)];
    panGesture.delegate = self;
    [self addGestureRecognizer:panGesture];
    
    
    [self.tableview registerNib:[UINib nibWithNibName:@"GoodsInfoHeaderCell" bundle:nil] forCellReuseIdentifier:@"GoodsInfoHeaderCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"GoodsInfoTagsCell" bundle:nil] forCellReuseIdentifier:@"GoodsInfoTagsCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"GoodsInfoShopCell" bundle:nil] forCellReuseIdentifier:@"GoodsInfoShopCell"];

    [self.tableview registerNib:[UINib nibWithNibName:@"GoodsInfoBarCell" bundle:nil] forCellReuseIdentifier:@"GoodsInfoBarCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"KeyValueTableCell" bundle:nil] forCellReuseIdentifier:@"KeyValueTableCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"DotLabelTableCell" bundle:nil] forCellReuseIdentifier:@"DotLabelTableCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"GoodsCommentCell" bundle:nil] forCellReuseIdentifier:@"GoodsCommentCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"AskQuestionCell" bundle:nil] forCellReuseIdentifier:@"AskQuestionCell"];
    
}

-(void)safeAreaInsetsDidChange:(UIEdgeInsets)safeAreaInsets{
    _topPoint = CGPointMake(0, safeAreaInsets.top + 44); //44 : navi_height
}

-(void)layoutSubviews{
    [super layoutSubviews];
    CGFloat y = self.top_separator.frame.origin.y;
    y = UIScreen.mainScreen.bounds.size.height - y;
    _bottomPoint = CGPointMake(0, y);
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 6;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if (section == 2) {
        return 8;
    }else if (section == 3){
        return 4;
    }else if (section == 4){
        return 3;
    }
    return 1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        GoodsInfoHeaderCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsInfoHeaderCell"];
        
        return cell;
        
    }else if (indexPath.section == 1){
        
        GoodsInfoTagsCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsInfoTagsCell"];
        
        return cell;
        
    }else if (indexPath.section == 2){
        
        if (indexPath.row == 0) {
            GoodsInfoBarCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsInfoBarCell"];
             
            cell.text_label.text = @"购买须知";
            return cell;
        }else{
            DotLabelTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"DotLabelTableCell"];
            
            cell.value_label.text = @"激烈的就是垃圾卡了发货了都是废话的萨克两极分化第三方简单来说将封禁开了房绝对撒链接发多少口服的数据库房管局发快递";
             
            return cell;
        }
        
    }else if (indexPath.section == 3){
        
        if (indexPath.row == 0) {
            GoodsInfoBarCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsInfoBarCell"];
             
            cell.text_label.text = @"用户评价(21)";
            cell.arrow_image.hidden = NO;
            return cell;
        }else{
            GoodsCommentCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsCommentCell"];
            
            return cell;
        }
        
    }else if (indexPath.section == 4){
        
        if (indexPath.row == 0) {
            GoodsInfoBarCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsInfoBarCell"];
             
            cell.text_label.text = @"问大家(11)";
            cell.arrow_image.hidden = NO;
            
            return cell;
        }else{
            AskQuestionCell *cell = [tableView dequeueReusableCellWithIdentifier:@"AskQuestionCell"];
            
            cell.question_label.text = @"的记录卡解放路口金额为家乐福焦恩俊";
            cell.answer_label.text = @"的记录卡解放路口金额为家乐福焦恩俊家里看风景第三方交付该附件";

            return cell;
        }
        
    }else if (indexPath.section == 5){
         
        GoodsInfoShopCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsInfoShopCell"];
        
        cell.name_label.text = @"上海陆尊租车专营店";
        cell.sub_label.text = @"✅品牌专卖店";
        return cell;
    }
    return nil;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    self.scrollViewDragging = YES;
}

-(void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate{
    self.scrollViewDragging = NO;
}

-(BOOL)gestureRecognizerShouldBegin:(UIPanGestureRecognizer *)gestureRecognizer{
    
    CGPoint velocity = [gestureRecognizer velocityInView:self];
    if (fabs(velocity.x) > fabs(velocity.y)) {
        return NO;
    }
    return YES;
}

-(BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer{
    if ([otherGestureRecognizer.view isKindOfClass:[UICollectionView class]]) {
        return NO;
    }
    return YES;
}

-(void)handlePan:(UIPanGestureRecognizer *)gesture{
    
    if (self.tableview.contentOffset.y > 0 && self.scrollViewDragging) {
        [gesture setTranslation:CGPointZero inView:self];
        return;
    }
    if (gesture.state == UIGestureRecognizerStateBegan) {
        
        _beginPoint = self.frame.origin;
        
    }else if (gesture.state == UIGestureRecognizerStateChanged) {
        self.tableview.scrollEnabled = NO;
        
        CGPoint translation = [gesture translationInView:self];
        
        CGRect frame = self.frame;
        
        CGFloat y = frame.origin.y + translation.y;
        
        if (y < _topPoint.y) {
            y = _topPoint.y;
        }
        
        frame.origin.y = y;
        
        self.frame = frame;
         
        [gesture setTranslation:CGPointZero inView:self];

    }else{
         
        self.tableview.scrollEnabled = YES;
        
        CGPoint velocity = [gesture velocityInView:self];
        
        CGRect frame = self.frame;
        
        CGPoint successPoint = _topPoint;
        CGPoint failPoint = _bottomPoint;
        
        if (CGPointEqualToPoint(_beginPoint, _topPoint)) {
            failPoint = _topPoint;
            successPoint = _bottomPoint;
        }else if (CGPointEqualToPoint(_beginPoint, _bottomPoint)){
            failPoint = _bottomPoint;
            successPoint = _topPoint;
        }
        
        if (fabs(frame.origin.y - failPoint.y) > 100 || velocity.y > 1000) { //gesture success
             
            frame.origin = successPoint;
            
            [UIView animateWithDuration:0.25 animations:^{
                self.frame = frame;
            }];
        }else{ //gesture fail
                         
            frame.origin = failPoint;
            
            [UIView animateWithDuration:0.25 animations:^{
                self.frame = frame;
            }];
        }
    }
}

- (IBAction)buyNow:(id)sender {
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];
    
    if (sku_spec_list.count > 0) {
        self.sku_pop_view.goods_dic = self.goods_dic;
        [self.sku_pop_view showAnimated];
        
        __weak typeof(self) ws = self;
        self.sku_pop_view.confirmBlock = ^(NSDictionary * _Nonnull params) {
            
            __strong typeof(self) ss = ws;
            [ss _buy_now:params];
        };
    }else{
        
        NSMutableDictionary *params = @{}.mutableCopy;
        
        [params setValue:@"1" forKey:@"count"];
        [params setValue:self.goods_dic[@"price"] forKey:@"add_price"];
        [params setValue:self.goods_dic[@"goods_id"] forKey:@"goods_id"];
        [params setValue:self.goods_dic[@"shop_id"] forKey:@"shop_id"];
        
        [self _buy_now:params];
    }
}

-(void)_buy_now:(NSDictionary *)params{
    
    [HttpClient POST:@"order/buy_now" parameters:params success:^(id  _Nonnull json) {
        
        
    } failure:^(NSError * _Nonnull error) {
            
    }];
}

- (IBAction)addToCart:(id)sender {
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];
    
    if (sku_spec_list.count > 0) {
        
        self.sku_pop_view.goods_dic = self.goods_dic;
        [self.sku_pop_view showAnimated];
        
        __weak typeof(self) ws = self;
        self.sku_pop_view.confirmBlock = ^(NSDictionary * _Nonnull params) {
            
            __strong typeof(self) ss = ws;
            [ss _add_to_cart:params];
        };
    }else{
        
        NSMutableDictionary *params = @{}.mutableCopy;
        
        [params setValue:@"1" forKey:@"count"];
        [params setValue:self.goods_dic[@"price"] forKey:@"add_price"];
        [params setValue:self.goods_dic[@"goods_id"] forKey:@"goods_id"];
        [params setValue:self.goods_dic[@"shop_id"] forKey:@"shop_id"];
        
        [self _add_to_cart:params];
    }
}

-(void)_add_to_cart:(NSDictionary *)params{
    
    [HttpClient POST:@"cart/add_to_cart" parameters:params success:^(id  _Nonnull json) {
        
    } failure:^(NSError * _Nonnull error) {
            
    }];
}

-(SkuListPopView *)sku_pop_view{
    if (_sku_pop_view == nil) {
        _sku_pop_view = [[UINib nibWithNibName:@"SkuListPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    }
    return _sku_pop_view;
}
@end
