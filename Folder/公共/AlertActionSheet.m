//
//  AlertActionSheet.m
//  Folder
//
//  Created by chen on 2020/6/15.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "AlertActionSheet.h"
#import "LabelCenterTableCell.h"

 
@interface AlertActionSheet ()<UITableViewDataSource,UITableViewDelegate>

@property (nonatomic, strong) NSMutableDictionary *handlers;
@property (nonatomic, strong) NSMutableArray *title_array;
@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *tableview_constraint;
@property (weak, nonatomic) IBOutlet UIView *main_view;

@end

@implementation AlertActionSheet
 
-(void)awakeFromNib{
    [super awakeFromNib];
    
    self.frame = UIScreen.mainScreen.bounds;
    self.main_view.layer.masksToBounds = YES;
    self.main_view.layer.cornerRadius = 8;
    
    [UIApplication.sharedApplication.keyWindow addSubview:self];
    [self.tableview registerNib:[UINib nibWithNibName:@"LabelCenterTableCell" bundle:nil] forCellReuseIdentifier:@"LabelCenterTableCell"];
}

+(instancetype)show{
    AlertActionSheet *view = [[UINib nibWithNibName:@"AlertActionSheet" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    [view showAnimted];
    return view;
}
 
-(void)addAction:(NSString *)title handler:(NoParamsBlock)handler{
    if (title == nil || handler == nil) {
        return;
    }
    [self.handlers addEntriesFromDictionary:@{title:handler}];
    [self.title_array addObject:title];
    
    self.tableview_constraint.constant = self.handlers.allKeys.count * 55;
    [self.tableview reloadData];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.handlers.allKeys.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSString *title = self.title_array[indexPath.row];
    LabelCenterTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LabelCenterTableCell"];
    cell.title_label.text = title;
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    NSString *title = self.title_array[indexPath.row];
    NoParamsBlock handler = self.handlers[title];
    handler();
    
    [self hideAnimted:nil];
}

-(void)showAnimted{
    CGFloat height = self.main_view.frame.size.height;
    self.main_view.transform = CGAffineTransformMakeTranslation(0, height);
    
    [UIView animateWithDuration:0.2 animations:^{
        self.main_view.transform = CGAffineTransformIdentity;
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.5];
    }];
}

- (IBAction)hideAnimted:(id)sender {
    CGFloat height = self.main_view.frame.size.height;
    
    [UIView animateWithDuration:0.2 animations:^{
        self.main_view.transform = CGAffineTransformMakeTranslation(0, height);
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0];
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self hideAnimted:nil];
}

-(NSMutableDictionary *)handlers{
    if (_handlers == nil) {
        _handlers = [NSMutableDictionary new];
    }
    return _handlers;
}

-(NSMutableArray *)title_array{
    if (_title_array == nil) {
        _title_array = [NSMutableArray new];
    }
    return _title_array;
}
@end
