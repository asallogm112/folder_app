//
//  VideoPlayerView.m
//  Folder
//
//  Created by chen on 2020/6/19.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "VideoPlayerView.h"
#import <AVKit/AVKit.h>
#import "PlayerLayerView.h"
#import "PHAssetUtils.h"
#import <Photos/Photos.h>
#import "ProgressView.h"
#import "Toast.h"
#import "VideoResourceLoader.h"
#import <SDWebImage.h>
#import "VideoCache.h"


@interface VideoPlayerView ()<UIGestureRecognizerDelegate>

@property (weak, nonatomic) IBOutlet UISlider *slider_view;
@property (weak, nonatomic) IBOutlet UILabel *progress_label;
@property (weak, nonatomic) IBOutlet UILabel *duration_label;
@property (weak, nonatomic) IBOutlet UIButton *play_btn;
@property (weak, nonatomic) IBOutlet UILabel *slide_label;
@property (weak, nonatomic) IBOutlet UIImageView *cover_image;
@property (weak, nonatomic) IBOutlet UIView *btm_container;
@property (weak, nonatomic) IBOutlet UIButton *back_btn;
@property (weak, nonatomic) IBOutlet PlayerLayerView *player_layer_view;

@property (nonatomic, strong) id observer;
@property (nonatomic, strong) AVPlayer *player;
@property (nonatomic, assign) CGRect originalAnimationFrame;
@property (nonatomic, strong) ProgressView *progress_view;
@property (nonatomic, strong) VideoResourceLoader *video_loader;

@property (weak, nonatomic) IBOutlet UIView *main_view;
@property (nonatomic, assign) CGPoint gestureBeganLocation;

@end

@implementation VideoPlayerView

-(void)awakeFromNib{
    [super awakeFromNib];
    self.frame = UIScreen.mainScreen.bounds;
    
    [UIApplication.sharedApplication.keyWindow addSubview:self];
    
    self.player_layer_view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

    [self addGestures];
}

+(instancetype)showWithWeb:(NSDictionary *)dic originalAnimationFrame:(CGRect)originalAnimationFrame{
   
    VideoPlayerView *view = [[UINib nibWithNibName:@"VideoPlayerView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    
    UIImage *cacheImage = [[SDImageCache sharedImageCache] imageFromMemoryCacheForKey:dic[@"image_url_large"]];
    
    if (cacheImage) {
        view.cover_image.image = cacheImage;
        [view layout_cover_image:cacheImage.size];
    }
    else{
        
        [view.cover_image sd_setImageWithURL:[NSURL URLWithString:dic[@"image_url_small"]] completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
            
            if (view.cover_image.image == nil && image) { //可能大图先加载完, so 判断一下
                view.cover_image.image = image;
                [view layout_cover_image:image.size];
            }
        }];
        
        [view.cover_image sd_setImageWithURL:[NSURL URLWithString:dic[@"image_url_large"]] completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
            
            if (image) {
                view.cover_image.image = image;
                [view layout_cover_image:image.size];
            }
        }];
    }
    
    CGFloat width = [dic[@"image_width"] floatValue];
    CGFloat height = [dic[@"image_height"] floatValue];
    
    if (width == 0 || height == 0) {
        view.player_layer_view.frame = UIScreen.mainScreen.bounds;
    }
    else{
        [view layout_cover_image:CGSizeMake(width, height)];
    }
    
    [view initWithURL:[NSURL URLWithString:dic[@"video_url_fhd"]]];
    [view showAnimated:originalAnimationFrame];
    
    return view;
}

+(instancetype)showWithImage:(UIImage *)cover_image videoURL:(NSURL *)videoURL originalAnimationFrame:(CGRect)originalAnimationFrame{
   
    VideoPlayerView *view = [[UINib nibWithNibName:@"VideoPlayerView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    view.cover_image.image = cover_image;
    [view layout_cover_image:cover_image.size];
    [view initWithURL:videoURL];
    [view showAnimated:originalAnimationFrame];
    
    return view;
}

+(instancetype)showWithAsset:(AssetPhotoModel *)model originalAnimationFrame:(CGRect)originalAnimationFrame{
    
    UIImage *image = model.thumbImage;
    if (model.bigImage) {
        image = model.bigImage;
    }
    
    if (model.videoURL) {
        
        return [self showWithImage:image videoURL:model.videoURL originalAnimationFrame:originalAnimationFrame];
    }else{
        VideoPlayerView *view = [self showWithImage:image videoURL:nil originalAnimationFrame:originalAnimationFrame];
        
        view.progress_view = [ProgressView showInView:view];
        
        int request_id = [PHAssetUtils requestVideoURL:model.asset completion:^(AVURLAsset *asset, NSDictionary *info) {
            
            BOOL is_in_iCloud = [info[PHImageResultIsInCloudKey] boolValue];
            
            if ((is_in_iCloud && [info[PHImageResultRequestIDKey] intValue] == model.request_id) || asset) {
                
                [view.progress_view removeFromSuperview];
                [view initWithURL:asset.URL];
                model.videoURL = asset.URL; //用于再次点击 , 直接play => if (model.URL) { ... }
            }
        }];
        model.request_id = request_id;
        return view;
    }
}

-(void)initWithURL:(NSURL *)URL{
    if (URL == nil) {
        return;
    }

    AVPlayer *player;
    AVPlayerItem *player_item;
    
    NSString *path = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
    
    path = [path stringByAppendingPathComponent:@"aa.mp4"];
    
    URL = [NSURL fileURLWithPath:path];
    
    BOOL isFileURL = [URL isFileURL];
    
    if (isFileURL) { //本地视频
        player_item = [AVPlayerItem playerItemWithURL:URL];
        player = [AVPlayer playerWithPlayerItem:player_item];
    }
    else{ //web video
        VideoResourceLoader *video_loader = [VideoResourceLoader new];
        self.video_loader = video_loader;
        
        player_item = [video_loader playerItemWithURL:URL];
        player = [AVPlayer playerWithPlayerItem:player_item];
    }
    
    player.automaticallyWaitsToMinimizeStalling = NO;
    self.player = player;
       
    AVPlayerLayer *player_layer = (AVPlayerLayer *)self.player_layer_view.layer;
    [player_layer setPlayer:self.player];
     
    [self.slider_view addTarget:self action:@selector(handleSlide:) forControlEvents:UIControlEventValueChanged];
    [self.slider_view addTarget:self action:@selector(handleSlideUp:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside];
    
    [self.player addObserver:self forKeyPath:@"timeControlStatus" options:(NSKeyValueObservingOptionNew) context:nil];
    [player_item addObserver:self forKeyPath:@"status" options:(NSKeyValueObservingOptionNew) context:nil];
         
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playToEndTime) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
    
    [self addObserver];
    
    self.progress_view = [ProgressView showInView:self];
}

-(void)addGestures{
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(handleTap)];
    [self addGestureRecognizer:tap];
    
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc]initWithTarget:self action:@selector(handlePan:)]; //scale in , scale out
    pan.delegate = self;
    [self addGestureRecognizer:pan];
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
    
    self.player_layer_view.frame = self.cover_image.frame;
}

-(void)addObserver{
    __weak typeof(self) weak_self = self;
    self.observer = [self.player addPeriodicTimeObserverForInterval:CMTimeMake(1, 1) queue:NULL usingBlock:^(CMTime time) {
        
        __strong typeof(self) ss = weak_self;
        double progress = CMTimeGetSeconds(time);
        double duration = CMTimeGetSeconds(ss.player.currentItem.duration);
        
        progress = round(progress);
        duration = round(duration);
        
        [ss.slider_view setValue:progress/duration animated:YES];
        
        int minute = progress / 60;
        int seconds = (int)progress % 60;
        ss.progress_label.text = [NSString stringWithFormat:@"%02d:%02d",minute,seconds];
        
        minute = duration / 60;
        seconds = (int)duration % 60;
        ss.duration_label.text = [NSString stringWithFormat:@"%02d:%02d",minute,seconds];
    }];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(didEnterBackground) name:UIApplicationDidBecomeActiveNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(didEnterForeground) name:UIApplicationWillResignActiveNotification object:nil];
}
 
-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context{
    
    if ([keyPath isEqualToString:@"status"]) {
        if ([change[NSKeyValueChangeNewKey] intValue] == AVPlayerItemStatusReadyToPlay) { //play
            
            self.cover_image.alpha = 0;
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
 
-(void)handlePan:(UIPanGestureRecognizer *)gesture{ //scale in || out
    if (gesture.state == UIGestureRecognizerStateBegan) {
        
        self.gestureBeganLocation = [gesture locationInView:gesture.view];
        
    }else if (gesture.state == UIGestureRecognizerStateChanged){
         
        CGPoint location = [gesture locationInView:gesture.view];
        CGFloat horizontalDistance = location.x - self.gestureBeganLocation.x;
        CGFloat verticalDistance = location.y - self.gestureBeganLocation.y;
          
        self.main_view.hidden = YES;
        
        CGFloat ratio = ABS(horizontalDistance)/(self.frame.size.width * 2);
        if (ratio < ABS(verticalDistance)/(self.frame.size.height)) {
            ratio = ABS(verticalDistance)/(self.frame.size.height);
        }
        
        CGFloat scale = MAX(1 - ratio, 0.45);
        CGFloat alpha = MAX(1 - ratio, 0.35);

        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:alpha];

        CGAffineTransform transform = CGAffineTransformMakeTranslation(horizontalDistance, verticalDistance);
        transform = CGAffineTransformScale(transform, scale, scale);
        self.cover_image.transform = transform;
        self.player_layer_view.transform = transform;
    
    }else if(gesture.state == UIGestureRecognizerStateEnded){
        
        CGPoint velocity = [gesture velocityInView:gesture.view];

        CGPoint location = [gesture locationInView:gesture.view];
        CGFloat horizontalDistance = location.x - self.gestureBeganLocation.x;
        CGFloat verticalDistance = location.y - self.gestureBeganLocation.y;

        if (horizontalDistance > 100 || velocity.x > 1000 || verticalDistance > 100 || velocity.y > 1000) { //大于120 判断成功
            [self hideAnimated:nil];
        }else{
            [UIView animateWithDuration:0.2 animations:^{
                self.main_view.hidden = NO;
                self.backgroundColor = [UIColor blackColor];
                self.cover_image.transform = CGAffineTransformIdentity;
                self.player_layer_view.transform = CGAffineTransformIdentity;
            }];
        }
    }
}

-(BOOL)gestureRecognizerShouldBegin:(UIPanGestureRecognizer *)gesture{
    
    CGPoint velocity = [gesture velocityInView:gesture.view];
    //left top: velocity.x > 0 && velocity.y > -50
    if (velocity.y > 0 && fabs(velocity.y) > fabs(velocity.x)) {
        return YES;
    }
    return NO;
}

-(void)showAnimated:(CGRect)originalAnimationFrame{
    self.originalAnimationFrame = originalAnimationFrame;
    
    CGRect layoutFrame = self.cover_image.frame;
    
    self.cover_image.frame = self.originalAnimationFrame;
    self.player_layer_view.frame = self.originalAnimationFrame;
    
    self.player_layer_view.alpha = 0;
    
    [UIView animateWithDuration:0.2 animations:^{

        self.player_layer_view.alpha = 1;
        self.cover_image.frame = layoutFrame;
        self.player_layer_view.frame = layoutFrame;
    }];
}

- (IBAction)hideAnimated:(id)sender {
 
    self.main_view.hidden = YES;
    
    [UIView animateWithDuration:0.2 animations:^{

        self.cover_image.alpha = 1;
        self.player_layer_view.alpha = 0;
        self.cover_image.frame = self.originalAnimationFrame;
        self.player_layer_view.frame = self.originalAnimationFrame;

        self.backgroundColor = [UIColor clearColor];

    } completion:^(BOOL finished) {
        [self.player pause];
        [self.player_layer_view removeFromSuperview];
        [self removeFromSuperview];
    }];
}

- (IBAction)mute_video:(UIButton *)sender {
        
    self.player.muted = !self.player.isMuted;
    
    if (self.player.isMuted) {
        [sender setImage:[UIImage imageNamed:@"ic_volume_mute_40"] forState:(UIControlStateNormal)];
    }else{
        [sender setImage:[UIImage imageNamed:@"ic_volume_unmute_40"] forState:(UIControlStateNormal)];
    }
}

-(void)dealloc{
    if (self.observer) {
        [self.player removeTimeObserver:self.observer];
        self.observer = nil;
    }
    [self.player.currentItem removeObserver:self forKeyPath:@"status"];
    self.player = nil;
}

@end
    
