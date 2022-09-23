//
//  RecorderButton.m
//  Nearby
//
//  Created by chen on 2020/2/23.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "RecorderButton.h"

#import <AVFoundation/AVFoundation.h>
#import "AudioRecorderView.h"
#import "Utils.h"
#import "AudioTool.h"
#import "UserEntity.h"

@interface RecorderButton()<AVAudioRecorderDelegate>

@property (nonatomic, strong) AVAudioRecorder *audioRecorder;
@property (nonatomic, strong) AudioRecorderView *recorderView;
@property (nonatomic, strong) NSTimer *decibelTimer;
@property (nonatomic, strong) NSTimer *count_down_timer;

@property (nonatomic, strong) NSString *user_dir;

@property (nonatomic, strong) NSString *relative_url;

@property (nonatomic, assign) double duration;
@property (nonatomic, assign) BOOL is_drag_out;

@end

@implementation RecorderButton

-(void)awakeFromNib{
    [super awakeFromNib];
       
    NSString *dir = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    self.user_dir = [dir stringByAppendingPathComponent:[Utils md5:UserEntity.sharedUser.user_id]];
     
    self.recorderView = [[UINib nibWithNibName:@"AudioRecorderView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
     
    self.recorderView.frame = CGRectMake(0, 0, 180, 180); //录音 view
    CGSize screenSize = UIScreen.mainScreen.bounds.size;
    self.recorderView.center = CGPointMake(screenSize.width / 2, screenSize.height / 2 - 60);

    [self addTarget:self action:@selector(drag_exit) forControlEvents:(UIControlEventTouchDragExit)];
    [self addTarget:self action:@selector(drag_enter) forControlEvents:(UIControlEventTouchDragEnter)];
    
    UILongPressGestureRecognizer *long_press = [[UILongPressGestureRecognizer alloc]initWithTarget:self action:@selector(long_press:)];
    long_press.minimumPressDuration = 0.1;
    long_press.cancelsTouchesInView = NO;
    [self addGestureRecognizer:long_press];
}

-(void)long_press:(UIGestureRecognizer *)gesture{
    
    if (gesture.state == UIGestureRecognizerStateBegan) {
        self.is_drag_out = NO;
        [self touch_down];
    }else if (gesture.state == UIGestureRecognizerStateChanged) {
        //empty impl nope
    }else{
        if (self.is_drag_out) {
            [self touch_up_outside];
        }else{
            [self touch_up_inside];
        }
    }
}

-(void)update_decibel_image{
    
    [self.audioRecorder updateMeters];//更新测量值
    int power = [self.audioRecorder averagePowerForChannel:0];// 均值
    int average = -48 / 8;
     
    if (average*0 > power && power > average*1) {
        [self.recorderView.decibelImage setImage:[UIImage imageNamed:@"recording_08"]];
    }else if (average*1 > power && power > average*2) {
        [self.recorderView.decibelImage setImage:[UIImage imageNamed:@"recording_07"]];
    }else if (average*2 > power && power > average*3) {
        [self.recorderView.decibelImage setImage:[UIImage imageNamed:@"recording_06"]];
    }else if (average*3 > power && power > average*4) {
        [self.recorderView.decibelImage setImage:[UIImage imageNamed:@"recording_05"]];
    }else if (average*4 > power && power > average*5) {
        [self.recorderView.decibelImage setImage:[UIImage imageNamed:@"recording_04"]];
    }else if (average*5 > power && power > average*6) {
        [self.recorderView.decibelImage setImage:[UIImage imageNamed:@"recording_03"]];
    }else if (average*6 > power && power > average*7) {
        [self.recorderView.decibelImage setImage:[UIImage imageNamed:@"recording_02"]];
    }else if (average*7 > power && power > average*8) {
        [self.recorderView.decibelImage setImage:[UIImage imageNamed:@"recording_01"]];
    }
}

-(void)startRecording{
    
    //dispatch_after min : 0.15
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.audioRecorder = [self createAudioRecorder];
        [self.audioRecorder recordForDuration:32];
    });
     
    self.duration = 0;
    self.count_down_timer = [NSTimer scheduledTimerWithTimeInterval:0.2 target:self selector:@selector(count_down_30s) userInfo:nil repeats:YES];
    self.decibelTimer = [NSTimer scheduledTimerWithTimeInterval:0.4 target:self selector:@selector(update_decibel_image) userInfo:nil repeats:YES];
}

-(void)count_down_30s{
    
    self.duration += 0.2;
    if (self.duration >= 30) {
        [self touch_up_inside];
    }else if (self.duration >= 25){ //倒计时: 5 4 3 2 1
        self.recorderView.tipLabel.textColor = [UIColor systemRedColor];
        self.recorderView.tipLabel.text = [NSString stringWithFormat:@"%.0f",30 - self.duration];
    }
}

-(void)touch_down{
     
    [self invalidate_timer];
    
    AVAudioSessionRecordPermission permission = [AVAudioSession sharedInstance].recordPermission;
    if (permission == AVAudioSessionRecordPermissionUndetermined) {
        
        [[AVAudioSession sharedInstance] requestRecordPermission:^(BOOL granted) {}];
        
        return;
    }else if (permission == AVAudioSessionRecordPermissionDenied){
        //无法录音  请在iPhone设置中, 设置-隐私-麦克风 选项中,允许访问您的麦克风 //btn1:不用了 btn2:去设置
        UIAlertController *vc = [UIAlertController alertControllerWithTitle:@"未获取麦克风权限" message:@"请在iPhone设置中, 设置-隐私-麦克风 选项中,允许访问您的麦克风" preferredStyle:(UIAlertControllerStyleAlert)];
        [vc addAction:[UIAlertAction actionWithTitle:@"关闭" style:(UIAlertActionStyleDestructive) handler:nil]];
        [vc addAction:[UIAlertAction actionWithTitle:@"去设置" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            
            [UIApplication.sharedApplication openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
        }]];
        
        UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
        
        [navi presentViewController:vc animated:YES completion:nil];
        return;
    }
     
    if (@available(iOS 10.0, *)) {
        [[[UIImpactFeedbackGenerator alloc]initWithStyle:(UIImpactFeedbackStyleMedium)] impactOccurred];
    }
    
    self.recorderView.voiceImage.image = [UIImage imageNamed:@"recording_mic"];
    [self setBackgroundColor:[UIColor colorWithRed:210/255.0 green:210/255.0 blue:210/255.0 alpha:1]]; //rgb: 220/255.0

    self.recorderView.tipLabel.text = @"松手发送";
    self.recorderView.tipLabel.textColor = [UIColor whiteColor];
    [[UIApplication sharedApplication].keyWindow addSubview:self.recorderView];
     
    if (self.delegate && [self.delegate respondsToSelector:@selector(audioRecorderStartRecording)]) {
        [self.delegate audioRecorderStartRecording];
    }
    [self startRecording];
}

-(void)drag_exit{
    
    AVAudioSessionRecordPermission recordPermission = [AVAudioSession sharedInstance].recordPermission;
    if (recordPermission != AVAudioSessionRecordPermissionGranted) {
        return;
    }
    self.is_drag_out = YES;
    self.recorderView.voiceImage.image = [UIImage imageNamed:@"recording_cancelled"];
    self.recorderView.tipLabel.textColor = [UIColor redColor];
    self.recorderView.tipLabel.text = @"松手取消发送";
}

-(void)drag_enter{
    
    AVAudioSessionRecordPermission recordPermission = [AVAudioSession sharedInstance].recordPermission;
    if (recordPermission != AVAudioSessionRecordPermissionGranted) {
        return;
    }
    self.is_drag_out = NO;
    self.recorderView.voiceImage.image = [UIImage imageNamed:@"recording_mic"];
    self.recorderView.tipLabel.text = @"松手发送";
    self.recorderView.tipLabel.textColor = [UIColor whiteColor];
}

-(void)touch_up_inside{
    
    [self invalidate_timer];
     
    AVAudioSessionRecordPermission recordPermission = [AVAudioSession sharedInstance].recordPermission;
    if (recordPermission != AVAudioSessionRecordPermissionGranted) {
        return;
    }
      
    [self.audioRecorder stop];

    if (self.duration <= 0) { //touch up inside 防止调用2次
        
    }
    else if (self.duration < 0.5) {
        [self.audioRecorder deleteRecording];
        self.recorderView.tipLabel.text = @"时间太短!";
        self.recorderView.voiceImage.image = [UIImage imageNamed:@"recording_cancelled"];
        self.recorderView.tipLabel.textColor = [UIColor systemRedColor];
        
        [self.recorderView performSelector:@selector(removeFromSuperview) withObject:nil afterDelay:0.6];
        
        if (self.delegate && [self.delegate respondsToSelector:@selector(audioRecorderCancelled)]) {
            [self.delegate audioRecorderCancelled];
        }
    }else{
        [self.recorderView removeFromSuperview];
        if (self.delegate && [self.delegate respondsToSelector:@selector(audioRecorderDidFinishRecording:duration:)]) {
            [self.delegate audioRecorderDidFinishRecording:self.relative_url duration:ceil(self.duration)];
        }
        self.duration = -1; //touch up inside 防止调用2次
    }
}

-(void)touch_up_outside{
    
    [self invalidate_timer];
    [self.recorderView removeFromSuperview];
    [self.audioRecorder stop];
    [self.audioRecorder deleteRecording];
    if (self.delegate && [self.delegate respondsToSelector:@selector(audioRecorderCancelled)]) {
        [self.delegate audioRecorderCancelled];
    }
}

- (void)audioRecorderDidFinishRecording:(AVAudioRecorder *)recorder successfully:(BOOL)success{
      
    [self setBackgroundColor:[UIColor colorNamed:@"bg_fff_44"]];
}

-(AVAudioRecorder *)createAudioRecorder{
    
    [AudioTool instance].currentAudioURL = nil;
    
    if([[NSFileManager defaultManager] fileExistsAtPath:self.user_dir] == NO){
        [[NSFileManager defaultManager] createDirectoryAtPath:self.user_dir withIntermediateDirectories:NO attributes:nil error:NULL];
    }
    
    self.relative_url = [NSString stringWithFormat:@"%@.caf",[Utils randomStringId]];
    NSString *dir = [self.user_dir stringByAppendingPathComponent:self.relative_url];
  
    // 参数设置 格式、采样率、录音通道、线性采样位数、录音质量
    NSMutableDictionary  *settings = [NSMutableDictionary dictionary];
    
    // kAudioFormatMPEG4AAC ：xxx.acc；kAudioFormatLinearPCM ：xxx.caf
    [settings setValue:[NSNumber numberWithInt:kAudioFormatLinearPCM] forKey:AVFormatIDKey];
    [settings setValue:[NSNumber numberWithInt:10000] forKey:AVSampleRateKey]; //16000
    [settings setValue:[NSNumber numberWithInt:2] forKey:AVNumberOfChannelsKey];
    [settings setValue:[NSNumber numberWithInt:16] forKey:AVLinearPCMBitDepthKey];
    // 生成录音文件
    
    NSURL *url = [NSURL fileURLWithPath:dir];
    AVAudioRecorder *audioRecorder = [[AVAudioRecorder alloc] initWithURL:url settings:settings error:nil];
    
    // 开启音量检测
    audioRecorder.meteringEnabled = YES;
    audioRecorder.delegate = self;
    
    if (audioRecorder)
    {
        //录音时设置audioSession属性，否则不兼容Ios7
        [audioRecorder prepareToRecord];
        AVAudioSession *recordSession = [AVAudioSession sharedInstance];
        [recordSession setCategory:AVAudioSessionCategoryRecord error:nil];
        [recordSession setActive:YES error:nil];
        [recordSession overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error:nil];
    }
    return audioRecorder;
}
 
//防止系统覆盖 (for pressing color changed)
-(void)setHighlighted:(BOOL)highlighted{
}

-(void)dealloc{
    [self invalidate_timer];
}

-(void)invalidate_timer{
    if (self.decibelTimer) {
        [self.decibelTimer invalidate];
        self.decibelTimer = nil;
    }
    if (self.count_down_timer) {
        [self.count_down_timer invalidate];
        self.count_down_timer = nil;
    }
    self.backgroundColor = [UIColor colorNamed:@"bg_fff_44"];
}

@end
