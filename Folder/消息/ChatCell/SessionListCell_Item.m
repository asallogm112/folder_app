//
//  SessionListCell_Item.m
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "SessionListCell_Item.h"
#import "BasePacket.h"
#import <SDWebImage.h>
#import "UserEntity.h"
#import "ChatSession.h"

@interface SessionListCell_Item ()<UIGestureRecognizerDelegate>{
    
    UIView *_aboveView; //置顶
    UIView *_belowView; //删除
    BOOL _isPanning; //OR set tableview.scrollEnable = NO;
    UITableView *_tableView; //super tableview
    UILongPressGestureRecognizer *_longPress; //super longPress, 会 reset btns show status.
    UIView *_selectedBackgroundView; //点击 cell, dark gray ->改别的颜色
    CGFloat _fontSize;
}

@property (weak, nonatomic) IBOutlet UIImageView *sticky_top_image;

@end

@implementation SessionListCell_Item

-(void)awakeFromNib{
    [super awakeFromNib];
    
    _fontSize = 16;
    
    _selectedBackgroundView = [[UIView alloc]initWithFrame:self.frame];
    CGFloat rgb = 230/255.0;
    _selectedBackgroundView.backgroundColor = [UIColor colorWithRed:rgb green:rgb blue:rgb alpha:1];
    
    self.selectedBackgroundView = _selectedBackgroundView;
    
    [self setup];
}

-(void)setup{
    
    CGFloat screenWidth = UIScreen.mainScreen.bounds.size.width;
    CGFloat height = 70;
    _belowView = [[UIView alloc]initWithFrame:CGRectMake(screenWidth, 0, 300, height)];
    _belowView.backgroundColor = [UIColor grayColor];
    
    UIButton *belowBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, [self btnWidth:@"置顶"], height)];
    [belowBtn setTitle:@"置顶" forState:(UIControlStateNormal)];
    belowBtn.titleLabel.font = [UIFont systemFontOfSize:_fontSize];
    [belowBtn setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
    [belowBtn addTarget:self action:@selector(clickAction:) forControlEvents:(UIControlEventTouchUpInside)];
    
    self.leftBtn = belowBtn;
    
    [_belowView addSubview:belowBtn];
    [self addSubview:_belowView];
    
    _aboveView = [[UIView alloc]initWithFrame:CGRectMake(screenWidth, 0, 300, height)];
    _aboveView.backgroundColor = [UIColor redColor];
    
    UIButton *aboveBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, [self btnWidth:@"删除"], height)];
    [aboveBtn setTitle:@"删除" forState:(UIControlStateNormal)];
    aboveBtn.titleLabel.font = [UIFont systemFontOfSize:_fontSize];
    [aboveBtn setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
    [aboveBtn addTarget:self action:@selector(clickAction:) forControlEvents:(UIControlEventTouchUpInside)];
    
    self.rightBtn = aboveBtn;
    
    [_aboveView addSubview:aboveBtn];
    [self addSubview:_aboveView];
    
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc]initWithTarget:self action:@selector(handlePan:)];
    pan.delegate = self;
    [self addGestureRecognizer:pan];
    
    //for 显示按钮的时候,点击hide
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(handleTap:)];
    tap.delegate = self;
    [self.contentView addGestureRecognizer:tap];
    
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]initWithTarget:self action:@selector(handleTap:)];
    longPress.delegate = self;
    [self.contentView addGestureRecognizer:longPress];
}

-(void)fill_view:(ChatSession *)session{
      
    NSString *avatar_url;
    
    if ([session.sender_id isEqualToString:UserEntity.sharedUser.user_id]) { //myself
        self.nameLabel.text = session.receiver_name;
        avatar_url = session.receiver_avatar;
    }else{
        self.nameLabel.text = session.sender_name;
        avatar_url = session.sender_avatar;
    }
    
    if (session.unread_count > 0) {
        self.badge_label.hidden = NO;
        self.badge_label.text = [NSString stringWithFormat:@"%d",session.unread_count];
    }else{
        self.badge_label.hidden = YES;
    }
    
    if (session.sticky_on_top >= 1) { // sticky_on_top
        
        self.sticky_top_image.hidden = NO;
        [self.leftBtn setTitle:@"取消置顶" forState:(UIControlStateNormal)];
        self.leftBtn.frame = CGRectMake(0, 0, [self btnWidth:@"取消置顶"], 70);
    }else{
        self.sticky_top_image.hidden = YES;
        [self.leftBtn setTitle:@"置顶" forState:(UIControlStateNormal)];
        self.leftBtn.frame = CGRectMake(0, 0, [self btnWidth:@"置顶"], 70);
    }
    
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_url] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
    [self setTime:session.create_timestamp];
    
    switch (session.msg_type) {
        case MsgType_Text:
            self.lastMsgLabel.text = session.text;
            break;
        case MsgType_Image:
            self.lastMsgLabel.text = @"[图片]";
            break;
        case MsgType_Audio:
            self.lastMsgLabel.text = @"[语音]";
            break;
        case MsgType_Video:
            self.lastMsgLabel.text= @"[视频]";
            break;
        case MsgType_Location:
            self.lastMsgLabel.text = @"[位置]";
            break;
        default:
            break;
    }
}

-(void)setTime:(int)timestamp{
     
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timestamp];
    NSCalendar *calendar = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
    [calendar setFirstWeekday:2];
    
    NSCalendarUnit unit = NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay | NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitWeekday;
    NSDateComponents *cellTime = [calendar components:unit fromDate:date];
    NSDateComponents *nowTime = [calendar components:unit fromDate:[NSDate date]];
    
    if (cellTime.day == nowTime.day) {
        self.timeLabel.text=[NSString stringWithFormat:@"%02zd:%02zd",cellTime.hour,cellTime.minute];
    }else if ((nowTime.day - cellTime.day) == 1){
        self.timeLabel.text = @"昨天";
    }else if ((nowTime.day - cellTime.day) == 2){
        self.timeLabel.text = @"两天前";
    }else if ((nowTime.day - cellTime.day) == 3){
        self.timeLabel.text = @"三天前";
    }else{
        self.timeLabel.text = [NSString stringWithFormat:@"%zd/%02zd/%02zd",cellTime.year,cellTime.month,cellTime.day];
    }
}

#pragma mark ------- 左滑按钮 ---------
-(void)prepareForReuse{
    [super prepareForReuse];
    [self hideAnimted:NO];
}

-(void)clickAction:(id)sender{
    
    [self hideAnimted:YES];
}

-(void)didMoveToSuperview{
    [super didMoveToSuperview];
    
    UIView *view = self.superview;
    
    do {
        if ([view isKindOfClass:[UITableView class]]) {
            _tableView = (id)view;
            [_tableView.panGestureRecognizer addObserver:self forKeyPath:@"state" options:(NSKeyValueObservingOptionNew) context:nil];
            break;
        }
    } while ((view = view.superview));
}

-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context{
    
    UIGestureRecognizerState state = [change[NSKeyValueChangeNewKey] integerValue];
    
    if (state == UIGestureRecognizerStateBegan) {
        
        [self hideAnimted:YES];
        
    }else if (state == UIGestureRecognizerStateFailed){
        UIGestureRecognizer *gesture = object;
        CGPoint locationInView = [gesture locationInView:_tableView];
        
        if(CGRectContainsPoint(self.frame, locationInView) == NO){ //点击的不是self
            [self hideAnimted:YES];
        }
    }
}

-(void)setHighlighted:(BOOL)highlighted animated:(BOOL)animated{
    if (self.contentView.frame.origin.x < 0) {
        [super setHighlighted:NO animated:NO];
    }else{
        [super setHighlighted:highlighted animated:animated];
    }
}

-(void)handlePan:(UIPanGestureRecognizer *)gesture{
    
    CGRect contentFrame = self.contentView.frame;
    
    CGFloat total_btn_width = [self btnWidth:self.leftBtn.titleLabel.text] + [self btnWidth:self.rightBtn.titleLabel.text];

    if (gesture.state == UIGestureRecognizerStateBegan) { //required
        //nope for _isPanning set NO
    }else if (gesture.state == UIGestureRecognizerStateChanged) {
        
        if (contentFrame.origin.x <= 0) {
            CGPoint translation = [gesture translationInView:self];
            
            CGRect aboveFrame = _aboveView.frame;
            CGRect belowFrame = _belowView.frame;
                        
            if (contentFrame.origin.x <= - total_btn_width && translation.x < 0) { //translation.x < 0, 继续左滑, 右滑 不限制
                
                contentFrame.origin.x = MIN(0, contentFrame.origin.x + translation.x / 4);
                belowFrame.origin.x = MIN(self.frame.size.width, belowFrame.origin.x + translation.x/4);
                aboveFrame.origin.x = MIN(self.frame.size.width, aboveFrame.origin.x + translation.x/4/2);
                
            }else{
                
                NSString *right_title = self.rightBtn.titleLabel.text;
                
                CGFloat right_width = [self btnWidth:right_title];
                
                CGFloat ratio = right_width / total_btn_width;
                
                contentFrame.origin.x = MIN(0, contentFrame.origin.x + translation.x);
                belowFrame.origin.x = MIN(self.frame.size.width, belowFrame.origin.x + translation.x); //MIN() for 超出右边
                aboveFrame.origin.x = MIN(self.frame.size.width, aboveFrame.origin.x + translation.x * ratio);
            }
            
            self.contentView.frame = contentFrame;
            _aboveView.frame = aboveFrame;
            _belowView.frame = belowFrame;
        }
        [gesture setTranslation:CGPointZero inView:self];
    }else {

        _isPanning = NO; //OR tableview.scrollEnable = NO;
        
        CGPoint velocity = [gesture velocityInView:self];
        
        if (contentFrame.origin.x < - total_btn_width / 2 || velocity.x < -1000) { //show threhold
            
            [self showAnimted];
            
        }else if (contentFrame.origin.x > - total_btn_width / 2 || velocity.x > 600) {
            
            [self hideAnimted:YES];
        }
    }
}

-(void)handleTap:(UIPanGestureRecognizer *)gesture{
    
    if (gesture.state == UIGestureRecognizerStateBegan || gesture.state == UIGestureRecognizerStateEnded) {
        [self hideAnimted:YES];
    }
}

-(CGFloat)btnWidth:(NSString *)title{
    
    CGSize size = [title sizeWithAttributes:@{NSFontAttributeName:[UIFont systemFontOfSize:_fontSize]}];
    
    return size.width + 20 * 2;
}

-(void)showAnimted{
    CGFloat total_btn_width = [self btnWidth:@"删除"] + [self btnWidth:self.leftBtn.titleLabel.text];
    
    CGRect frame_content = self.contentView.frame;
    frame_content.origin.x = -total_btn_width;
    
    CGRect frame_below = _belowView.frame;
    frame_below.origin.x = CGRectGetWidth(self.frame) - total_btn_width;
    
    CGRect frame_above = _aboveView.frame;
    frame_above.origin.x = CGRectGetWidth(self.frame) - [self btnWidth:@"置顶"];;
    
    [UIView animateWithDuration:0.2 animations:^{
        self.contentView.frame = frame_content;
        self->_belowView.frame = frame_below;
        self->_aboveView.frame = frame_above;
    }];
    
}

-(void)hideAnimted:(BOOL)animated{
     
    if (self.contentView.frame.origin.x >= 0 && _belowView.frame.origin.x >= self.frame.size.width) {
        return;
    }

    CGRect frame_content = self.contentView.frame;
    frame_content.origin.x = 0;
    
    CGRect frame = _belowView.frame;
    frame.origin.x = CGRectGetWidth(self.frame);
    
    if (animated) {
        [UIView animateWithDuration:0.2 animations:^{
            self.contentView.frame = frame_content;
            self->_belowView.frame = frame;
            self->_aboveView.frame = frame;
        }];
    }else{
        self.contentView.frame = frame_content;
        self->_belowView.frame = frame;
        self->_aboveView.frame = frame;
    } 
}

#pragma mark -- delegate --
- (BOOL)gestureRecognizerShouldBegin:(UIPanGestureRecognizer *)gesture{
    
    if ([gesture isKindOfClass:[UIPanGestureRecognizer class]]) {
        
        CGPoint velocity = [gesture velocityInView:self.contentView];
        
        if (fabs(velocity.x) > fabs(velocity.y)) {
            
            _isPanning = YES;
            [self resetOtherCells];
            return YES;
        }else{
            return NO;
        }
    }
    return YES;
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gesture shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGesture{
    
    if ([gesture isKindOfClass:[UIPanGestureRecognizer class]]) {
        
        return !_isPanning;
    }
    return YES;
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gesture shouldReceiveTouch:(UITouch *)touch{
    if ([gesture isKindOfClass:[UITapGestureRecognizer class]] || [gesture isKindOfClass:[UILongPressGestureRecognizer class]]) {
        
        if (self.contentView.frame.origin.x < 0) { //按钮显示时, 拦截点击事件,点击hide
            return YES;
        }else{
            return NO;
        }
    }
    return YES;
}

-(void)resetOtherCells{
    
    for (SessionListCell_Item *cell in _tableView.visibleCells) {
        if (cell != self && [cell isKindOfClass:[self class]]) {
            [cell hideAnimted:YES];
        }
    }
}

- (void)dealloc{
    [_tableView.panGestureRecognizer removeObserver:self forKeyPath:@"state"];
}
@end
