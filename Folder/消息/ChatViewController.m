//
//  ChatViewController.m
//  NettyTest
//
//  Created by chen on 2019/12/31.
//  Copyright © 2019 CJ. All rights reserved.
//

#import "ChatViewController.h"
#import "UserEntity.h"
#import <MJExtension.h> 
#import "IMClient.h"
#import "MeChatCell_Text.h"
#import "YouChatCell_Text.h"
#import "ChatCell_Time.h"
#import <SDWebImage.h>
#import "MeChatCell_Audio.h"
#import "YouChatCell_Audio.h"
#import "AudioRecorderView.h"
#import "DBTool.h"
#import "HttpClient.h"
#import "RecorderButton.h"
#import "ChatCell_Recording.h"
#import "Utils.h"
#import "ChatTableView.h"
#import "PhotoPickerController.h"
#import "AudioTool.h"
#import "MeChatCell_Image.h"
#import "InteractiveNavigationController.h"
#import "ChatSession.h"
#import "YouChatCell_Image.h"
#import "ChatMenuPanel.h"
#import "AbstractPacket.h"
#import "PoiViewController.h"
#import "MeChatCell_Location.h"
#import "YouChatCell_Location.h"
#import "LocationController.h"
#import "AssetAlbumModel.h"
#import "SessionSettingController.h"
#import "VideoExport.h"
#import "MeChatCell_Video.h"
#import "YouChatCell_Video.h"
#import <UserNotifications/UserNotifications.h>

@interface ChatViewController ()<UITextViewDelegate,UITableViewDataSource,UITableViewDelegate,
                                IMClientDelegate,ChatRecorderDelegate,UICollectionViewDelegate>{
    UIEdgeInsets _safeAreaInsets;
}

@property (weak, nonatomic) IBOutlet ChatTableView *tableview;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;

@property (weak, nonatomic) IBOutlet UIButton *audioBtn;
@property (weak, nonatomic) IBOutlet UIButton *plusBtn;
@property (weak, nonatomic) IBOutlet UITextView *input_field;
@property (weak, nonatomic) IBOutlet UIView *btm_panel_container;
@property (weak, nonatomic) IBOutlet RecorderButton *recorderBtn;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *panel_height_constraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *input_height_constraint;

@property (nonatomic, strong) NSMutableArray *msgArray;
@property (nonatomic, assign) BOOL triggerScrollToBottom; //消息 置底部

@property (nonatomic, strong) NSString *inputCache; //输入缓存 -切换语音,返回之前输入内容
@property (nonatomic, strong) NSString *userRootDir;

@property (nonatomic, strong) ChatMenuPanel *menu_panel;

@property (nonatomic, assign) BOOL showingMenuPanel; //消息 置底部
@property (nonatomic, assign) BOOL isDragging;
@end

@implementation ChatViewController

- (void)viewDidLoad {
    [super viewDidLoad];
       
    self.msgArray = [NSMutableArray new];
    self.tableview.estimatedRowHeight = 0; //required
      
    NSString *dir = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    self.userRootDir = [dir stringByAppendingPathComponent:[Utils md5:UserEntity.sharedUser.user_id]];
        
    self.recorderBtn.delegate = self;
    self.recorderBtn.sender_id = UserEntity.sharedUser.user_id;
    
    //我的cell
    [self.tableview registerNib:[UINib nibWithNibName:@"MeChatCell_Text" bundle:nil] forCellReuseIdentifier:@"MeChatCell_Text"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MeChatCell_Image" bundle:nil] forCellReuseIdentifier:@"MeChatCell_Image"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MeChatCell_Audio" bundle:nil] forCellReuseIdentifier:@"MeChatCell_Audio"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MeChatCell_Video" bundle:nil] forCellReuseIdentifier:@"MeChatCell_Video"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MeChatCell_Location" bundle:nil] forCellReuseIdentifier:@"MeChatCell_Location"];
      
    //对方cell
    [self.tableview registerNib:[UINib nibWithNibName:@"YouChatCell_Text" bundle:nil] forCellReuseIdentifier:@"YouChatCell_Text"];
    [self.tableview registerNib:[UINib nibWithNibName:@"YouChatCell_Image" bundle:nil] forCellReuseIdentifier:@"YouChatCell_Image"];
    [self.tableview registerNib:[UINib nibWithNibName:@"YouChatCell_Audio" bundle:nil] forCellReuseIdentifier:@"YouChatCell_Audio"];
    [self.tableview registerNib:[UINib nibWithNibName:@"YouChatCell_Video" bundle:nil] forCellReuseIdentifier:@"YouChatCell_Video"];
    [self.tableview registerNib:[UINib nibWithNibName:@"YouChatCell_Location" bundle:nil] forCellReuseIdentifier:@"YouChatCell_Location"];
    
    //时间 && recording... cell
    [self.tableview registerNib:[UINib nibWithNibName:@"ChatCell_Recording" bundle:nil] forCellReuseIdentifier:@"ChatCell_Recording"];
    [self.tableview registerNib:[UINib nibWithNibName:@"ChatCell_Time" bundle:nil] forCellReuseIdentifier:@"ChatCell_Time"];
    
    
    __weak typeof(self) weakSelf = self;
    self.tableview.refreshHandler = ^{
        
        __strong typeof(self) strongSelf = weakSelf;
        if (strongSelf.msgArray.count < 2) {
            return;
        }
        
        ChatMsgPacket *msg = strongSelf.msgArray[strongSelf.msgArray.count - 2]; //-2 : 第一条为 time cell, 第二条, 才是最后一条信息
        
        NSArray *array = [DBTool msgArrayFrom_id:msg.id dui_fang_id:strongSelf.receiver_id];
        [strongSelf.msgArray addObjectsFromArray:array];
        
        CGSize beforeSize = strongSelf.tableview.contentSize;
        [strongSelf.tableview reloadData];
        CGSize afterSize = strongSelf.tableview.contentSize;
        CGFloat currentOffset = strongSelf.tableview.contentOffset.y;
        
        CGFloat offsetY = afterSize.height - beforeSize.height + currentOffset + strongSelf.tableview.contentInset.top;
        
        [strongSelf.tableview setContentOffset:CGPointMake(0, offsetY - 44) animated:NO]; //加载更多后, 锚点在 之前offset
        if (array.count < kChatPageSize) {
            [strongSelf.tableview disableRefreshing];
        }
    };
    
    NSArray *history = [DBTool msgArrayFrom_id:10000 * 10000 dui_fang_id:_receiver_id]; //100000 默认的 offset id
    [self.msgArray addObjectsFromArray:history];

    if (history.count >= kChatPageSize) {
        [self.tableview enableRefreshing];
    }else{
        [self.tableview disableRefreshing];
    }
    
    self.triggerScrollToBottom = YES;
    [self.tableview reloadData];
    
    self.titleLabel.text = self.receiver_name;
    
    if (self.menu_panel.superview == nil) { //放后面添加, 因为用到 btm_panel_container.bounds
        [self.btm_panel_container addSubview:self.menu_panel];
    }
}

-(void)viewSafeAreaInsetsDidChange{
    [super viewSafeAreaInsetsDidChange];
    _safeAreaInsets = self.view.safeAreaInsets;
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    
    [[IMClient sharedClient] addDelegate:self];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(ClearCurrentSession:) name:@"ClearCurrentSession" object:nil];
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    
    AudioTool.instance.currentAudioURL = nil;
    
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
}

-(void)viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:animated];
    
    [[IMClient sharedClient] removeDelegate:self];
}

-(void)ClearCurrentSession:(id)sender{
    [self.msgArray removeAllObjects];
    [self.tableview reloadData];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.msgArray.count;
}

//didEndDisplayingCell  willDisplayCell
-(void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (self.triggerScrollToBottom == YES) {
        [self scrollToBottom];
        if (indexPath.row == self.msgArray.count - 1){ //if 最后一个cell
            self.triggerScrollToBottom = NO;
            [self update_msg_status_read];
        }
    }
    if (self.isDragging && self.triggerScrollToBottom == NO) {
        ChatMsgPacket *msg = [[self.msgArray reverseObjectEnumerator] allObjects][indexPath.row];
        
        if (msg.msg_type != MsgType_Time
            && msg.msg_status != MsgStatus_Read
            && [msg.sender_id isEqualToString:self.receiver_id]) {
            
            msg.msg_status = MsgStatus_Read;
            [IMClient.sharedClient sendMsgReceipt:msg];
        }
    }
}

-(void)update_msg_status_read{
    
    NSArray *visibleRows = [self.tableview indexPathsForVisibleRows];
    for (NSIndexPath *indexPath in visibleRows) {
        ChatMsgPacket *msg = [[self.msgArray reverseObjectEnumerator] allObjects][indexPath.row];
        
        if ([msg.sender_id isEqualToString:self.receiver_id]
            && msg.msg_status != MsgStatus_Read
            && msg.msg_type != MsgType_Time) {
            
            msg.msg_status = MsgStatus_Read;
            [IMClient.sharedClient sendMsgReceipt:msg];
        }
    }
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    ChatMsgPacket *msg = [[self.msgArray reverseObjectEnumerator] allObjects][indexPath.row];
    
    if (msg.msg_type == MsgType_Time) { //时间 cell 20 + 10 + 10 高度
        
        return 40;
    }
    else if (msg.msg_type == MsgType_Text){ //计算文本消息高度 -动态
        
        return [MeChatCell_Text calculateHeight:msg];
    }
    else if (msg.msg_type == MsgType_Audio){ //语音默认68 高度
        
        return 42 + 5 + 10;
    }
    else if (msg.msg_type == MsgType_Image){ //图片高度 -动态计算
        
        return [MeChatCell_Image calculate_height:msg] + 5 + 10; //pad-top + pad-btm
    }
    else if (msg.msg_type == MsgType_Video){ //视频高度
        
        return [MeChatCell_Video calculate_height:msg] + 5 + 10;
    }
    else if (msg.msg_type == MsgType_Location){ //location高度
        
        return 160 + 5 + 10;
    }
    return 42 + 5 + 10;
}
 
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
     
    ChatMsgPacket *msg = [[self.msgArray reverseObjectEnumerator] allObjects][indexPath.row];
    
    if (msg.msg_type == MsgType_Time) { //时间cell
        
        ChatCell_Time *cell = [tableView dequeueReusableCellWithIdentifier:@"ChatCell_Time"];
        [cell setTime:msg.create_timestamp];
        
        return cell;
        
    }else if (msg.msg_type == MsgType_AudioRecording){ // 正在录音 cell...
        
        ChatCell_Recording *cell = [tableView dequeueReusableCellWithIdentifier:@"ChatCell_Recording"];
          
        [cell startAnimation];
        
        return cell;
    }
    //---end 上面为 时间cell 和 录音cell ---------------
    
    if ([msg.sender_id isEqualToString:UserEntity.sharedUser.user_id]) { //我自己发送的消息
        
        if (msg.msg_type == MsgType_Text) { // 我 - 文本
            
            MeChatCell_Text *cell = [tableView dequeueReusableCellWithIdentifier:@"MeChatCell_Text"];
             
            [cell fill_view:msg];
            
            cell.failedBtn.tag = indexPath.row;
            [cell.failedBtn addTarget:self action:@selector(resendMsg:) forControlEvents:(UIControlEventTouchUpInside)];
            
            return cell;
        }
        else if(msg.msg_type == MsgType_Image){ // 我 - 图片
            
            MeChatCell_Image *cell = [tableView dequeueReusableCellWithIdentifier:@"MeChatCell_Image"];
            
            [cell fill_view:msg];
            
            cell.failedBtn.tag = indexPath.row;
            [cell.failedBtn addTarget:self action:@selector(resendMsg:) forControlEvents:(UIControlEventTouchUpInside)];
            
            return cell;
        }
        else if (msg.msg_type == MsgType_Audio){ // 我 - 语音
            
            MeChatCell_Audio *cell=[tableView dequeueReusableCellWithIdentifier:@"MeChatCell_Audio"];
              
            [cell fill_view:msg];
            
            cell.failedBtn.tag = indexPath.row;
            [cell.failedBtn addTarget:self action:@selector(resendMsg:) forControlEvents:(UIControlEventTouchUpInside)];
            
            return cell;
        }
        else if(msg.msg_type == MsgType_Video){ //me video
            
            MeChatCell_Video *cell = [tableView dequeueReusableCellWithIdentifier:@"MeChatCell_Video"];
            
            [cell fill_view:msg];
            
            cell.failedBtn.tag = indexPath.row;
            [cell.failedBtn addTarget:self action:@selector(resendMsg:) forControlEvents:(UIControlEventTouchUpInside)];
            
            return cell;
        }
        else if(msg.msg_type == MsgType_Location){
            
            MeChatCell_Location *cell = [tableView dequeueReusableCellWithIdentifier:@"MeChatCell_Location"];
            
            [cell fill_view:msg];
            
            cell.map_btn.tag = indexPath.row;
            [cell.map_btn addTarget:self action:@selector(location_msg_clicked:) forControlEvents:(UIControlEventTouchUpInside)];
            
            cell.failedBtn.tag = indexPath.row;
            [cell.failedBtn addTarget:self action:@selector(resendMsg:) forControlEvents:(UIControlEventTouchUpInside)];
            
            return cell;
        }
        
        return [UITableViewCell new];
    }else{ //对方
        
        if (msg.msg_type == MsgType_Text) { // 对方 - text
            
            YouChatCell_Text *cell = [tableView dequeueReusableCellWithIdentifier:@"YouChatCell_Text"];
            
            [cell fill_view:msg];
            
            return cell;
        }
        else if (msg.msg_type == MsgType_Audio){ //对方 - audio
            
            YouChatCell_Audio *cell = [tableView dequeueReusableCellWithIdentifier:@"YouChatCell_Audio"];
            
            [cell fill_view:msg];
            
            return cell;
        }
        else if (msg.msg_type == MsgType_Image){ //对方 - image
            YouChatCell_Image *cell = [tableView dequeueReusableCellWithIdentifier:@"YouChatCell_Image"];
            
            [cell fill_view:msg];
            
            return cell;
        }
        else if (msg.msg_type == MsgType_Video){ //对方 - video
            YouChatCell_Video *cell = [tableView dequeueReusableCellWithIdentifier:@"YouChatCell_Video"];
            
            [cell fill_view:msg];
            
            return cell;
        }
        else if (msg.msg_type == MsgType_Location){ //对方 - location
            YouChatCell_Location *cell = [tableView dequeueReusableCellWithIdentifier:@"YouChatCell_Location"];
            
            [cell fill_view:msg];
            cell.map_btn.tag = indexPath.row;
            [cell.map_btn addTarget:self action:@selector(location_msg_clicked:) forControlEvents:(UIControlEventTouchUpInside)];
            return cell;
        }
        return [UITableViewCell new];
    }
}

#pragma mark -- 聊天 菜单面板 delegate --
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == 0) {
        [self didSelectAsset:PHAssetMediaTypeImage];
    }
    else if (indexPath.row == 1){
        [self didSelectAsset:PHAssetMediaTypeVideo];
    }
    else if (indexPath.row == 2){
        
    }else if (indexPath.row == 3){
        
        PoiViewController *vc = [[PoiViewController alloc]init];
        InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
        [self presentViewController:navi animated:YES completion:nil];
        
        vc.didSelectPOI = ^(BMKPoiInfo * _Nonnull poi) {
            
            ChatMsgPacket *location_msg = [[ChatMsgPacket alloc]init];
            
            location_msg.receiver_id = self.receiver_id;
            location_msg.receiver_name = self.receiver_name;
            location_msg.receiver_avatar = self.receiver_avatar;
            
            location_msg.msg_type = MsgType_Location;
            location_msg.latitude = poi.pt.latitude;
            location_msg.longitude = poi.pt.longitude;
            location_msg.text = poi.name;
            location_msg.sub_text = poi.address;
            
            [self didReceivePacket:location_msg packetType:location_msg.getPacketType];
            [IMClient.sharedClient sendMsg:location_msg];

        };
    }
}
 
#pragma mark --------- 位置 msg ---------
-(void)location_msg_clicked:(UIButton *)sender{
    ChatMsgPacket *msg = [[self.msgArray reverseObjectEnumerator] allObjects][sender.tag]; //倒叙
    
    LocationController *vc = [[LocationController alloc]init];
    vc.latitude = msg.latitude;
    vc.longitude = msg.longitude;
    vc.name = msg.text;
    vc.address = msg.sub_text;
    [self.navigationController pushViewController:vc animated:YES];
}
 
#pragma mark --------- send msg 发送消息 (在 UITextView delegate 中触发) ---------
- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text{
     
    if ([text isEqualToString:@"\n"]) { // \n 代表 ->点击了发送按钮
        
        NSString *text = textView.text;
        if (text.length > 0) {
             
            text = [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]]; //去除空格和换行
            if (text.length == 0) { //空白消息
                textView.text = @"";
                [self textViewDidChange:textView]; //重置为初始状态
                UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:@"不能发送空白消息" message:nil preferredStyle:(UIAlertControllerStyleAlert)];
                [alertVC addAction:[UIAlertAction actionWithTitle:@"确定" style:(UIAlertActionStyleDefault) handler:nil]];
                [self presentViewController:alertVC animated:YES completion:nil];
                return NO;
            }
            
            textView.text = @""; //text 重置为 ""
            [self textViewDidChange:textView]; //重置为初始状态
            
            ChatMsgPacket *msg = [ChatMsgPacket new];
            
            msg.receiver_id = self.receiver_id;
            msg.receiver_name = self.receiver_name;
            msg.receiver_avatar = self.receiver_avatar;
            msg.text = text;
            msg.msg_type = MsgType_Text;
            
            [self didReceivePacket:msg packetType:msg.getPacketType];
            [IMClient.sharedClient sendMsg:msg];
        }
        return NO;
    }
    return YES;
}

#pragma mark -- resendMsg
-(void)resendMsg:(UIButton *)sender{
    
    NSInteger index = sender.tag;
    ChatMsgPacket *msg = [[self.msgArray reverseObjectEnumerator] allObjects][index]; //倒叙
    msg.msg_status = MsgStatus_Sending;
    [self.tableview reloadData];
    
    [IMClient.sharedClient sendMsg:msg];// 消息 重新发送
}

#pragma mark -- 输入回调,动态设置textfield高度
- (void)textViewDidChange:(UITextView *)textView{
    CGSize size = [self.input_field sizeThatFits:self.input_field.frame.size];
    
    CGFloat height = size.height ; //inset-top + inset-btm = 8+8
    textView.scrollEnabled = NO;
    
    if (height > 100){
        height =  100;
        textView.scrollEnabled = YES;
    }
    [UIView animateWithDuration:0.2 animations:^{
        self.input_height_constraint.constant = height;
        [self.view layoutIfNeeded];
        [self scrollToBottom];
    }];
}
 
#pragma mark --keyboard notification
-(void)keyboardWillShow:(NSNotification *)noti{
    
    NSDictionary *infoDic = noti.userInfo;
    CGRect rect = [infoDic[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGFloat height = rect.size.height;
    
    height = height - _safeAreaInsets.bottom;
    
    double duration = [infoDic[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    
    [UIView animateWithDuration:duration animations:^{
        self.panel_height_constraint.constant = height;
        [self.view layoutIfNeeded];
        [self scrollToBottom]; //scrollToBottom 必须放在下面执行
    }];
}
    
-(void)keyboardWillHide:(NSNotification *)noti{
    
    if (self.showingMenuPanel == NO) {
        [UIView animateWithDuration:0.25 animations:^{
            self.panel_height_constraint.constant = 0;
            [self.view layoutIfNeeded];
            self.menu_panel.alpha = 0;
        }];
    }
}

#pragma mark ------ 语音 ------
- (IBAction)switch_audio:(id)sender {
    
    self.recorderBtn.hidden = !self.recorderBtn.hidden;
    
    if (self.recorderBtn.hidden) { //按钮已经隐藏, 说明现在是 输入状态
        self.input_field.text = self.inputCache;
        [self.input_field becomeFirstResponder];
        [self.audioBtn setImage:[UIImage imageNamed:@"chat_input_audio"] forState:(UIControlStateNormal)];
    }else{ //语音状态
        self.inputCache = self.input_field.text;
        self.input_field.text = @"";
        [self.audioBtn setImage:[UIImage imageNamed:@"chat_input_keyboard"] forState:(UIControlStateNormal)];
        [self.view endEditing:YES];
        [self keyboardWillHide:nil];
    }
    [self textViewDidChange:self.input_field];
    [self scrollToBottom];
}

- (void)audioRecorderStartRecording{ //insert recording cell
    ChatMsgPacket *msg = [ChatMsgPacket new];
    
    msg.msg_type = MsgType_AudioRecording;
    
    [self.msgArray insertObject:msg atIndex:0]; //放在第一个,因为 msgArray 会倒序
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.20 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.triggerScrollToBottom = YES; //触发消息置底部 flag
        [self.tableview reloadData];
    });
}

- (void)audioRecorderCancelled { //remove recording cell
    
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"self.msg_type = %d",MsgType_AudioRecording];
    NSArray *recording =  [self.msgArray filteredArrayUsingPredicate:predicate];
    
    if (recording.count > 0) {
        
        NSUInteger index = [[[_msgArray reverseObjectEnumerator] allObjects] indexOfObject:recording.firstObject];

        UITableViewCell *cell = [self.tableview cellForRowAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
        
        [self.msgArray removeObjectsInArray:recording];
        if (cell != nil) { //存在 recording cell
            [self.tableview deleteRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:index inSection:0]] withRowAnimation:(UITableViewRowAnimationRight)];
        }
    }
}

- (void)audioRecorderDidFinishRecording:(NSString *)relative_url duration:(int)duration {
    
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"self.msg_type = %d", MsgType_AudioRecording];
    NSArray *recording_cell =  [self.msgArray filteredArrayUsingPredicate:predicate];
    [self.msgArray removeObjectsInArray:recording_cell];
     
    ChatMsgPacket *audio_msg = [ChatMsgPacket new];
     
    audio_msg.receiver_id = self.receiver_id;
    audio_msg.receiver_name = self.receiver_name;
    audio_msg.receiver_avatar = self.receiver_avatar;
    
    audio_msg.msg_type = MsgType_Audio;
    audio_msg.duration = duration;
    
    audio_msg.audio_local_url = relative_url; //发送给对方时,relative_url 为nil,存入本地再设置
    
    [self didReceivePacket:audio_msg packetType:(PacketType_Chat)];
    
    NSString *disk_url = [self.userRootDir stringByAppendingPathComponent:relative_url];
    NSData *data = [NSData dataWithContentsOfFile:disk_url];
    
    [HttpClient uploadData:data file_format:@"mp3" success:^(NSString * _Nonnull oss_uri) {
          
        audio_msg.audio_url = oss_uri;
        [IMClient.sharedClient sendMsg:audio_msg];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)didSelectAsset:(PHAssetMediaType)media_type{
    
    PhotoPickerController *vc = [[PhotoPickerController alloc]init];
    vc.media_type = media_type;
    
    vc.selectAssetsBlock = ^(NSArray * _Nonnull assetArray) {
          
        for (AssetPhotoModel *asset in assetArray) {
            
            ChatMsgPacket *media_msg = [ChatMsgPacket new];
            
            media_msg.receiver_id = self.receiver_id;
            media_msg.receiver_name = self.receiver_name;
            media_msg.receiver_avatar = self.receiver_avatar;
             
            media_msg.image_width = asset.asset.pixelWidth;
            media_msg.image_height = asset.asset.pixelHeight;
            
            media_msg.image_local_url = asset.asset.localIdentifier;// localIdentifier
             
            if (asset.asset.mediaType == PHAssetMediaTypeVideo) { //uploadData video

                media_msg.msg_type = MsgType_Video;
                media_msg.duration = asset.asset.duration;
                media_msg.video_local_url = asset.videoURL.absoluteString;
                
                [self didReceivePacket:media_msg packetType:media_msg.getPacketType];
                [self upload_media_to_oss:asset packet:media_msg];
            }
            else if (asset.asset.mediaType == PHAssetMediaTypeImage) { //uploadData image
                
                media_msg.msg_type = MsgType_Image;
                
                [self didReceivePacket:media_msg packetType:media_msg.getPacketType];
                [self upload_media_to_oss:asset packet:media_msg];
            }
        }
    };
    InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
    [self presentViewController:navi animated:YES completion:nil];
}

-(void)upload_media_to_oss:(AssetPhotoModel *)asset packet:(ChatMsgPacket *)msg{
    
    if (asset.videoURL) { //https://folder-app.oss-cn-shanghai.aliyuncs.com/
        
        //3085522
        NSData *encodedData = [NSData dataWithContentsOfURL:asset.videoURL];//大的了 org: 13.56, byte:14220229
        NSLog(@"----encodedData before : %@ ---- : ",@"");
        
        [VideoExport exportVideoWithURL:asset.videoURL completion:^(NSData * _Nonnull encodedData) {
            
            NSString *path = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) firstObject];
            
            path = [path stringByAppendingPathComponent:@"hddevicectx"];
            
            NSData *data = [NSData dataWithContentsOfFile:path];
            
            NSLog(@"----encodedData after : %@ ---- : ",@""); //12.522

            [HttpClient uploadData:data file_format:@"mp4" success:^(NSString * _Nonnull oss_uri) {
                
                asset.videoURL = nil;
                msg.video_url = oss_uri;
                
                [self upload_media_to_oss:asset packet:msg];
                
            } failure:^(NSError * _Nonnull error) {
                
                msg.msg_status = MsgStatus_Failed;
                [self.tableview reloadData];
            }];
        }];
    }else if (asset.bigImage){
        
        NSData *data = UIImageJPEGRepresentation(asset.bigImage, 0.95);
        
        [HttpClient uploadData:data file_format:@"jpg" success:^(NSString * _Nonnull oss_uri) {
            
            msg.image_url = oss_uri;
            
            [[SDImageCache sharedImageCache] storeImage:asset.bigImage forKey:asset.asset.localIdentifier completion:nil];
            
            asset.bigImage = nil;
            
            [self upload_media_to_oss:asset packet:msg];
            
        } failure:^(NSError * _Nonnull error) {
            msg.msg_status = MsgStatus_Failed;
            [self.tableview reloadData];
        }];
        
    }else{

        [IMClient.sharedClient sendMsg:msg];
    }
}

- (IBAction)to_session_setting:(id)sender {
    SessionSettingController *vc = [[SessionSettingController alloc]init];
    vc.receiver_id = self.receiver_id;
    vc.receiver_name = self.receiver_name;
    vc.receiver_avatar = self.receiver_avatar;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark -- 图片,视频,位置, 菜单面板
- (IBAction)show_menu_panel:(id)sender {
    
    if (self.recorderBtn.hidden == NO) { //隐藏按钮, 切换为输入状态
        self.recorderBtn.hidden = YES;
        self.input_field.text = self.inputCache;
        [self.audioBtn setImage:[UIImage imageNamed:@"chat_input_audio"] forState:(UIControlStateNormal)];
        [self textViewDidChange:self.input_field];
    }
    
    if (self.panel_height_constraint.constant == 240) { //panel showing ... , 点击 切换到输入状态
        [self.input_field becomeFirstResponder];
    }else{
        
        self.showingMenuPanel = YES;
        [self.view endEditing:YES]; //constant > 240 == editing
        [UIView animateWithDuration:0.25 animations:^{
            
            self.menu_panel.alpha = 1;
            self.panel_height_constraint.constant = 240;
            [self.view layoutIfNeeded];
            [self scrollToBottom]; //后执行,此时  while constant == 240 or == 0, 执行无效
        } completion:^(BOOL finished) {
            self.showingMenuPanel = NO;
        }];
    }
}

-(ChatMenuPanel *)menu_panel{
    if (_menu_panel == nil) {
        _menu_panel = [[ChatMenuPanel alloc]initWithFrame:CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, 240)];
        _menu_panel.delegate = self;
        _menu_panel.alpha = 0;
    }
    return _menu_panel;
}

#pragma mark --Netty 回调
-(void)didReceivePacket:(AbstractPacket *)packet packetType:(PacketType)packetType{ //todo, 录音时,有新消息过来.
    
    if (packetType == PacketType_Chat) {
        
        ChatMsgPacket *chat_msg = (ChatMsgPacket *)packet;
        
        NSString *dui_fang_id;
        
        if ([chat_msg.sender_id isEqualToString:UserEntity.sharedUser.user_id]) {
            dui_fang_id = chat_msg.receiver_id;
        }
        else{
            dui_fang_id = chat_msg.sender_id;
        }
        
        if ([self.receiver_id isEqualToString:dui_fang_id]) { //接受的新消息 是当前聊天对象, 再做处理
            
            ChatMsgPacket *last_msg = self.msgArray.firstObject;
            int interval = chat_msg.create_timestamp - last_msg.create_timestamp;
             
            if (interval > 60 * 5 || last_msg == nil) { //超过 x 分钟 或者 是第一条消息 => 插入时间cell
                ChatMsgPacket *time_msg = [[ChatMsgPacket alloc]init];
                time_msg.msg_type = MsgType_Time;
                time_msg.sender_id = chat_msg.sender_id;
                time_msg.receiver_id = chat_msg.receiver_id;
                [self.msgArray insertObject:time_msg atIndex:0];
            }
            
            [self.msgArray insertObject:chat_msg atIndex:0]; //要插入到第一条, 数组是倒叙的
            
            self.triggerScrollToBottom = YES;
            [self.tableview reloadData];
            
            if (chat_msg.msg_type == MsgType_Audio) { //音频发送接收 -提示音 - 滴一声
                [AudioTool.instance makeAudioSentAndReceivedSound];
            }
        }else{ //别人的消息, 顶部弹 通知栏, todo (参考微信)
            
            NSDictionary *push_setting_dic = UserEntity.sharedUser.push_setting_dic;
            
            if ([push_setting_dic[@"new_msg_banner_enable"] boolValue]) {
                ChatMsgPacket *chat_msg = (ChatMsgPacket *)packet;
                
                UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc]init];
                content.title = chat_msg.sender_name;
                content.body = chat_msg.text;
                content.userInfo = [chat_msg mj_keyValues];
                
                if ([push_setting_dic[@"new_msg_sound_enable"] boolValue]) {
                    content.sound = [UNNotificationSound defaultSound];
                }
            
                UNTimeIntervalNotificationTrigger *trigger = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:1 repeats:NO];
                
                UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:dui_fang_id content:content trigger:trigger];
                [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request withCompletionHandler:nil];
            }
        }
    }else if (packetType == PacketType_Receipt){
         
        ReceiptPacket *receipt_msg = (ReceiptPacket *)packet;
        NSPredicate *predicate = [NSPredicate predicateWithFormat:@"msg_id == %d and sender_id == %@ and receiver_id == %@",receipt_msg.msg_id,receipt_msg.sender_id,receipt_msg.receiver_id];
        
        NSArray *array = [self.msgArray filteredArrayUsingPredicate:predicate]; //筛选结果应该为1条
        for (ChatMsgPacket *item in array) { //设置为 消息已发送成功
            item.msg_status = receipt_msg.msg_status;
        }
        if (array.count) {
            [self.tableview reloadData];
        }
    }
}

-(void)scrollToBottom{
    if (self.msgArray.count) { //滑动到 上方, 底部有新消息
//        CGFloat contentSize = self.tableview.contentSize.height - self.tableview.frame.size.height;
//        CGFloat offset_y = self.tableview.contentOffset.y;
//        BOOL animated = fabs(contentSize - offset_y) < 100;
        
        [self.tableview scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:(self.msgArray.count - 1) inSection:0] atScrollPosition:(UITableViewScrollPositionBottom) animated:NO]; //NO: 触发多次,if animated: 很难看
    }
}

//解决原生滑动键盘卡顿问题 onDrag
-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    
    self.isDragging = YES;
    if ([scrollView isKindOfClass:[UITextView class]] == NO) { //有可能是 输入框 滑动
        if (self.input_field.isFirstResponder) {
            [self.view endEditing:YES];
        }else{
            [[NSNotificationCenter defaultCenter] postNotificationName:UIKeyboardWillHideNotification object:nil];
        }
    }
}

-(void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate{
    self.isDragging = NO; //防止点击status bar 返回顶部, msg status = read
}
 
- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)didReceiveMemoryWarning{
    NSLog(@"---- : %@ ---- : ",@"didReceiveMemoryWarning");
}
@end
