//
//  CityAreaPopView.m
//  Folder
//
//  Created by chen on 2022/4/19.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "CityAreaPopView.h"
#import <PGPickerView.h>
#import "OkHttp.h"

@interface CityAreaPopView ()<UITableViewDataSource, UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UIView *main_view;

@property (weak, nonatomic) IBOutlet UITableView *left_table;
@property (weak, nonatomic) IBOutlet UITableView *middle_table;
@property (weak, nonatomic) IBOutlet UITableView *right_table;

@property (nonatomic, assign) NSInteger prov_selected_index;
@property (nonatomic, assign) NSInteger city_selected_index;
@property (nonatomic, assign) NSInteger area_selected_index;

@property (nonatomic, strong) NSArray *province_list;

@property (nonatomic, copy) void (^completion)(NSDictionary *info);

@end

@implementation CityAreaPopView

-(void)awakeFromNib{
    [super awakeFromNib];
    
    self.frame = UIScreen.mainScreen.bounds;
    
    [self fetch_data];
}

-(void)fetch_data{
    
    [OkHttp GET:@"shop/city_list" parameters:@{} success:^(id  _Nonnull json) {
            
        NSArray *province_list = json[@"data"];
        self.province_list = province_list;
        
        [self.left_table reloadData];
        [self.middle_table reloadData];
        [self.right_table reloadData];

    } failure:^(NSError * _Nonnull error) {
            
    }];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if (tableView == self.left_table) {
        
        return self.province_list.count;
    }
    else if (tableView == self.middle_table) {
        
        NSDictionary *province_dic = self.province_list[self.prov_selected_index];
        NSArray *city_list = province_dic[@"city_list"];
        
        return city_list.count;
    }
    else{
        
        NSDictionary *province_dic = self.province_list[self.prov_selected_index];
        NSArray *city_list = province_dic[@"city_list"];
        if (_city_selected_index >= city_list.count) {
            return 11; //why for what
        }
        NSDictionary *city_dic = city_list[_city_selected_index];
        
        NSArray *area_list = city_dic[@"area_list"];
        
        return area_list.count;
    }
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell"];
    if (cell == nil) {
        cell = [[UITableViewCell alloc]initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"cell"];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    
    cell.textLabel.font = [UIFont systemFontOfSize:17]; //normal 、bold
    
    if (tableView == self.left_table) {
        
        NSDictionary *dic = self.province_list[indexPath.row];
        
        cell.textLabel.text = dic[@"name"];
        if (indexPath.row == _prov_selected_index) {
            cell.textLabel.font = [UIFont boldSystemFontOfSize:17];
        }
    }
    else if (tableView == self.middle_table) {
        
        NSDictionary *province_dic = self.province_list[_prov_selected_index];
        NSArray *city_list = province_dic[@"city_list"];
        
        NSDictionary *city_dic = city_list[indexPath.row];
        
        cell.textLabel.text = city_dic[@"name"];
        
        if (indexPath.row == _city_selected_index) {
            cell.textLabel.font = [UIFont boldSystemFontOfSize:17];
        }
    }
    else{
        
        NSDictionary *province_dic = self.province_list[_prov_selected_index];
        NSArray *city_list = province_dic[@"city_list"];
        
        NSDictionary *city_dic = city_list[_city_selected_index];
        
        NSArray *area_list = city_dic[@"area_list"];
        
        NSDictionary *area_dic = area_list[indexPath.row];
        cell.textLabel.text = area_dic[@"name"];
        
        if (indexPath.row == _area_selected_index) {
            cell.textLabel.font = [UIFont boldSystemFontOfSize:17];
        }
    }
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{

    if (tableView == self.left_table) {
        
        self.prov_selected_index = indexPath.row;
        self.city_selected_index = 0;
        self.area_selected_index = 0;
        
        [self.left_table reloadData];
        [self.middle_table reloadData];
        [self.right_table reloadData];
        
        [self.middle_table scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:(UITableViewScrollPositionMiddle) animated:NO];
        [self.right_table scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:(UITableViewScrollPositionMiddle) animated:NO];
    }
    else if (tableView == self.middle_table) {
        
        self.city_selected_index = indexPath.row;
        self.area_selected_index = 0;
        
        [self.middle_table reloadData];
        [self.right_table reloadData];
        
        [self.right_table scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:(UITableViewScrollPositionMiddle) animated:NO];
    }
    else{
        self.area_selected_index = indexPath.row;
        [self.right_table reloadData];
    }
}

-(void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    
    [self scrollViewDidEndDragging:scrollView willDecelerate:NO];
}

-(void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate
{
    if (decelerate) {
        return;
    }
    CGPoint pt = CGPointMake(0, scrollView.contentOffset.y + scrollView.contentInset.top + 44/2);
    
    UITableView *tableview = (UITableView *)scrollView;
    NSIndexPath *indexPath = [tableview indexPathForRowAtPoint:pt];
    [self tableView:tableview didSelectRowAtIndexPath:indexPath];
    
    [tableview scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionNone animated:YES];
}

-(void)showAnimated:(void (^)(NSDictionary *info))completion{
    
    self.completion = completion;
    
    [UIApplication.sharedApplication.keyWindow addSubview:self];
    
    self.main_view.transform = CGAffineTransformMakeTranslation(0, self.main_view.frame.size.height);

    [UIView animateWithDuration:0.25 animations:^{
        self.main_view.transform = CGAffineTransformIdentity;
    }];

    [self layoutIfNeeded];
    
    if (self.province_list.count == 0) {
        return;
    }
    
    CGFloat inset = (self.left_table.frame.size.height - 44 ) / 2 ;
    self.left_table.contentInset = UIEdgeInsetsMake(inset, 0, inset, 0);
    self.middle_table.contentInset = UIEdgeInsetsMake(inset, 0, inset, 0);
    self.right_table.contentInset = UIEdgeInsetsMake(inset, 0, inset, 0);
    
    [self.left_table scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:(UITableViewScrollPositionTop) animated:NO];
    [self.middle_table scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:(UITableViewScrollPositionTop) animated:NO];
    [self.right_table scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:(UITableViewScrollPositionTop) animated:NO];
}

-(void)hideAnimated{
    self.main_view.transform = CGAffineTransformIdentity;

    [UIView animateWithDuration:0.25 animations:^{
        self.main_view.transform = CGAffineTransformMakeTranslation(0, self.main_view.frame.size.height);
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

- (IBAction)doApply:(id)sender {
    
    NSDictionary *province = self.province_list[_prov_selected_index];
    
    NSArray *city_list = province[@"city_list"];
    
    NSDictionary *city = city_list[_city_selected_index];
    
    NSArray *area_list = city[@"area_list"];
    
    NSDictionary *area = area_list[_area_selected_index];
    
    NSMutableDictionary *info = @{}.mutableCopy;
    [info setValue:province[@"name"] forKey:@"province"];
    [info setValue:city[@"name"]     forKey:@"city"];
    [info setValue:area[@"name"]     forKey:@"area"];
    
    self.completion(info);
    [self hideAnimated];
}

- (IBAction)dismiss:(id)sender {
    [self hideAnimated];
}

@end
