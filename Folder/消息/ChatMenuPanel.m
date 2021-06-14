//
//  ChatMenuPanel.m
//  Folder
//
//  Created by chen on 2020/6/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ChatMenuPanel.h"
#import "ChatMenuPanelCell.h"
#import "AlignLeftFlowLayout.h"

@interface ChatMenuPanel ()<UICollectionViewDataSource,UICollectionViewDelegate>

@property (nonatomic, strong) NSArray *panel_array;

@end

@implementation ChatMenuPanel
 
-(instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
        [self initialize];
    }
    return self;
}

-(void)initialize{
    
    self.panel_array = @[@{@"title":@"照片",@"icon":@"chat_panel_photo"},
                         @{@"title":@"视频",@"icon":@"chat_panel_video"},
                         @{@"title":@"拍摄",@"icon":@"chat_panel_camera"},
                         @{@"title":@"位置",@"icon":@"chat_panel_location"},
                         @{@"title":@"红包",@"icon":@"chat_panel_photo"},
                         ];
    
    CGFloat width = self.frame.size.width;

    UIView *line_view = [[UIView alloc]initWithFrame:CGRectMake(0, 0, width, 0.6)];
    line_view.backgroundColor = [UIColor colorWithRed:200/255.0 green:200/255.0 blue:200/255.0 alpha:1];
    [self addSubview:line_view];
    
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc]init];
    
    layout.minimumLineSpacing = 10;
    layout.minimumInteritemSpacing = 20;
    layout.sectionInset = UIEdgeInsetsMake(15, 20, 0, 20);

    CGFloat item_width = (width - 20 * 5)/4;
    CGFloat item_height = item_width + 10 + 16 ;
    layout.itemSize = CGSizeMake(item_width, item_height);
    
    UICollectionView *collectionview = [[UICollectionView alloc]initWithFrame:self.bounds collectionViewLayout:layout];
    [collectionview registerNib:[UINib nibWithNibName:@"ChatMenuPanelCell" bundle:nil] forCellWithReuseIdentifier:@"ChatMenuPanelCell"];
    collectionview.dataSource = self;
    collectionview.delegate = self;
    collectionview.scrollEnabled = NO;
    collectionview.backgroundColor = [UIColor clearColor];
    
    [self addSubview:collectionview];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.panel_array.count;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    ChatMenuPanelCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ChatMenuPanelCell" forIndexPath:indexPath];
    
    NSDictionary *dic = self.panel_array[indexPath.row];
    
    cell.image_view.image = [UIImage imageNamed:dic[@"icon"]];
    cell.title_label.text = dic[@"title"];
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    if (self.delegate && [self.delegate respondsToSelector:@selector(collectionView:didSelectItemAtIndexPath:)]) {
        [self.delegate collectionView:collectionView didSelectItemAtIndexPath:indexPath];
    }
}

@end
