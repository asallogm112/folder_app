//
//  LiveStreamPlayListCell.m
//  Folder
//
//  Created by chen on 2022/6/14.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "LiveStreamPlayListCell.h"
#import "LiveStreamChatPanelCell.h"
#import "LiveStreamClearPanelCell.h"
#import "Utils.h"

@interface LiveStreamPlayListCell ()<UICollectionViewDataSource,UICollectionViewDelegate>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UIVisualEffectView *blur_view;

@end

@implementation LiveStreamPlayListCell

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
}

-(void)setPlayer:(KSYMoviePlayerController *)player{
    if (_player == nil) {
        _player = player;
        [self insertSubview:_player.view atIndex:0];
        self.blur_view.hidden = YES;
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.collectionview scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:1 inSection:0] atScrollPosition:UICollectionViewScrollPositionCenteredHorizontally animated:NO];
        });
    }
}

-(void)mutePlaying{
    if (_player == nil) {
        _player = [[KSYMoviePlayerController alloc]initWithContentURL:[NSURL URLWithString:[Utils streamEncrypt:self.dic]]];
        _player.bufferTimeMax = 0;
        _player.shouldMute = YES;
        [_player setTimeout:4 readTimeout:4];
        _player.view.userInteractionEnabled = NO;
        _player.videoDecoderMode = MPMovieVideoDecoderMode_DisplayLayer;
        [_player prepareToPlay];
        [self insertSubview:_player.view atIndex:0];
    }else{
        if (_player.isPlaying == NO) {
            _player.shouldMute = YES;
            [_player reset:YES];
            [_player setUrl:[NSURL URLWithString:[Utils streamEncrypt:self.dic]]];
            [_player prepareToPlay];
        }
    }
}

-(void)soundPlaying{
    _player.shouldMute = NO;
    [self.collectionview scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:1 inSection:0] atScrollPosition:UICollectionViewScrollPositionCenteredHorizontally animated:NO];
}

-(void)stopPlaying{
    [_player reset:YES];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return 2;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == 0) {
        LiveStreamClearPanelCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LiveStreamClearPanelCell" forIndexPath:indexPath];
        
        return cell;
    }else{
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
    }if (_player.playbackState == MPMoviePlaybackStateStopped) {
        self.blur_view.hidden = NO;
    }
}

-(void)prepareForReuse{
    [super prepareForReuse];
    self.blur_view.hidden = NO;
    [self.collectionview scrollToItemAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:UICollectionViewScrollPositionCenteredHorizontally animated:NO];
}

- (void)dealloc
{
    [_player stop];
    _player = nil;
}
@end
