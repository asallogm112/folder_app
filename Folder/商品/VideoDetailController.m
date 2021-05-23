//
//  VideoDetailController.m
//  Folder
//
//  Created by chen on 2021/2/18.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "VideoDetailController.h"
#import "VideoResourceLoader.h"
#import "PlayerLayerView.h"
#import "ProgressView.h"
#import <AVKit/AVKit.h>
#import "GoodsInfoPopView.h"
#import "HttpClient.h"

@interface VideoDetailController ()<UIGestureRecognizerDelegate>
 
@property (weak, nonatomic) IBOutlet UISlider *slider_view;
@property (weak, nonatomic) IBOutlet UILabel *progress_label;
@property (weak, nonatomic) IBOutlet UILabel *duration_label;
@property (weak, nonatomic) IBOutlet UIButton *play_btn;
@property (weak, nonatomic) IBOutlet UILabel *slide_label;
@property (weak, nonatomic) IBOutlet UIImageView *cover_image;
@property (weak, nonatomic) IBOutlet UIView *btm_container;

@property (weak, nonatomic) IBOutlet PlayerLayerView *player_layer_view;

@property (nonatomic, strong) id observer;
@property (nonatomic, strong) AVPlayer *player;

@property (nonatomic, strong) ProgressView *progress_view;
@property (nonatomic, strong) VideoResourceLoader *video_loader;

@property (nonatomic, strong) NSDictionary *goods_dic;

@property (nonatomic, strong) GoodsInfoPopView *goods_info_view;

@property (nonatomic, assign) CGFloat safeAreaTop;

@end

@implementation VideoDetailController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self addGestures];
    
    [self initialize: [NSURL URLWithString:@"https://folder-app.oss-cn-shanghai.aliyuncs.com/im/ff707f801f2199cc9a51db16f1096bb6/1613553298_1641132886.mp4"]];
}

-(void)viewSafeAreaInsetsDidChange{
    [super viewSafeAreaInsetsDidChange];
    
    UIEdgeInsets safeAreaInsets = self.view.safeAreaInsets;
    self.safeAreaTop = safeAreaInsets.top;
    
    CGFloat y = safeAreaInsets.top + 44; //+44 navi height
    
    CGSize screen_size = UIScreen.mainScreen.bounds.size;
    self.goods_info_view.frame = CGRectMake(0, y, screen_size.width, screen_size.height - y); //y在导航条下面
    
    [self.goods_info_view safeAreaInsetsDidChange:safeAreaInsets]; //告诉它, safeArea 是多少.
    [self.view addSubview:self.goods_info_view];
    
    [self.goods_info_view addObserver:self forKeyPath:@"frame" options:(NSKeyValueObservingOptionNew) context:nil];
}

-(void)fetch_data{
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:self.goods_id forKey:@"goods_id"];
    
    [HttpClient GET:@"goods/goods_detail" parameters:params success:^(id  _Nonnull json) {
        
        self.goods_dic = json[@"data"];
        self.goods_info_view.goods_dic = self.goods_dic;
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)initialize:(NSURL *)url{
    if (url == nil) {
        return;
    }
    
    VideoResourceLoader *video_loader = [VideoResourceLoader new];
    self.video_loader = video_loader;
    
    AVPlayerItem *player_item = [video_loader playerItemWithURL:url];
    AVPlayer *player = [AVPlayer playerWithPlayerItem:player_item];
    player.automaticallyWaitsToMinimizeStalling = NO;
    
    self.player = player;
       
    AVPlayerLayer *player_layer = (AVPlayerLayer *)self.player_layer_view.layer;
    [player_layer setPlayer:self.player];
    
    if (self.cover_image.image) {
        player_layer.frame = self.cover_image.frame; // url 为空时,showAnimted player_layer = nil ,此处再设置一遍frame
    }
     
    [self.slider_view addTarget:self action:@selector(handleSlide:) forControlEvents:UIControlEventValueChanged];
    [self.slider_view addTarget:self action:@selector(handleSlideUp:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside];
    
    [self.player addObserver:self forKeyPath:@"timeControlStatus" options:(NSKeyValueObservingOptionNew) context:nil];
    [player_item addObserver:self forKeyPath:@"status" options:(NSKeyValueObservingOptionNew) context:nil];
         
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playToEndTime) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
    
    [self addObserver];
    
    self.progress_view = [ProgressView showInView:self.view];
}

-(void)addGestures{
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(handleTap)];
    [self.view addGestureRecognizer:tap];
    
}

//instance methods
-(void)layout_cover_image:(CGSize)size{
    
    if (size.width == 0 || size.height == 0) {
        return;
    }
    CGFloat ratio = size.width / size.height;
    CGSize screen_size = UIScreen.mainScreen.bounds.size;
    CGFloat height = screen_size.width / ratio;
    
    self.cover_image.frame = CGRectMake(0, 0, screen_size.width, height);
    self.cover_image.center = CGPointMake(screen_size.width/2, screen_size.height/2);
}

-(void)addObserver{
    __weak typeof(self) weak_self = self;
    self.observer = [self.player addPeriodicTimeObserverForInterval:CMTimeMake(1, 1) queue:NULL usingBlock:^(CMTime time) {
        
        __strong typeof(self) self = weak_self;
        double progress = CMTimeGetSeconds(time);
        double duration = CMTimeGetSeconds(self.player.currentItem.duration);
        
        progress = round(progress);
        duration = round(duration);
        
        [self.slider_view setValue:progress/duration animated:YES];
        
        int minute = progress / 60;
        int seconds = (int)progress % 60;
        self.progress_label.text = [NSString stringWithFormat:@"%02d:%02d",minute,seconds];
        
        minute = duration / 60;
        seconds = (int)duration % 60;
        self.duration_label.text = [NSString stringWithFormat:@"%02d:%02d",minute,seconds];
    }];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(didEnterBackground) name:UIApplicationDidBecomeActiveNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(didEnterForeground) name:UIApplicationWillResignActiveNotification object:nil];
}
 
-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context{
    
    if ([keyPath isEqualToString:@"status"]) {
        if ([change[NSKeyValueChangeNewKey] integerValue] == AVPlayerItemStatusReadyToPlay) { //play
            [self.player play];
             
            if (self.progress_view) {
                [self.progress_view removeFromSuperview];
                self.progress_view = nil;
            }
        }
    }else if ([keyPath isEqualToString:@"timeControlStatus"]){ //control panel changed
        
        if (self.player.timeControlStatus == AVPlayerTimeControlStatusPlaying) {
            self.play_btn.hidden = YES;
            
            if (self.progress_view) {
                [self.progress_view removeFromSuperview];
                self.progress_view = nil;
            }
        }else{
            self.play_btn.hidden = NO;
        }
    }else if ([keyPath isEqualToString:@"loadedTimeRanges"]){ //load more
    }
}

-(void)didEnterBackground{
    [self.player pause];
}

-(void)didEnterForeground{
    [self.player pause];
}

-(void)playToEndTime{
    self.play_btn.hidden = NO;
}

-(void)handleSlide:(UISlider *)slider{
    
    if (self.observer) {
        [self.player removeTimeObserver:self.observer];
        self.observer = nil;
    }
    if (self.slide_label.hidden) {
        self.slide_label.hidden = NO;
    }
    float progress = slider.value;
    double duration = CMTimeGetSeconds(self.player.currentItem.duration);
    
    float seek = duration * progress;
     
    int seek_int = round(seek);
    int duration_int = round(duration);
     
    int minute = seek_int / 60;
    int seconds = seek_int % 60;
    
    int minute_2 = duration_int / 60;
    int seconds_2 = duration_int % 60;
    
    self.slide_label.text = [NSString stringWithFormat:@"%02d:%02d / %02d:%02d",minute,seconds,minute_2,seconds_2];
}

-(void)handleSlideUp:(UISlider *)slider{
    
    self.slide_label.hidden = YES;
    float value = slider.value;
    double duration = CMTimeGetSeconds(self.player.currentItem.duration);
    
    int seek = round(duration * value);
    
    [self.player seekToTime:CMTimeMake(seek, 1) completionHandler:^(BOOL finished) {
        [self addObserver];
    }];
}

- (IBAction)play_video:(id)sender {
    if (self.player.rate == 0) {
        self.play_btn.hidden = YES;
        if (CMTimeCompare(self.player.currentTime,self.player.currentItem.duration) == 0) {
            [self.player seekToTime:kCMTimeZero];
        }
        [self.player play];
    }else{
        [self.player pause];
        self.play_btn.hidden = NO;
    }
}

-(void)handleTap{
    [self play_video:nil];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)dealloc{
    if (self.observer) {
        [self.player removeTimeObserver:self.observer];
        self.observer = nil;
    }
    [self.player.currentItem removeObserver:self forKeyPath:@"status"];
    [self.player pause];
    self.player = nil;
}

@end
