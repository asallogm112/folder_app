//
//  AlignLeftFlowLayout.m
//  Folder
//
//  Created by chen on 2020/6/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "AlignLeftFlowLayout.h"

@interface AlignLeftFlowLayout ()

@property (nonatomic, strong) NSMutableArray *temp_array;

@end

@implementation AlignLeftFlowLayout

-(NSArray<__kindof UICollectionViewLayoutAttributes *> *)layoutAttributesForElementsInRect:(CGRect)rect{
        
    NSArray *attributes = [[super layoutAttributesForElementsInRect:rect] copy];
    if (self.scrollDirection == UICollectionViewScrollDirectionHorizontal) {
        return attributes;
    }
    
    CGFloat previous_y = 0;
    
    for (UICollectionViewLayoutAttributes *attr in attributes) {
        CGFloat y = attr.frame.origin.y;
        
        if (previous_y != y) {
            [self relayoutFrame];
            [self.temp_array addObject:attr];
        }else{
            [self.temp_array addObject:attr];
        }
        previous_y = y;
    }
    [self relayoutFrame];
    return attributes;
}

-(void)relayoutFrame{
    
    CGFloat item_spacing = self.minimumInteritemSpacing;
    CGFloat inset_left = self.sectionInset.left;
    
    if (self.temp_array.count > 0) {
        UICollectionViewLayoutAttributes *attr = self.temp_array[0];
        id<UICollectionViewDelegateFlowLayout> layout = (id)self.collectionView.delegate;
        if ([layout respondsToSelector:@selector(collectionView:layout:insetForSectionAtIndex:)]) {
            inset_left = [layout collectionView:self.collectionView layout:self insetForSectionAtIndex:attr.indexPath.section].left;
        }
    }
    
    CGFloat origin_x = inset_left;
    _maxFrameY = 0;
    for (UICollectionViewLayoutAttributes *attr in _temp_array) {
        CGRect frame = attr.frame;
        frame.origin.x = origin_x;
        attr.frame = frame;
        origin_x = origin_x + frame.size.width + item_spacing;
        
        CGFloat maxFrameY = frame.origin.y + frame.size.height;
        if (maxFrameY > _maxFrameY) {
            _maxFrameY = maxFrameY;
        }
    }
    [self.temp_array removeAllObjects];
}

-(NSMutableArray *)temp_array{
    if (_temp_array == nil) {
        _temp_array = [NSMutableArray new];
    }
    return _temp_array;
}

@end
