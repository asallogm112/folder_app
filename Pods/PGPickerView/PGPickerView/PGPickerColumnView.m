//
//  PGPickerColumnView.m
//  PGPickerView
//
//  Created by piggybear on 2017/7/26.
//  Copyright © 2017年 piggybear. All rights reserved.
//

#import "PGPickerColumnView.h"
#import "PGPickerColumnCell.h"
#import "PGPickerTableView.h"

@interface PGPickerColumnView()<UITableViewDelegate, UITableViewDataSource>
@property (nonatomic) CGFloat rowHeight;

@property (nonatomic, weak) UIView *upView;
@property (nonatomic, weak) UIView *centerView;
@property (nonatomic, weak) UIView *downView;

@property (nonatomic, weak) PGPickerTableView *upTableView;
@property (nonatomic, weak) PGPickerTableView *centerTableView;
@property (nonatomic, weak) PGPickerTableView *downTableView;

@property (nonatomic, assign) CGFloat offset;
@property (nonatomic, assign) NSInteger offsetCount;
@property (nonatomic) CGFloat upLinePosY;

@property (nonatomic, assign) CGFloat upLineHeight;
@property (nonatomic, assign) CGFloat downLineHeight;

@property (nonatomic, assign) CGFloat showCount;

@property (nonatomic, assign) BOOL isSubViewLayouted;
@property (nonatomic, assign) CGFloat circumference;
@property (nonatomic, assign) CGFloat radius;

@property(nonatomic, assign) BOOL copyCycleScroll;
@property (nonatomic, assign) NSInteger copyOffsetCount;

@property(nonatomic, assign) BOOL isSelectedRow;
@end

@implementation PGPickerColumnView

#define kWidth self.frame.size.width
#define kHeight self.frame.size.height

static NSString *const cellReuseIdentifier = @"PGPickerColumnCell";

- (instancetype)initWithFrame:(CGRect)frame rowHeight:(CGFloat)rowHeight upLineHeight:(CGFloat)upLineHeight downLineHeight:(CGFloat)downLineHeight isCycleScroll:(BOOL)isCycleScroll datas:(NSArray *)datas {
    if (self = [super initWithFrame:frame]) {
        _isCycleScroll = isCycleScroll;
        _copyCycleScroll = isCycleScroll;
        _rowHeight = rowHeight;
        _upLineHeight = upLineHeight;
        _downLineHeight = downLineHeight;
        self.backgroundColor = [UIColor clearColor];
        _upLinePosY = (self.bounds.size.height - _rowHeight) / 2 - _upLineHeight;
        NSInteger index = _upLinePosY / _rowHeight;
        _offsetCount = index + 1;
        _offset = _offsetCount * _rowHeight - _upLinePosY;
        if (_offset == _rowHeight) {
            _offset = 0;
            _offsetCount -= 1;
        }
        _showCount = (frame.size.height / _rowHeight - 1) / 2;
        _circumference = _rowHeight * _showCount * 2 - 25;
        _radius = _circumference / M_PI * 2;
        _copyOffsetCount = _offsetCount;
        
        [self setupCycleScrollWithDatas:datas];
        [self setupView];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (_isSubViewLayouted) {
        return;
    }
    _isSubViewLayouted = true;
}

- (void)setupCycleScrollWithDatas:(NSArray *)datas {
    if (self.frame.size.height >= _rowHeight * datas.count) {
        _isCycleScroll = false;
    }else {
        _isCycleScroll = _copyCycleScroll;
    }
    if (_isCycleScroll) {
        _offsetCount = 0;
    }else {
        _offsetCount = _copyOffsetCount;
    }
}

- (void)setupView {
    CGFloat upViewHeight = kHeight / 2 - _rowHeight / 2 - _upLineHeight;
    CGFloat centerViewPosY = upViewHeight + _upLineHeight;
    CGFloat downViewPosY = centerViewPosY + _rowHeight + _downLineHeight;
    
    UIView *upView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, kWidth, upViewHeight)];
    
    upView.clipsToBounds = true;
    [self addSubview:upView];
    _upView = upView;
    
    UIView *downView = [[UIView alloc]initWithFrame:CGRectMake(0, downViewPosY, kWidth, kHeight - downViewPosY)];
    
    downView.clipsToBounds = true;
    [self addSubview:downView];
    _downView = downView;
    
    UIView *centerView = [[UIView alloc]initWithFrame:CGRectMake(0, centerViewPosY, kWidth, _rowHeight)];
    
    centerView.clipsToBounds = true;
    [self addSubview:centerView];
    _centerView = centerView;
    [self setupTableView];
}

- (void)setupTableView {
    {
        CGRect frame = self.bounds;
        frame.origin.y = -_offset;
        frame.size.height += _offset;
        PGPickerTableView *tableView = [[PGPickerTableView alloc]initWithFrame:frame style:UITableViewStylePlain];
        [tableView registerClass:[PGPickerColumnCell class] forCellReuseIdentifier:cellReuseIdentifier];
        tableView.delegate = self;
        tableView.dataSource = self;
        tableView.showsVerticalScrollIndicator = false;
        tableView.showsHorizontalScrollIndicator = false;
        [_upView addSubview:tableView];
        _upTableView = tableView;
    }
    {
        CGRect frame = [self convertRect:_upTableView.frame toView:_centerView];
        PGPickerTableView *tableView = [[PGPickerTableView alloc]initWithFrame:frame style:UITableViewStylePlain];
        [tableView registerClass:[PGPickerColumnCell class] forCellReuseIdentifier:cellReuseIdentifier];
        tableView.delegate = self;
        tableView.dataSource = self;
        tableView.showsVerticalScrollIndicator = false;
        tableView.showsHorizontalScrollIndicator = false;
        [_centerView addSubview:tableView];
        _centerTableView = tableView;
        [self bringSubviewToFront:tableView];
    }
    
    {
        CGRect frame = [self convertRect:_upTableView.frame toView:_downView];
        PGPickerTableView *tableView = [[PGPickerTableView alloc]initWithFrame:frame style:UITableViewStylePlain];
        [tableView registerClass:[PGPickerColumnCell class] forCellReuseIdentifier:cellReuseIdentifier];
        tableView.delegate = self;
        tableView.dataSource = self;
        tableView.showsVerticalScrollIndicator = false;
        tableView.showsHorizontalScrollIndicator = false;

        [_downView addSubview:tableView];
        _downTableView = tableView;
    }
}

- (NSInteger)setupSelectedRow {
    NSInteger row =  _centerTableView.contentOffset.y / _rowHeight +  0.5;
    if (_isCycleScroll) {
        CGFloat posY = _centerTableView.contentOffset.y + _copyOffsetCount * _rowHeight + _rowHeight / 2;
        NSInteger count = posY / (_datas.count * _rowHeight);
        CGFloat newPosY = (_centerTableView.contentOffset.y + _copyOffsetCount * _rowHeight) - (_datas.count * _rowHeight) * count;
        if (newPosY < 0) {
            newPosY = 0;
        }
        row =  newPosY / _rowHeight +  0.5;
    }
    return row;
}

- (void)setupTableViewScroll:(UITableView *)tableView animated:(BOOL)animated {
    CGPoint offsetPoint = CGPointMake(tableView.contentOffset.x, tableView.contentOffset.y + _rowHeight / 2);
    NSIndexPath *indexPath = [tableView indexPathForRowAtPoint: offsetPoint];
     [tableView scrollToRowAtIndexPath: indexPath atScrollPosition: UITableViewScrollPositionTop animated:animated];
}

- (void)selectRow:(NSInteger)row animated:(BOOL)animated {
    NSInteger newRow = row;
    if (_isCycleScroll) {
        newRow = row - _copyOffsetCount;
    }
    if (animated) {
        NSIndexPath *indexPath = [NSIndexPath indexPathForRow:newRow inSection:0];
        [_centerTableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionTop animated:true];
        _selectedRow = row;
        _isSelectedRow = true;
    }else {
        _centerTableView.contentOffset = CGPointMake(0, newRow * _rowHeight);
        [self scrollViewDidEndDecelerating: _centerTableView];
    }
}

#pragma mark - UIScrollViewDelegate
- (void)scrollViewDidScroll:(UITableView *)tableView {
    CGPoint offset = tableView.contentOffset;
    NSInteger rowHeight = _rowHeight;
    NSInteger posY = offset.y;
    NSInteger value = posY % rowHeight;
    CGFloat itemAngle = value * ((rowHeight / _radius) / rowHeight);
    
    if (_isCycleScroll) {
        if (posY < _rowHeight * _datas.count * 2) {
            posY = posY + _rowHeight * _datas.count;
        }
        if (posY > _rowHeight * _datas.count * 3) {
            posY = posY - _rowHeight * _datas.count;
        }
    }
    
    if (_centerTableView == tableView) {
        _upTableView.contentOffset = CGPointMake(0, posY);
        _downTableView.contentOffset = CGPointMake(0, posY);
        return;
    }
    
    if (tableView == _downTableView) {
        _centerTableView.contentOffset = CGPointMake(0, posY);
        if (!_isHiddenWheels) {
            [tableView.visibleCells enumerateObjectsUsingBlock:^(__kindof PGPickerColumnCell * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                NSUInteger index = idx - _showCount;
                NSInteger length = index * rowHeight;
                CGFloat angle = length / _radius - itemAngle;
                CGFloat scale = cos(angle / 2);
                [obj transformWith:angle scale:scale];
            }];
        }
        return;
    }
    
    if (tableView == _upTableView) {
        _centerTableView.contentOffset = CGPointMake(0, posY);
        if (!_isHiddenWheels) {
            [tableView.visibleCells enumerateObjectsUsingBlock:^(__kindof PGPickerColumnCell * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                NSUInteger index = _showCount - idx;
                NSInteger length = index * rowHeight;
                CGFloat angle = length / _radius + itemAngle;
                CGFloat scale = cos(angle / 2);
                [obj transformWith:angle scale: scale];
            }];
        }
    }
}

- (void)scrollViewDidEndDragging:(UITableView *)scrollView willDecelerate:(BOOL)decelerate{
    if (decelerate) return;
    [self scrollViewDidEndDecelerating:scrollView];
}

- (void)scrollViewDidEndDecelerating:(UITableView *)tableView {
    [self setupTableViewScroll:tableView animated:true];
    _selectedRow = [self setupSelectedRow];
}

- (void)scrollViewDidEndScrollingAnimation:(UITableView *)tableView {
    if (!_isSelectedRow) {
        [self setupTableViewScroll:tableView animated:false];
        NSUInteger row = [self setupSelectedRow];
        _selectedRow = row;
    }
    if (_isSelectedRow) {
        _isSelectedRow = false;
    }
    
}

#pragma mark - row logic
- (NSUInteger)numberOfRowsInTableView {
    return _datas.count + _offsetCount * 2;
}

#pragma mark - UITableViewDataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (_isCycleScroll) {
        return 10;
    }
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [self numberOfRowsInTableView];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    PGPickerColumnCell *cell = [tableView dequeueReusableCellWithIdentifier:cellReuseIdentifier];
    NSInteger row = indexPath.row - _offsetCount;
    
    if (indexPath.row < _offsetCount || row >= _datas.count) {
        cell.label.attributedText = [[NSAttributedString alloc] initWithString: @""];
        cell.contentView.backgroundColor = [UIColor clearColor];
    }else {
        cell.label.attributedText = _datas[row];
        cell.contentView.backgroundColor = _viewBackgroundColors[row];
        
        if (!_isHiddenWheels) {
            if (tableView == _downTableView) {
                NSUInteger index = row - _selectedRow;
                NSInteger length = index * _rowHeight;
                CGFloat angle = length / _radius;
                CGFloat scale = cos(angle / 2);
                [cell transformWith:angle scale:scale];
            }else if (tableView == _upTableView) {
                NSUInteger index = _selectedRow - row;
                NSInteger length = index * _rowHeight;
                CGFloat angle = length / _radius;
                CGFloat scale = cos(angle / 2);
                [cell transformWith:angle scale:scale];
            }
        }
    }
    if (tableView == _centerTableView) {
        cell.label.textColor = _textColorOfSelectedRow;
        cell.label.font = _textFontOfSelectedRow;
    }else {
        cell.label.textColor = [self textColorOfOtherRow:row];
        cell.label.font = [self textFontOfOtherRow:row];
    }
    return cell;
}

#pragma mark - UITableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSInteger row = indexPath.row;
    if (row < _offsetCount || row >= _datas.count + _offsetCount) {
        return;
    }
    UITableViewScrollPosition position = UITableViewScrollPositionTop;
    if (_isCycleScroll) {
        position = UITableViewScrollPositionMiddle;
    }
    row = indexPath.row - _offsetCount;
    [tableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:indexPath.row - _offsetCount inSection: indexPath.section] animated:true scrollPosition:position];
    _selectedRow = indexPath.row - _offsetCount;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if ([self numberOfRowsInTableView] - 1 == indexPath.row && !_isCycleScroll) {
        CGFloat tmp = _offsetCount * _rowHeight - _upLinePosY;
        if (_rowHeight > 44) {
            return fabs(tmp - _rowHeight);
        }
    }
    return _rowHeight;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return _rowHeight;
}

#pragma mark - Setter
- (void)setSelectedRow:(NSUInteger)selectedRow {
    _selectedRow = selectedRow;
    if (_datas.count > selectedRow) {
        NSAttributedString *attriString = _datas[selectedRow];
        _textOfSelectedRow = attriString.string;
    }
    if (_delegate && [_delegate respondsToSelector:@selector(pickerColumnView:didSelectRow:)]) {
        [_delegate pickerColumnView:self didSelectRow:selectedRow];
    }
    if (_delegate && [_delegate respondsToSelector:@selector(pickerColumnView:title:didSelectRow:)]) {
        [_delegate pickerColumnView:self title:_textOfSelectedRow didSelectRow:selectedRow];
    }
}

- (void)setDatas:(NSArray *)datas {
    _datas = datas;
    [self setupCycleScrollWithDatas:datas];
    [self safeReloadData];
}

#pragma mark - other
- (UIFont *)textFontOfOtherRow:(NSInteger)row {
    if (_delegate && [_delegate respondsToSelector:@selector(pickerColumnView:textFontOfOtherRow:InComponent:)]) {
        return [_delegate pickerColumnView:self textFontOfOtherRow:row InComponent:_component];
    }
    return _textFontOfOtherRow;
}

- (UIColor *)textColorOfOtherRow:(NSInteger)row {
    if (_delegate && [_delegate respondsToSelector:@selector(pickerColumnView:textColorOfOtherRow:InComponent:)]) {
        return [_delegate pickerColumnView:self textColorOfOtherRow:row InComponent:_component];
    }
    return _textColorOfOtherRow;
}

- (void)safeReloadData {
    [_centerTableView reloadData];
    [_upTableView reloadData];
    [_downTableView reloadData];
    
    NSInteger index =  [self setupSelectedRow];
    NSAttributedString *attriString = [[NSAttributedString alloc]initWithString:@""];
    if (_datas.count > index) {
        attriString = _datas[index];
        _textOfSelectedRow = attriString.string;
    }
}


@end
