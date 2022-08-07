//
//  DropMenuView.m
//  Folder
//
//  Created by chen on 2022/7/9.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "DropMenuView.h"
#import "ImageLabelCell.h"

@interface DropMenuView ()<UITableViewDataSource,UITableViewDelegate>

@property (nonatomic, strong) NSArray *dataSource;
@property (nonatomic, copy) void(^completion)(NSInteger index);
@property (nonatomic, assign) NSInteger rowHeight;
@end

@implementation DropMenuView

+(void)showWithArray:(NSArray *)array origin:(CGPoint)origin completion:(void (^)(NSInteger index))completion{
    DropMenuView *view = [[DropMenuView alloc]initWithFrame:UIScreen.mainScreen.bounds];
    
    view.dataSource = array;
    view.completion = completion;
    
    [view setup:origin];
    [UIApplication.sharedApplication.keyWindow addSubview:view];
}

-(void)setup:(CGPoint)origin{
    
    self.frame = UIScreen.mainScreen.bounds;
    self.backgroundColor = [UIColor clearColor];

    CGFloat width = 130;
    CGFloat height = 55;
    self.rowHeight = height;
    
    CGSize size = UIScreen.mainScreen.bounds.size;
    CGFloat x = size.width - width - 10;
    CGFloat y = origin.y;
    
    UITableView *tableview = [[UITableView alloc]initWithFrame:CGRectMake(x, y, width, height * self.dataSource.count)];
    
    UIColor *darkColor = [UIColor colorWithRed:76/255.0 green:76/255.0 blue:76/255.0 alpha:1];
    
    tableview.backgroundColor = darkColor;
    tableview.showsVerticalScrollIndicator = NO;
    tableview.showsHorizontalScrollIndicator = NO;
    tableview.bounces = NO;
    tableview.delegate = self;
    tableview.dataSource = self;
    tableview.layer.cornerRadius = 8;
    tableview.separatorStyle = UITableViewCellSeparatorStyleNone;
    
    [tableview registerNib:[UINib nibWithNibName:@"ImageLabelCell" bundle:nil] forCellReuseIdentifier:@"ImageLabelCell"];
    
    [self addSubview:tableview];
    
    //triangle
    x = x + width - 16;
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:CGPointMake(x, y - 10)];
    [path addLineToPoint:CGPointMake(x - 8, y + 2)];
    [path addLineToPoint:CGPointMake(x + 8, y + 2)];
    path.lineCapStyle = kCGLineCapRound;
    [path closePath];
    
    CAShapeLayer *triangle = [CAShapeLayer layer];
    triangle.path = path.CGPath;
    triangle.fillColor = darkColor.CGColor;
    [self.layer addSublayer:triangle];
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    return self.rowHeight;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    return self.dataSource.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.dataSource[indexPath.row];
    
    ImageLabelCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ImageLabelCell"];
    
    cell.icon_image.image = [UIImage imageNamed:dic[@"image"]];
    cell.title_label.text = dic[@"title"];
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    if (self.completion) {
        self.completion(indexPath.row);
    }
    [self removeFromSuperview];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self removeFromSuperview];
}
@end
