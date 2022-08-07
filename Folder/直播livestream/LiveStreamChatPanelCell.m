//
//  LiveStreamChatPanelCell.m
//  Folder
//
//  Created by chen on 2022/6/14.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "LiveStreamChatPanelCell.h"
#import "SDWebImage.h"
#import "LiveStreamChatCell.h"
#import "IMClient.h"
#import "PostCommentView.h"

@interface LiveStreamChatPanelCell ()<UITableViewDataSource,UITableViewDelegate,IMClientDelegate>
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *title_label;

@property (weak, nonatomic) IBOutlet UIButton *follow_btn;
@property (weak, nonatomic) IBOutlet UIButton *online_btn;
@property (weak, nonatomic) IBOutlet UIButton *unread_msgs_btn;

@property (nonatomic, strong) NSMutableArray *msgArray;
@property (nonatomic, assign) int unread_count;

@property (nonatomic, strong) PostCommentView *pop_view;
@property (nonatomic, assign) BOOL isOnBottom;

@end

@implementation LiveStreamChatPanelCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"LiveStreamChatCell" bundle:nil] forCellReuseIdentifier:@"LiveStreamChatCell"];
    
    self.tableview.estimatedRowHeight = 60;
}

-(void)setInfo_dic:(NSMutableDictionary *)info_dic{
    _info_dic = info_dic;
    
    NSDictionary *user_dic = _info_dic[@"user"];
    if (user_dic) {
        NSDictionary *avatar_dic = user_dic[@"avatar_image"];
        
        [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]]];
        
        self.name_label.text = user_dic[@"nickname"];
    }
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return _msgArray.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ChatPacket_Text *pkt = self.msgArray[indexPath.row];
    
    LiveStreamChatCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LiveStreamChatCell"];
    
    NSString *nickname = [NSString stringWithFormat:@"%@: ",pkt.sender_name];
    NSString *msg = [NSString stringWithFormat:@"%@",pkt.text];
    
    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc]init];
    
    UIColor *color = [UIColor colorWithRed:162/255.0 green:230/255.0 blue:253/255.0 alpha:1];
    [attr appendAttributedString:[[NSAttributedString alloc]initWithString:nickname attributes:@{NSForegroundColorAttributeName:color}]];
    
    [attr appendAttributedString:[[NSAttributedString alloc]initWithString:msg attributes:@{NSForegroundColorAttributeName:[UIColor whiteColor]}]];
    
    cell.msg_label.attributedText = attr;
    
    return cell;
}

- (IBAction)do_follow:(UIButton *)sender {
    
    if ([_info_dic[@"is_following"] boolValue]) {
        _info_dic[@"is_following"] = @"0";
        [_follow_btn setTitle:@"关注" forState:(UIControlStateNormal)];
        _follow_btn.backgroundColor = [_follow_btn.backgroundColor colorWithAlphaComponent:0.35];
    }else{
        _info_dic[@"is_following"] = @"1";
        [_follow_btn setTitle:@"已关注" forState:(UIControlStateNormal)];
        _follow_btn.backgroundColor = [_follow_btn.backgroundColor colorWithAlphaComponent:1];
    }
}

- (IBAction)pop_chat_input_panel:(id)sender {
    
    if (_pop_view == nil) {
        _pop_view = [[UINib nibWithNibName:@"PostCommentView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    }
    
    [_pop_view showAnimated];
    
    _pop_view.cancelBlock = ^(NSString * _Nonnull text) {
        
    };
    
    __weak typeof(self) ws = self;
    _pop_view.completionBlock = ^(NSString * _Nonnull text) {
      
        ChatPacket_Text *pkt = [ChatPacket_Text new];
        pkt.text = text;
        pkt.packet_type = PacketType_Live;
        pkt.receiver_id = ws.info_dic[@"group_id"];
        
        [IMClient.sharedClient sendPacket:pkt];
    };
}

-(void)didReceivePacket:(BasePacket *)packet packetType:(PacketType)packetType{
    if ([packet isKindOfClass:[ChatPacket class]]){
        ChatPacket *msg = (ChatPacket *)packet;
        if ([msg.receiver_id isEqualToString:_info_dic[@"group_id"]]) {
            [self.msgArray addObject:packet];
            [self.tableview reloadData];
            [self scrollToBottom];
        }
    }
}

-(void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == self.msgArray.count - 1) {
        self.isOnBottom = YES;
    }
    if (indexPath.row >= _msgArray.count - self.unread_count) {
        self.unread_count = 0;
        self.unread_msgs_btn.hidden = YES;
    }
}

-(void)tableView:(UITableView *)tableView didEndDisplayingCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.row == self.msgArray.count - 1) {
        self.isOnBottom = NO;
    }
}

-(void)scrollToBottom{
    if (_msgArray.count > 1) { //滑动到 上方, 底部有新消息
        
        if (self.isOnBottom) {
            self.unread_count = 0;
            self.unread_msgs_btn.hidden = YES;
            
            [self.tableview scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:(self.msgArray.count - 1) inSection:0] atScrollPosition:(UITableViewScrollPositionBottom) animated:YES];
        }else{
            self.unread_count += 1;
            NSString *title;
            if (_unread_count >= 100) {
                title = @"99+条新消息";
            }else{
                title = [NSString stringWithFormat:@"%d条新消息",self.unread_count];
            }
            self.unread_msgs_btn.hidden = NO;
            self.unread_msgs_btn.titleLabel.text = title;
            [self.unread_msgs_btn setTitle:title forState:(UIControlStateNormal)];
        }
    }
}

- (IBAction)scroll_to_unread_msg:(id)sender {
    if (_msgArray.count > 2) {
        [self.tableview scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:(self.msgArray.count - 1) inSection:0] atScrollPosition:(UITableViewScrollPositionBottom) animated:NO];
    }
}

-(void)willMoveToWindow:(UIWindow *)newWindow{
    if (newWindow == nil) {
        [IMClient.sharedClient removeDelegate:self];
    }
}

-(void)startPlaying{
    
    if ([IMClient.sharedClient addDelegate:self]) {
        ChatPacket_Text *tips = [ChatPacket_Text new];
        tips.sender_name = @"提示";
        NSString *text = @"欢迎来到直播间。直播间内禁止未成年人打赏礼物或进行直播/连麦，禁止主播诱导观众私下交易，直播及进行连麦时禁止出现违法违规、色情低俗、诱导欺诈、抽烟酗酒等内容。请谨慎判断，理性消费，避免财产及人身损失，如发现违规行为请及时投诉。";
        tips.text = text;
        [self.msgArray addObject:tips];
        [self.tableview reloadData];
    }
}

-(void)stopPlaying{
    [IMClient.sharedClient removeDelegate:self];
    [self.msgArray removeAllObjects];
    [self.tableview reloadData];
    self.unread_msgs_btn.hidden = YES;
}

-(NSMutableArray *)msgArray{
    if (_msgArray == nil) {
        _msgArray = [NSMutableArray new];
    }
    return _msgArray;
}

- (IBAction)show_goods_list:(id)sender {
    
}

- (IBAction)show_more_tools:(id)sender {
    
}

- (void)dealloc{
    [IMClient.sharedClient removeDelegate:self];
}
@end
