//
//  AudioTool.m
//  NettyTest
//
//  Created by chen on 2020/1/6.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "AudioTool.h"
#import <AVKit/AVKit.h>

@interface AudioTool()<AVAudioPlayerDelegate>

@property (nonatomic, strong) AVAudioPlayer *audioPlayer;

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
    self.player=[AVPlayer playerWithPlayerItem:nil];
    self.player.actionAtItemEnd=AVPlayerActionAtItemEndPause;
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playerDidPlayToEndTime:) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
}
 
-(void)setCurrentUrl:(NSURL *)currentUrl{
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:nil];
    [[NSNotificationCenter defaultCenter] postNotificationName:AVPlayerItemDidPlayToEndTimeNotification object:@"区别系统调用"];//区别 -提示音
    _currentUrl = currentUrl;
    [self.player replaceCurrentItemWithPlayerItem:[AVPlayerItem playerItemWithURL:currentUrl]];
}
 
-(void)playerDidPlayToEndTime:(NSNotification *)noti{
     
    if (![noti.object isKindOfClass:[NSString class]]) {
        [self audioPlayToEnd];//make sound -di
    }
    _currentUrl = nil;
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

-(void)audioSentAndReceived{ //音频发送接收 -提示音 - 滴一声
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryAmbient error:nil];
    NSString *path = [[NSBundle mainBundle] pathForResource:@"audio_send_receive" ofType:@"caf"];
    NSURL *url = [NSURL fileURLWithPath:path];
    
    self.audioPlayer = [[AVAudioPlayer alloc]initWithContentsOfURL:url error:nil];
    self.audioPlayer.delegate = self;
    [self.audioPlayer prepareToPlay];
    [self.audioPlayer play];
}

-(void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag{
    player = nil;
    self.audioPlayer = player;
}

@end
