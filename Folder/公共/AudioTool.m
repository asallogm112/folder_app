//
//  AudioTool.m
//  NettyTest
//
//  Created by chen on 2020/1/6.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "AudioTool.h"
#import <AVKit/AVKit.h>
#import "VideoResourceLoader.h"

@interface AudioTool()<AVAudioPlayerDelegate>

@property (nonatomic, strong) AVAudioPlayer *audioPlayer;
@property (nonatomic, strong) VideoResourceLoader *video_loader;
@end

@implementation AudioTool

static AudioTool *_instance;

+(instancetype)instance{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance=[[self alloc]init];
        [_instance setup];
    });
    return _instance;
}

-(void)setup{
    self.player = [AVPlayer playerWithPlayerItem:nil];
    self.player.actionAtItemEnd = AVPlayerActionAtItemEndPause;
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playerDidPlayToEndTime:) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
    
    VideoResourceLoader *video_loader = [VideoResourceLoader new];
    self.video_loader = video_loader;
    
}

//https://sf3-cdn-tos.douyinstatic.com/obj/ies-music/6944490886118017799.mp3
-(void)setCurrentAudioURL:(NSURL *)currentAudioURL{
    
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:nil];
    [[NSNotificationCenter defaultCenter] postNotificationName:AVPlayerItemDidPlayToEndTimeNotification object:@"区别系统调用"];//区别 -提示音
    
    _currentAudioURL = currentAudioURL; //must in this postion, IDK why
    
    if (_currentAudioURL == nil) {
        [self.player pause];
    }
    else{
        //_currentAudioURL = [NSURL URLWithString:@"https://sf3-cdn-tos.douyinstatic.com/obj/ies-music/6944490886118017799.mp3"];
        AVPlayerItem *player_item = [self.video_loader playerItemWithURL:_currentAudioURL];
        [self.player replaceCurrentItemWithPlayerItem:player_item];
    }
}
 
-(void)playerDidPlayToEndTime:(NSNotification *)noti{
     
    if (![noti.object isKindOfClass:[NSString class]]) {
        [self audioPlayToEnd];//make sound -di
    }
    _currentAudioURL = nil;
}
 
-(void)audioPlayToEnd{
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryAmbient error:nil];
    NSString *path = [[NSBundle mainBundle] pathForResource:@"audio_play_end" ofType:@"caf"];
    NSURL *url = [NSURL fileURLWithPath:path];
    
    self.audioPlayer = [[AVAudioPlayer alloc]initWithContentsOfURL:url error:nil];
    self.audioPlayer.delegate = self;
    [self.audioPlayer prepareToPlay];
    [self.audioPlayer play];
}

-(void)makeAudioSentAndReceivedSound{ //音频发送接收 -提示音 - 滴一声
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryAmbient error:nil];
    NSString *path = [[NSBundle mainBundle] pathForResource:@"audio_send_receive" ofType:@"caf"];
    NSURL *url = [NSURL fileURLWithPath:path];
    
    self.audioPlayer = [[AVAudioPlayer alloc]initWithContentsOfURL:url error:nil];
    self.audioPlayer.delegate = self;
    [self.audioPlayer prepareToPlay];
    [self.audioPlayer play];
}

-(void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag{
    self.audioPlayer = nil;
}

@end
