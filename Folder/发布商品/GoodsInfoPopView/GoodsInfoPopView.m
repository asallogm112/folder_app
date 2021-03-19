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
#import "LabelListTableCell.h"

@interface GoodsInfoPopView ()<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate>
{
    CGPoint _originPoint; 
}
@property (weak, nonatomic) IBOutlet UITableView *tableview;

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

    [self.tableview registerNib:[UINib nibWithNibName:@"AskQuestionCell" bundle:nil] forCellReuseIdentifier:@"AskQuestionCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"GoodsInfoBarCell" bundle:nil] forCellReuseIdentifier:@"GoodsInfoBarCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"KeyValueTableCell" bundle:nil] forCellReuseIdentifier:@"KeyValueTableCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"LabelListTableCell" bundle:nil] forCellReuseIdentifier:@"LabelListTableCell"];
    
}

-(void)setFrame:(CGRect)frame{
    [super setFrame:frame];
    
    if (CGPointEqualToPoint(_originPoint, CGPointZero)) {
        _originPoint = self.frame.origin;
    }
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 5;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if (section == 2) {
        return 8;
    }else if (section == 3){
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
             
            return cell;
        }else{
            LabelListTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LabelListTableCell"];
            
            cell.value_label.text = @"激烈的就是垃圾卡了发货了都是废话的萨克两极分化第三方简单来说将封禁开了房绝对撒链接发多少口服的数据库房管局发快递";
             
            return cell;
        }
        
    }else if (indexPath.section == 3){
        
        if (indexPath.row == 0) {
            GoodsInfoBarCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsInfoBarCell"];
             
            cell.text_label.text = @"问大家(11)";
            return cell;
        }else{
            AskQuestionCell *cell = [tableView dequeueReusableCellWithIdentifier:@"AskQuestionCell"];
            
            cell.question_label.text = @"的记录卡解放路口金额为家乐福焦恩俊";
            cell.answer_label.text = @"的记录卡解放路口金额为家乐福焦恩俊家里看风景第三方交付该附件";

            return cell;
        }
        
    }else if (indexPath.section == 4){
         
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

-(BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer{
    if ([otherGestureRecognizer.view isKindOfClass:[UICollectionView class]]) {
        return NO;
    }
    return YES;
}

-(void)handlePan:(UIPanGestureRecognizer *)gesture{
    
    if (self.tableview.contentOffset.y > 0) {
        [gesture setTranslation:CGPointZero inView:self];
        return;
    }
    if (gesture.state == UIGestureRecognizerStateBegan) {
        
    }else if (gesture.state == UIGestureRecognizerStateChanged) {
        self.tableview.scrollEnabled = NO;
        
        CGPoint translation = [gesture translationInView:self];
        
        CGRect frame = self.frame;
        
        CGFloat y = frame.origin.y + translation.y;
        
        if (y < _originPoint.y) {
            y = _originPoint.y;
        }
        
        frame.origin.y = y;
        
        self.frame = frame;
         
        [gesture setTranslation:CGPointZero inView:self];

    }else{
         
        self.tableview.scrollEnabled = YES;
        
        CGPoint translation = [gesture translationInView:self];
        
        CGPoint velocity = [gesture velocityInView:self];
        
        CGRect frame = self.frame;
        
        if (fabs(translation.y) > 100 || fabs(velocity.y) > 1000) {
             
            frame.origin.y = 600;
            
            [UIView animateWithDuration:0.25 animations:^{
                self.frame = frame;
            }];
        }else{
                         
            frame.origin.y = _originPoint.y;
            
            [UIView animateWithDuration:0.25 animations:^{
                self.frame = frame;
            }];
        }
    }
}
@end
