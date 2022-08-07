//
//  MomentLiveStreamCell.m
//  Folder
//
//  Created by chen on 2022/6/7.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "MomentLiveStreamCell.h"
#import "Utils.h"
#import "UserEntity.h"
#import <libksygpulive.h>
#import "WatchLiveStreamController_v2.h"
#import "FloatView.h"
#import <SDWebImage.h>
#import "LiveStreamPlayListView.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated"

@interface MomentLiveStreamCell ()

@property (weak, nonatomic) IBOutlet UIButton *avatar_btn;
@property (weak, nonatomic) IBOutlet UIButton *location_btn;
@property (weak, nonatomic) IBOutlet UIButton *comment_btn;
@property (weak, nonatomic) IBOutlet UIButton *like_btn;

@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *time_label;
@property (weak, nonatomic) IBOutlet UIImageView *image_view;
@property (weak, nonatomic) IBOutlet UIView *container_view;

@property (nonatomic, strong) KSYMoviePlayerController *player;
@property (nonatomic, strong) NSDictionary *dic;

@property (weak, nonatomic) IBOutlet UIVisualEffectView *blur_view;
@property (weak, nonatomic) IBOutlet UILabel *live_ended_label;

@property (nonatomic, assign) BOOL isInterrupted;
@end

@implementation MomentLiveStreamCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    [self setupObservers];
}

-(void)fill_view:(NSDictionary *)dic{
    _dic = dic;
    
    self.title_label.text = dic[@"app"];
    NSString *url = _dic[@"cover_image"][@"image_url_large"];
    [self.image_view sd_setImageWithURL:[NSURL URLWithString:url]];
}

-(void)startPlaying{

    if (self.player.isPlaying == NO) {
        
        NSString *tcUrl = [Utils streamEncrypt:_dic];
        tcUrl = [NSString stringWithFormat:@"%@/%@/%@",_dic[@"host"],_dic[@"app"],_dic[@"stream"]];

        [self.player reset:YES];
        [self.player setUrl:[NSURL URLWithString:tcUrl]];
        
        _player.view.frame = self.image_view.bounds;
        if (_player.view.superview != self) {
            [self.container_view addSubview:_player.view];
        }
        [_player prepareToPlay];
        self.blur_view.hidden = NO;
        self.live_ended_label.hidden = YES;
    }
}

-(void)stopPlaying{
    if (_player.isPlaying) {
        [_player reset:YES];
        self.isInterrupted = NO;
    }
}

-(void)willMoveToWindow:(UIWindow *)newWindow{
    if (newWindow == nil) {
        [self stopPlaying];
        self.isInterrupted = YES;
    }else{
        if (self.isInterrupted) {
            [self startPlaying];
        }
    }
}

- (void)setupObservers
{
    [[NSNotificationCenter defaultCenter]addObserver:self
                selector:@selector(handlePlayerNotify:)
                name:(MPMoviePlayerPlaybackDidFinishNotification)
                object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self
                selector:@selector(handlePlayerNotify:)
                name:(MPMoviePlayerPlaybackStateDidChangeNotification)
                object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self
                    selector:@selector(handlePlayerNotify:)
                    name:(MPMoviePlayerSuggestReloadNotification)
                    object:nil];
}

-(void)handlePlayerNotify:(NSNotification *)noti{
    if (noti.object != self.player) {
        return;
    }
    
    if (_player.playbackState == MPMoviePlaybackStatePlaying) {
        self.live_ended_label.hidden = YES;
        self.blur_view.hidden = YES;
    }else{
        self.live_ended_label.hidden = YES;
        self.blur_view.hidden = NO;
    }
    
    //直播结束
    if ([noti.name isEqualToString:MPMoviePlayerPlaybackDidFinishNotification]) {
        [_player reset:YES];
        self.live_ended_label.hidden = NO;
        self.blur_view.hidden = NO;
    }
    else if ([noti.name isEqualToString:MPMoviePlayerSuggestReloadNotification]){
        [_player reload:_player.contentURL flush:YES mode:MPMovieReloadMode_Accurate];
    }
}
    
- (IBAction)to_livestream_vc:(id)sender {
   
    LiveStreamPlayListView *view = [[UINib nibWithNibName:@"LiveStreamPlayListView" bundle:nil]instantiateWithOwner:nil options:nil].firstObject;
    
    UIViewController *vc = UIApplication.sharedApplication.keyWindow.rootViewController;
    
    CGRect cellFrame = [vc.view convertRect:self.container_view.frame fromView:self.superview];
    
    view.originFrame = cellFrame;
    view.player = self.player;
    
    view.stream_list = @[_dic,_dic,_dic];
    view.completion = ^{
        
        self->_player = [[KSYMoviePlayerController alloc]init];
        self->_player.bufferTimeMax = 0;
        [self->_player setTimeout:5 readTimeout:5];
        self->_player.view.userInteractionEnabled = NO;
        
        [self startPlaying];
    };
    
    [view showAnimated];
}

-(KSYMoviePlayerController *)player{
    if (_player == nil) {
        _player = [[KSYMoviePlayerController alloc]init];
        _player.bufferTimeMax = 0;
        [_player setTimeout:4 readTimeout:4];
        _player.view.userInteractionEnabled = NO;
    }
    return _player;
}

@end
#pragma clang diagnostic pop
