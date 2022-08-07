//
//  LiveStreamPlayList_TableCell.m
//  Folder
//
//  Created by chen on 2022/6/14.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "LiveStreamPlayList_TableCell.h"
#import "LiveStreamChatPanelCell.h"
#import "LiveStreamClearPanelCell.h"
#import "Utils.h"
#import "IMClient.h"

@interface LiveStreamPlayList_TableCell ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UIVisualEffectView *blur_view;
@property (weak, nonatomic) IBOutlet UILabel *live_ended_label;

@end

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated"

@implementation LiveStreamPlayList_TableCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"LiveStreamChatPanelCell" bundle:nil] forCellWithReuseIdentifier:@"LiveStreamChatPanelCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"LiveStreamClearPanelCell" bundle:nil] forCellWithReuseIdentifier:@"LiveStreamClearPanelCell"];
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    layout.itemSize = UIScreen.mainScreen.bounds.size;
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.minimumLineSpacing = 0;
    layout.minimumInteritemSpacing = 0;
    self.collectionview.collectionViewLayout = layout;
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(handlePlayerNotify:) name:MPMoviePlayerPlaybackStateDidChangeNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(handlePlayerNotify:) name:MPMoviePlayerPlaybackDidFinishNotification object:nil];
}

-(void)setPlayer:(KSYMoviePlayerController *)player{
    if (_player == nil) {
        _player = player;
        [self.contentView insertSubview:_player.view atIndex:0];

        self.blur_view.hidden = YES;
        self.live_ended_label.hidden = YES;
        
        //加入群组
        GroupPacket *group = [[GroupPacket alloc]init];
        group.actionType = ActionType_Join;
        group.group_id = _dic[@"group_id"];
        [IMClient.sharedClient sendPacket:group];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            
            [self.collectionview scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:1 inSection:0] atScrollPosition:UICollectionViewScrollPositionCenteredHorizontally animated:NO];
        });
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{

            LiveStreamChatPanelCell *cell = (id)[self.collectionview cellForItemAtIndexPath:[NSIndexPath indexPathForRow:1 inSection:0]];
            [cell startPlaying];
        });
    }
}

-(void)mutePlaying{
    if (_player == nil) {
        _player = [[KSYMoviePlayerController alloc]initWithContentURL:[NSURL URLWithString:[Utils streamEncrypt:self.dic]]];
        _player.bufferTimeMax = 0;
        _player.shouldMute = YES;
        [_player setTimeout:5 readTimeout:5];
        _player.view.userInteractionEnabled = NO;
        _player.videoDecoderMode = MPMovieVideoDecoderMode_DisplayLayer;
        [_player prepareToPlay];
        [self.contentView insertSubview:_player.view atIndex:0];
    }else{
        if (_player.isPlaying == NO) {
            _player.shouldMute = YES;
            [_player reset:YES];
            [_player setUrl:[NSURL URLWithString:[Utils streamEncrypt:self.dic]]];
            [_player prepareToPlay];
        }
    }
    if (_player.isPlaying == NO) {
        self.blur_view.hidden = NO;
        self.live_ended_label.hidden = YES;
    }
}

-(void)soundPlaying{
    _player.shouldMute = NO;
    [self.collectionview scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:1 inSection:0] atScrollPosition:UICollectionViewScrollPositionNone animated:NO];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        LiveStreamChatPanelCell *cell = (id)[self.collectionview cellForItemAtIndexPath:[NSIndexPath indexPathForRow:1 inSection:0]];
        [cell startPlaying];
    });
    
    UIApplication.sharedApplication.idleTimerDisabled = YES;
    
    //加入群组
    GroupPacket *group = [[GroupPacket alloc]init];
    group.actionType = ActionType_Join;
    group.group_id = _dic[@"group_id"];
    [IMClient.sharedClient sendPacket:group];
}

-(void)stopPlaying{
    [_player reset:YES];
    GroupPacket *group = [[GroupPacket alloc]init];
    group.actionType = ActionType_Leave;
    group.group_id = _dic[@"group_id"];
    [IMClient.sharedClient sendPacket:group];
    
    [self.collectionview scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:UICollectionViewScrollPositionNone animated:NO];
    
    LiveStreamChatPanelCell *cell = (id)[self.collectionview cellForItemAtIndexPath:[NSIndexPath indexPathForRow:1 inSection:0]];
    [cell stopPlaying];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return 2;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == 0) {
        LiveStreamClearPanelCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LiveStreamClearPanelCell" forIndexPath:indexPath];
        
        return cell;
    }
    else{
        LiveStreamChatPanelCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LiveStreamChatPanelCell" forIndexPath:indexPath];
        
        cell.info_dic = self.dic;

        return cell;
    }
}

-(void)handlePlayerNotify:(NSNotification *)noti{
    if (noti.object != self.player) {
        return;
    }
    
    if (_player.playbackState == MPMoviePlaybackStatePlaying) {
        self.blur_view.hidden = YES;
        self.live_ended_label.hidden = YES;
    }
    
    //直播 结束
    if ([noti.name isEqualToString:MPMoviePlayerPlaybackDidFinishNotification]) {

        [_player reset:YES];
        self.blur_view.hidden = NO;
        self.live_ended_label.hidden = NO;
    }
    else if ([noti.name isEqualToString:MPMoviePlayerSuggestReloadNotification]){
        [_player reload:_player.contentURL flush:YES mode:MPMovieReloadMode_Accurate];
    }
}

- (void)dealloc
{
    [_player stop];
    _player = nil;
    
    GroupPacket *group = [[GroupPacket alloc]init];
    group.group_id = _dic[@"group_id"];
    group.actionType = ActionType_Leave;
    [IMClient.sharedClient sendPacket:group];
    
    UIApplication.sharedApplication.idleTimerDisabled = NO;
}
@end

#pragma clang diagnostic pop
